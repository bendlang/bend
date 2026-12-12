Term resize_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  [win setContentSize:NSMakeSize(321, 189)];
#elif defined(__linux__)
  BendWin* win = (BendWin*)(uintptr_t)io_hand_v(f[0]);
  XResizeWindow(win->dpy, win->win, 321, 189);
  XSync(win->dpy, False);
#endif
  return f[0];
}

Term sized_run(Env e, Term* f, IoWork* w) {
  bool ok = false;
#ifdef __OBJC__
  NSWindow* win = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  CAMetalLayer* layer = (CAMetalLayer*)win.contentView.layer;
  ok = (win.styleMask & NSWindowStyleMaskResizable)
    && CGSizeEqualToSize(layer.drawableSize, CGSizeMake(321, 189));
#elif defined(__linux__)
  BendWin* win = (BendWin*)(uintptr_t)io_hand_v(f[0]);
  XSizeHints hints;
  long flags;
  ok = XGetWMNormalHints(win->dpy, win->win, &hints, &flags)
    && hints.min_width < 256 && hints.max_width >= 321
    && win->img->width == 321 && win->img->height == 189;
#endif
  return io_tup(e, f[0], term_pak(ok ? CID(True) : CID(False), 0));
}

static void __attribute__((constructor)) resize_use(void) {
  io_eff(CID(resize), resize_run);
  io_eff(CID(sized), sized_run);
}
