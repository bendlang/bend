Term drawn_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  CAMetalLayer* layer = (CAMetalLayer*)win.contentView.layer;
  return io_tup(e, f[0], (Term)(u32)layer.drawableSize.width);
#elif defined(__linux__)
  BendWin* win = (BendWin*)(uintptr_t)io_hand_v(f[0]);
  return io_tup(e, f[0], (Term)win->img->width);
#else
  return io_tup(e, f[0], (Term)0);
#endif
}

Term backing_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  return io_tup(e, f[0], (Term)(u32)lround(win.backingScaleFactor));
#else
  return io_tup(e, f[0], (Term)1);
#endif
}

static void __attribute__((constructor)) drawn_use(void) {
  io_eff(CID(drawn), drawn_run);
  io_eff(CID(backing), backing_run);
}
