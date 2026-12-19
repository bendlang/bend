// File
// ====

#ifdef CID(File.read_line)
static int file_line_sync(int fd);
#endif

// A write lands where the program has read to, past what File.read_line
// buffered (file_line_sync).
static void file_write_fill(IoWork* w, int at_offset) {
  int fd = (int)w->hand;
  ssize_t n = 0;
#ifdef CID(File.read_line)
  w->code = (u32)file_line_sync(fd);
  if (w->code != 0) {
    return;
  }
#endif
  for (uint64_t at = 0; n >= 0 && at < w->size; at += (uint64_t)n) {
    do {
      n = at_offset ? pwrite(fd, w->data + at, w->size - at, (off_t)(w->made + at))
                    : write(fd, w->data + at, w->size - at);
    } while (n < 0 && errno == EINTR);
    // no progress would retry forever (#1445)
    if (n == 0) {
      w->code = EIO;
      return;
    }
  }
  io_sys_end(w, n);
}

static void file_write_call(IoWork* w) {
  file_write_fill(w, 0);
}

static Term file_write_pack(Env e, IoWork* w) {
  Term r = io_res(e, w, term_pak(CID(Unit), 0));
  free(w->data);
  return io_tup(e, io_hand(w->hand), r);
}

#ifdef CID(File.write)

Term file_write_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->data = io_cstr(e, f[1], &w->size);
  io_sync();
  return io_work(w, file_write_call, file_write_pack);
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
  w->code = w->data == NULL ? EINVAL : 0;
  if (w->code) {
    return file_write_pack(e, w);
  }
  io_sync();
  return io_work(w, file_write_call, file_write_pack);
}

static void __attribute__((constructor)) file_write_bytes_use(void) {
  io_eff(CID(File.write_bytes), file_write_bytes_run);
}

#endif

#if defined(CID(File.write_at)) || defined(CID(File.write_packed_at))

static void file_write_at_call(IoWork* w) {
  file_write_fill(w, 1);
}

static bool file_appends(int fd) {
  int flags = fcntl(fd, F_GETFL);
  return flags >= 0 && (flags & O_APPEND);
}

#endif

#ifdef CID(File.write_at)

Term file_write_at_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->made = (intptr_t)f[1];
  w->data = io_cbuf(e, f[2], &w->size, CID(Con));
  w->code = w->data == NULL || file_appends((int)w->hand) ? EINVAL : 0;
  if (w->code) {
    return file_write_pack(e, w);
  }
  io_sync();
  return io_work(w, file_write_at_call, file_write_pack);
}

static void __attribute__((constructor)) file_write_at_use(void) {
  io_eff(CID(File.write_at), file_write_at_run);
}

#endif

#ifdef CID(File.write_packed_at)

static Term file_write_packed_pack(Env e, IoWork* w) {
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
  free(w->data);
#endif
  return io_tup(e, io_hand(w->hand), io_tup(e, w->item, io_res(e, w, w->size)));
}

static Term file_write_packed_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
  w->made = (intptr_t)f[1];
  w->size = f[2];
  w->item = f[3];
  if (w->size > (4ull << blk_cls(w->item)) || file_appends((int)w->hand)) {
    w->data = NULL;
    w->code = EINVAL;
    return file_write_packed_pack(e, w);
  }
  u32a* p = blk_ptr(e.mem, blk_loc(e.mem, w->item), 0);
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
  w->data = io_mem(malloc(w->size + 1));
  for (u64 i = 0; i < w->size; i++) {
    w->data[i] = (char)(p[i / 4] >> (8 * (i % 4)));
  }
#else
  w->data = (char*)p;
#endif
  io_sync();
  return io_work(w, file_write_at_call, file_write_packed_pack);
}

static void __attribute__((constructor)) file_write_packed_use(void) {
  io_eff(CID(File.write_packed_at), file_write_packed_run);
}

#endif
