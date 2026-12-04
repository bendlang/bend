Term bar_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  CGFloat   bar = win.frame.size.height - win.contentView.frame.size.height;
  return io_tup(e, f[0], (Term)(u32)lround(bar));
#else
  return io_tup(e, f[0], (Term)0);
#endif
}

Term top_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  return io_tup(e, f[0], (Term)(u32)lround(NSMaxY(win.frame)));
#else
  return io_tup(e, f[0], (Term)0);
#endif
}

static void __attribute__((constructor)) bar_use(void) {
  io_eff(CID(bar), bar_run);
  io_eff(CID(top), top_run);
}
