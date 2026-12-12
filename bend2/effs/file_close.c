// File
// ====

#ifdef CID(File.read_line)
static int  file_line_sync(int fd);
static void file_line_drop(int fd);
#endif

#ifdef CID(File.buffered)
static bool file_pending(u64 hand);
static Term file_drain(IoWork* w, IoCall call, IoPack pack, bool report);
static void file_buffer_drop(int fd);
#endif

#if defined(CID(File.stdout)) || defined(CID(File.stderr))
static bool file_stream_flush(u64 hand);
#endif

// What File.read_line buffered goes back to a regular file first, so an
// fd shared past this handle (a child, a dup) reads on from the last line.
static Term file_close_pack(Env e, IoWork* w) {
  int fd = (int)w->hand;
#ifdef CID(File.buffered)
  file_buffer_drop(fd);
#endif
#ifdef CID(File.read_line)
  file_line_sync(fd);
  file_line_drop(fd);
#endif
  close(fd);
  return term_pak(CID(Unit), 0);
}

Term file_close_run(Env e, Term* f, IoWork* w) {
  w->hand = (intptr_t)io_hand_v(f[0]);
#if defined(CID(File.stdout)) || defined(CID(File.stderr))
  if (file_stream_flush(w->hand)) {
    return term_pak(CID(Unit), 0);
  }
#endif
#ifdef CID(File.buffered)
  if (file_pending(w->hand)) {
    return file_drain(w, NULL, file_close_pack, false);
  }
#endif
  return file_close_pack(e, w);
}

static void __attribute__((constructor)) file_close_use(void) {
  io_eff(CID(File.close), file_close_run);
}
