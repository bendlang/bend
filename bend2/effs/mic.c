// Mic
// ===

// The ring: 65536 float32 mono samples. The device's thread fills it;
// Mic.read drains it on the evaluator's thread. Past its room, what the
// device hears is dropped until a read makes some. All microphone
// effects share this source; each entry is present only when its effect
// is reachable.
#ifndef MIC_RING
#define MIC_RING 65536u

#ifdef __OBJC__
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#elif defined(__linux__)
#include <alsa/asoundlib.h>
#endif

typedef struct {
  _Atomic(u64)        read, written;
  float               pcm[MIC_RING];
#ifdef __OBJC__
  AudioQueueRef       unit;
#elif defined(__linux__)
  snd_pcm_t*          unit;
  pthread_t           pump;
  _Atomic(u32)        done;
#endif
} MicRing;

// The device's samples into the ring, whole or not at all.
static void mic_ring_put(MicRing* p, const float* pcm, u32 n) {
  u64 w = atomic_load_explicit(&p->written, memory_order_relaxed);
  u64 r = atomic_load_explicit(&p->read, memory_order_acquire);
  if (w - r + n <= MIC_RING) {
    u32 at    = (u32)(w % MIC_RING);
    u32 first = n < MIC_RING - at ? n : MIC_RING - at;
    memcpy(p->pcm + at, pcm, first * 4);
    memcpy(p->pcm, pcm + first, (n - first) * 4);
    atomic_store_explicit(&p->written, w + n, memory_order_release);
  }
}

#ifdef __OBJC__

static void mic_ring_heard(void* ctx, AudioQueueRef q, AudioQueueBufferRef b,
  const AudioTimeStamp* when, UInt32 n, const AudioStreamPacketDescription* d) {
  mic_ring_put(ctx, b->mAudioData, b->mAudioDataByteSize / 4);
  AudioQueueEnqueueBuffer(q, b, 0, NULL);
}

