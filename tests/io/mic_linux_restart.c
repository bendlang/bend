#ifdef __linux__
#include <alsa/asoundlib.h>
#include <dlfcn.h>

// The capture hands out sample k as k / 1024, up to 100 at a time, 1000
// in all. Its third read is an overrun (EPIPE); after it, as on a raw
// device, the stream hears nothing until it is started a second time.
enum { MIC_TEST_ALL = 1000 };

static void*        mic_test_lib;
static _Atomic(u32) mic_test_frames, mic_test_reads, mic_test_starts;

static void* mic_test_sym(const char* name) {
  void* p = snd_dlsym(mic_test_lib, name, NULL);
  if (p == NULL) err_fail("mic test: missing ALSA symbol");
  return p;
}

int snd_pcm_open(snd_pcm_t** p, const char* name, snd_pcm_stream_t s, int mode) {
  int (*open)(snd_pcm_t**, const char*, snd_pcm_stream_t, int) = mic_test_sym("snd_pcm_open");
  return open(p, "null", s, mode);
}

int snd_pcm_start(snd_pcm_t* p) {
  int (*start)(snd_pcm_t*) = mic_test_sym("snd_pcm_start");
  atomic_fetch_add(&mic_test_starts, 1);
  return start(p);
}

int snd_pcm_wait(snd_pcm_t* p, int ms) {
  struct timespec t = { 0, 200000 };
  nanosleep(&t, NULL);
  return 1;
}

snd_pcm_sframes_t snd_pcm_readi(snd_pcm_t* p, void* data, snd_pcm_uframes_t frames) {
  float* pcm  = data;
  u32    call = atomic_fetch_add(&mic_test_reads, 1);
  u32    k    = atomic_load(&mic_test_frames);
  if (call == 2) return -EPIPE;
  if ((call > 2 && atomic_load(&mic_test_starts) < 2) || k == MIC_TEST_ALL) return -EAGAIN;
  u32 n = MIC_TEST_ALL - k < 100 ? MIC_TEST_ALL - k : 100;
  n = n < frames ? n : (u32)frames;
  for (u32 i = 0; i < n; ++i) pcm[i] = (float)(k + i + 1) / 1024;
  atomic_store(&mic_test_frames, k + n);
  return n;
}
#endif

Term mic_test_cases_run(Env e, Term* f, IoWork* w) {
#ifdef __linux__
  return 1;
#endif
  return 0;
}

// Waits until the pump has taken every sample.
Term mic_test_wait_run(Env e, Term* f, IoWork* w) {
#ifdef __linux__
  u64 t0 = io_tick();
  while (atomic_load(&mic_test_frames) < MIC_TEST_ALL) {
    if (io_tick() - t0 > 2000000000ull) {
      fprintf(stderr, "mic test: frames=%u reads=%u starts=%u\n", atomic_load(&mic_test_frames),
        atomic_load(&mic_test_reads), atomic_load(&mic_test_starts));
      err_fail("mic test: the pump stopped hearing");
    }
    struct timespec t = { 0, 100000 };
    nanosleep(&t, NULL);
  }
#endif
  return term_pak(CID(Unit), 0);
}

Term mic_test_check_run(Env e, Term* f, IoWork* w) {
  u32  k = 0;
  Term s = f[0];
  while (term_aux(s) == CID(Con)) {
    Term fb[2];
    spare_free(e, cls_fit(2), ctr_take(e, s, 2, fb));
    k += 1;
    if (f32_unbox(fb[0]) != (float)k / 1024) err_fail("mic test: samples lost or reordered");
    s = fb[1];
  }
#ifdef __linux__
  if (k != MIC_TEST_ALL || atomic_load(&mic_test_starts) != 2) err_fail("mic test: samples or starts");
#endif
  return term_pak(CID(Unit), 0);
}

static void __attribute__((constructor)) mic_test_use(void) {
#ifdef __linux__
  mic_test_lib = snd_dlopen(NULL, RTLD_LAZY, NULL, 0);
  if (mic_test_lib == NULL) err_fail("mic test: setup");
#endif
  io_eff(CID(MicTest.cases), mic_test_cases_run);
  io_eff(CID(MicTest.wait), mic_test_wait_run);
  io_eff(CID(MicTest.check), mic_test_check_run);
}
