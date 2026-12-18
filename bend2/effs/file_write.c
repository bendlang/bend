// File
// ====

#ifdef CID(File.read_line)
static int file_line_sync(int fd);
#endif

// A borrowed stream carries its fd in the low word. File.open may itself
// get fd 1 or 2: that handle owns its fd and must still close it.
#define FILE_STD (1ull << 32)

static FILE* file_stream(u64 hand) {
  return hand == FILE_STD + 1 ? stdout : hand == FILE_STD + 2 ? stderr : NULL;
}

static bool file_stream_flush(u64 hand) {
  FILE* stream = file_stream(hand);
  if (stream == stdout) {
    io_sync();
  } else if (stream == stderr && fflush(stderr) != 0) {
    io_lost();
  }
  return stream != NULL;
}

#ifdef CID(File.stdout)
Term file_stdout_run(Env e, Term* f, IoWork* w) {
  return io_hand(FILE_STD + 1);
}

static void __attribute__((constructor)) file_stdout_use(void) {
  io_eff(CID(File.stdout), file_stdout_run);
}
#endif

#ifdef CID(File.stderr)
Term file_stderr_run(Env e, Term* f, IoWork* w) {
  return io_hand(FILE_STD + 2);
}

static void __attribute__((constructor)) file_stderr_use(void) {
  io_eff(CID(File.stderr), file_stderr_run);
}
#endif

// Resume a short write at the first unsent byte. A buffered retry starts
// there too, even when the error came after a successful prefix.
static int file_send(int fd, char* data, u64 end, u64* at, off_t offset) {
#ifdef CID(File.read_line)
  int error = file_line_sync(fd);
  if (error) {
    return error;
  }
#endif
  while (*at < end) {
    ssize_t n;
    do {
      n = offset < 0 ? write(fd, data + *at, end - *at)
        : pwrite(fd, data + *at, end - *at, offset + (off_t)*at);
    } while (n < 0 && errno == EINTR);
    if (n <= 0) {
      return n == 0 ? EIO : errno;
    }
    *at += (u64)n;
  }
  return 0;
}

#ifdef CID(File.buffered)

// Only the loop grows the table, appends bytes or frees a buffer. A helper
// borrows just its handle's buffer, not the table. IO.exit can run while a
// helper drains it: serialize those two drains, not unrelated files or a
// following read that may block indefinitely.
#define FILE_ROOM 65536

typedef struct {
  pthread_mutex_t gate;
  char*  data;
  u64    at;
  u64    end;
  bool   reported;
  IoCall call;
  IoPack pack;
} FileBuffer;

static FileBuffer** file_buffers;
static u64          file_buffers_len;

static FileBuffer* file_buffer(u64 hand) {
  return hand < file_buffers_len ? file_buffers[hand] : NULL;
}

static bool file_pending(u64 hand) {
  FileBuffer* b = file_buffer(hand);
  return b != NULL && b->end != 0;
}

static int file_flush_buffer(int fd, FileBuffer* b) {
  int error = 0;
  pthread_mutex_lock(&b->gate);
  if (b->end != 0) {
    error = file_send(fd, b->data, b->end, &b->at, -1);
    if (!error) {
      b->at = b->end = 0;
    }
  }
  pthread_mutex_unlock(&b->gate);
  return error;
}

// Exit and close have no Result. Retry a failed drain, but stop only if
// the program has not already received the failure.
static void file_buffers_exit(void) {
  bool lost = false;
  for (u64 fd = 0; fd < file_buffers_len; fd += 1) {
    FileBuffer* b = file_buffers[fd];
    if (b != NULL && file_flush_buffer((int)fd, b) && !b->reported) {
      lost = true;
    }
  }
  if (lost) {
    err_fail("a short write on a buffered file");
  }
}

// Drop before close, and on open in case a foreign close freed the fd.
// Never send stale output to a new owner of the same number.
static void file_buffer_drop(int fd) {
  FileBuffer* b = file_buffer(fd);
  if (b != NULL) {
    if (b->end && !b->reported) {
      err_fail("a short write on a buffered file");
    }
    pthread_mutex_destroy(&b->gate);
    free(b->data);
    free(b);
    file_buffers[fd] = NULL;
  }
}

Term file_buffered_run(Env e, Term* f, IoWork* w) {
  u64 hand = io_hand_v(f[0]);
  if (hand > INT32_MAX || file_buffer(hand) != NULL) {
    return f[0];
  }
  if (file_buffers_len == 0 && atexit(file_buffers_exit)) {
    err_fail("could not register file flush");
  }
  if (hand >= file_buffers_len) {
    u64 len = hand * 2 + 8;
    file_buffers = io_mem(realloc(file_buffers, len * sizeof *file_buffers));
    memset(file_buffers + file_buffers_len, 0,
      (len - file_buffers_len) * sizeof *file_buffers);
    file_buffers_len = len;
  }
  FileBuffer* b = io_mem(calloc(1, sizeof *b));
  if (pthread_mutex_init(&b->gate, NULL)) {
    err_fail("could not open file buffer");
  }
  file_buffers[hand] = b;
  return f[0];
}