// An input queue of float32 mono at the asked rate (the queue converts
// from the device's own), with three buffers of 20 ms, on the queue's own
// thread. A microphone the user has refused is EACCES; one not yet asked
// about is asked for, and the open waits for the answer.
static u32 mic_ring_start(MicRing* p, u32 rate) {
  AVAuthorizationStatus may =
    [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
  if (may == AVAuthorizationStatusDenied
      || may == AVAuthorizationStatusRestricted) {
    return EACCES;
  }
  if (may == AVAuthorizationStatusNotDetermined) {
    dispatch_semaphore_t answered = dispatch_semaphore_create(0);
    __block BOOL         allowed  = NO;
    [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio
      completionHandler:^(BOOL granted) {
        allowed = granted;
        dispatch_semaphore_signal(answered);
      }];
    dispatch_semaphore_wait(answered, DISPATCH_TIME_FOREVER);
    if (!allowed) {
      return EACCES;
    }
  }
  AudioStreamBasicDescription fmt = { 0 };
  fmt.mSampleRate       = rate;
  fmt.mFormatID         = kAudioFormatLinearPCM;
  fmt.mFormatFlags      = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked;
  fmt.mBytesPerPacket   = 4;
  fmt.mFramesPerPacket  = 1;
  fmt.mBytesPerFrame    = 4;
  fmt.mChannelsPerFrame = 1;
  fmt.mBitsPerChannel   = 32;
  if (AudioQueueNewInput(&fmt, mic_ring_heard, p, NULL, NULL, 0, &p->unit)
      != noErr) {
    p->unit = NULL;
    return ENODEV;
  }
  u32 size = (rate / 50 > 0 ? rate / 50 : 1) * 4;
  for (u32 i = 0; i < 3; i += 1) {
    AudioQueueBufferRef b;
    if (AudioQueueAllocateBuffer(p->unit, size, &b) != noErr
        || AudioQueueEnqueueBuffer(p->unit, b, 0, NULL) != noErr) {
      return ENODEV;
    }
  }
  return AudioQueueStart(p->unit, NULL) == noErr ? 0 : ENODEV;
}

static void mic_ring_free(MicRing* p) {
  if (p->unit != NULL) {
    AudioQueueStop(p->unit, true);
    AudioQueueDispose(p->unit, true);
  }
  free(p);
}

#elif defined(__linux__)

// A thread takes up to 256 samples at a time from the default ALSA
// capture device, waiting at most 50 ms for them so a close is seen. A
// recovered stream is left stopped, and a read this small does not start
// it, so the thread starts it again; an error ALSA can't recover stops the
// thread, and the microphone hears nothing more. The samples start as
// silence: ALSA's null device answers a read without writing any.
static void* mic_ring_pump(void* ctx) {
  MicRing* p = ctx;
  float    in[256] = { 0 };
  while (atomic_load_explicit(&p->done, memory_order_relaxed) == 0) {
    snd_pcm_wait(p->unit, 50);
    snd_pcm_sframes_t n = snd_pcm_readi(p->unit, in, 256);
    if (n > 0) {
      mic_ring_put(p, in, (u32)n);
    } else if (n < 0 && n != -EAGAIN) {
      if (snd_pcm_recover(p->unit, (int)n, 1) < 0) {
        break;
      }
      snd_pcm_start(p->unit);
    }
  }
  return NULL;
}

static void mic_ring_hush(const char* file, int line, const char* fn, int err,
  const char* fmt, ...) {
}

static u32 mic_ring_start(MicRing* p, u32 rate) {
  snd_lib_error_set_handler(mic_ring_hush);
  if (snd_pcm_open(&p->unit, "default", SND_PCM_STREAM_CAPTURE,
    SND_PCM_NONBLOCK) < 0) {
    p->unit = NULL;
    return ENODEV;
  }
  if (snd_pcm_set_params(p->unit, SND_PCM_FORMAT_FLOAT_LE,
    SND_PCM_ACCESS_RW_INTERLEAVED, 1, rate, 1, 20000) < 0
    || snd_pcm_start(p->unit) < 0
    || pthread_create(&p->pump, NULL, mic_ring_pump, p) != 0) {
    return ENODEV;
  }
  return 0;
}

static void mic_ring_free(MicRing* p) {
  if (p->unit != NULL) {
    atomic_store_explicit(&p->done, 1, memory_order_relaxed);
    if (p->pump != 0) {
      pthread_join(p->pump, NULL);
    }
    snd_pcm_close(p->unit);
  }
  free(p);
}

#else

static u32 mic_ring_start(MicRing* p, u32 rate) {
  return ENOTSUP;
}

static void mic_ring_free(MicRing* p) {
  free(p);
}

#endif
#endif

#ifdef CID(Mic.open)
// The device opens on a helper thread: on macOS the first open waits for
// the user's answer, and the program's other computations run meanwhile.
static void mic_open_call(IoWork* w) {
  MicRing* p = io_mem(calloc(1, sizeof *p));
  w->code = mic_ring_start(p, w->word);
  w->hand = (intptr_t)p;
  if (w->code != 0) {
    mic_ring_free(p);
  }
}

static Term mic_open_pack(Env e, IoWork* w) {
  if (w->code != 0) {
    return io_fail(e, w->code, w->code == EACCES
      ? "Mic.open: the microphone is not allowed"
      : "Mic.open: no microphone");
  }
  return io_done(e, io_hand(w->hand));
}

Term mic_open_run(Env e, Term* f, IoWork* w) {
  w->word = (u32)f[0];
  if (w->word < 8000 || w->word > 192000) {
    return io_fail(e, EINVAL, NULL);
  }
  return io_work(w, mic_open_call, mic_open_pack);
}

static void __attribute__((constructor)) mic_open_use(void) {
  io_eff(CID(Mic.open), mic_open_run);
}
#endif

#ifdef CID(Mic.read)
// The ring's samples as a List, built from the newest back, then the
// ring's room given back.
Term mic_read_run(Env e, Term* f, IoWork* w) {
  MicRing* p  = (MicRing*)(uintptr_t)io_hand_v(f[0]);
  u64      r  = atomic_load_explicit(&p->read, memory_order_relaxed);
  u64      n  = atomic_load_explicit(&p->written, memory_order_acquire);
  Term     xs = term_pak(CID(Nil), 0);
  for (u64 i = n; i > r; i -= 1) {
    xs = io_node(e, CID(Con), f32_rewrap(p->pcm[(i - 1) % MIC_RING]), xs);
  }
  atomic_store_explicit(&p->read, n, memory_order_release);
  return io_tup(e, f[0], xs);
}

static void __attribute__((constructor)) mic_read_use(void) {
  io_eff(CID(Mic.read), mic_read_run);
}
#endif

#ifdef CID(Mic.close)
Term mic_close_run(Env e, Term* f, IoWork* w) {
  mic_ring_free((MicRing*)(uintptr_t)io_hand_v(f[0]));
  return term_pak(CID(Unit), 0);
}

static void __attribute__((constructor)) mic_close_use(void) {
  io_eff(CID(Mic.close), mic_close_run);
}
#endif
