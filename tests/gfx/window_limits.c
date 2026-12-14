// The size the image should have: on the Mac the one asked for, on X11,
// whose window keeps its size, the one it has.
static Term limits_answer(Env e, Term at, Term w, Term h) {
#ifdef __OBJC__
  return io_tup(e, at, io_tup(e, w, h));
#elif defined(__linux__)
  BendWin* win = (BendWin*)(uintptr_t)io_hand_v(at);
  return io_tup(e, at, io_tup(e, (Term)win->img->width, (Term)win->img->height));
#else
  return io_tup(e, at, io_tup(e, (Term)0, (Term)0));
#endif
}

Term drag_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  [win setContentSize:NSMakeSize((u32)f[1], (u32)f[2])];
#endif
  return limits_answer(e, f[0], f[1], f[2]);
}

Term fit_run(Env e, Term* f, IoWork* w) {
  return limits_answer(e, f[0], f[1], f[2]);
}

Term loose_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  return io_tup(e, f[0], (Term)((win.styleMask & NSWindowStyleMaskResizable) != 0));
#else
  return io_tup(e, f[0], (Term)0);
#endif
}

static void __attribute__((constructor)) limits_use(void) {
  io_eff(CID(drag), drag_run);
  io_eff(CID(fit), fit_run);
  io_eff(CID(loose), loose_run);
}