static void __attribute__((constructor)) file_buffered_use(void) {
  io_eff(CID(File.buffered), file_buffered_run);
}

// A read, size or positioned write runs on the same helper as its drain,
// and only if the drain succeeded. Only the loop may pack the answer.
static void file_drain_call(IoWork* w) {
  FileBuffer* b = (FileBuffer*)w->text;
  w->code = file_flush_buffer((int)w->hand, b);
  if (!w->code && b->call != NULL) {
    b->call(w);
  }
}

static Term file_drain_pack(Env e, IoWork* w) {
  FileBuffer* b = (FileBuffer*)w->text;
  b->reported = b->end != 0;
  return b->pack(e, w);
}

static Term file_drain(IoWork* w, IoCall call, IoPack pack, bool report) {
  FileBuffer* b = file_buffer(w->hand);
  w->text = (char*)b;
  b->call = call;
  b->pack = pack;
  io_sync();
  return io_work(w, file_drain_call, report ? file_drain_pack : pack);
}

#endif

static Term file_work(IoWork* w, IoCall call, IoPack pack) {
#ifdef CID(File.buffered)
  if (file_pending(w->hand)) {
    return file_drain(w, call, pack, true);
  }
#endif
  io_sync();
  return io_work(w, call, pack);
}

static void file_write_call(IoWork* w) {
  u64 at = 0;
  w->code = file_send((int)w->hand, w->data, w->size, &at, -1);
}

static Term file_write_pack(Env e, IoWork* w) {
  Term r = io_res(e, w, term_pak(CID(Unit), 0));
  free(w->data);
  return io_tup(e, io_hand(w->hand), r);
}

#ifdef CID(File.flush)
Term file_flush_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->data = NULL;
  w->code = 0;
#ifdef CID(File.buffered)
  if (file_pending(w->hand)) {
    return file_drain(w, NULL, file_write_pack, true);
  }
#endif
  file_stream_flush(w->hand);
  return file_write_pack(e, w);
}

static void __attribute__((constructor)) file_flush_use(void) {
  io_eff(CID(File.flush), file_flush_run);
}
#endif

#ifdef CID(File.buffered)
static Term file_buffer_put(Env e, IoWork* w) {
  if (!w->code && w->size) {
    FileBuffer* b = file_buffer(w->hand);
    if (b->data == NULL) {
      b->data = io_mem(malloc(FILE_ROOM));
    }
    memcpy(b->data + b->end, w->data, w->size);
    b->end += w->size;
  }
  return file_write_pack(e, w);
}
#endif

static Term file_write_start(Env e, IoWork* w) {
  w->code = 0;
  FILE* stream = file_stream(w->hand);
  if (stream != NULL) {
    if (stream == stderr) {
      io_sync();
    }
    io_out(stream, w->data, w->size);
    return file_write_pack(e, w);
  }
#ifdef CID(File.buffered)
  FileBuffer* b = file_buffer(w->hand);
  if (b != NULL && w->size < FILE_ROOM) {
    if (!b->reported && b->end + w->size < FILE_ROOM) {
      return file_buffer_put(e, w);
    }
    // Accept the new bytes only after the old batch has landed.
    return file_drain(w, NULL, file_buffer_put, true);
  }
#endif
  return file_work(w, file_write_call, file_write_pack);
}

#ifdef CID(File.write)

Term file_write_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->data = io_cstr(e, f[1], &w->size);
  return file_write_start(e, w);
}

static void __attribute__((constructor)) file_write_use(void) {
  io_eff(CID(File.write), file_write_run);
}

#endif

#ifdef CID(File.write_bytes)

// A value past 255 fails with EINVAL before any byte is written.
Term file_write_bytes_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->data = io_cbuf(e, f[1], &w->size, CID(Con));
  if (w->data == NULL) {
    w->code = EINVAL;
    return file_write_pack(e, w);
  }
  return file_write_start(e, w);
}

static void __attribute__((constructor)) file_write_bytes_use(void) {
  io_eff(CID(File.write_bytes), file_write_bytes_run);
}

#endif

#ifdef CID(File.write_at)

static void file_write_at_call(IoWork* w) {
  u64 at = 0;
  w->code = file_send((int)w->hand, w->data, w->size, &at, (off_t)w->made);
}

Term file_write_at_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->made = (intptr_t)f[1];
  w->data = io_cbuf(e, f[2], &w->size, CID(Con));
  int flags = fcntl((int)w->hand, F_GETFL);
  w->code = w->data == NULL || (flags >= 0 && (flags & O_APPEND)) ? EINVAL : 0;
  if (w->code) {
    return file_write_pack(e, w);
  }
  return file_work(w, file_write_at_call, file_write_pack);
}

static void __attribute__((constructor)) file_write_at_use(void) {
  io_eff(CID(File.write_at), file_write_at_run);
}

#endif
