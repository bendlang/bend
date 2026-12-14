// Runs the window's events until its way into or out of fullscreen is
// over, 5 s at most.
static void full_settle(Term at) {
#ifdef __OBJC__
  NSWindow* win  = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(at);
  BendView* view = (BendView*)win.contentView;
  u64       end  = io_tick() + 5000000000ull;
  while ((view->full_busy || view->full_dirty) && io_tick() < end) {
    @autoreleasepool {
      NSEvent* ev = [NSApp nextEventMatchingMask:NSEventMaskAny
        untilDate:NSDate.distantPast inMode:NSDefaultRunLoopMode dequeue:YES];
      if (ev != nil) {
        [NSApp sendEvent:ev];
      } else {
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.01, true);
      }
      [view fullTick];
    }
  }
#endif
}

Term filled_run(Env e, Term* f, IoWork* w) {
  full_settle(f[0]);
#ifdef __OBJC__
  NSWindow* win  = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  BOOL      full = (win.styleMask & NSWindowStyleMaskFullScreen) != 0;
  BOOL      ok   = !full || win.contentView.bounds.size.width > (u32)f[1];
  return io_tup(e, f[0], (Term)(ok ? 1 : 0));
#else
  return io_tup(e, f[0], (Term)1);
#endif
}

// The size the image should have: on the Mac the one asked for, on X11,
// whose window keeps its size, the one it has.
Term left_run(Env e, Term* f, IoWork* w) {
  full_settle(f[0]);
#ifdef __OBJC__
  return io_tup(e, f[0], io_tup(e, f[1], f[2]));
#elif defined(__linux__)
  BendWin* win = (BendWin*)(uintptr_t)io_hand_v(f[0]);
  return io_tup(e, f[0], io_tup(e, (Term)win->img->width, (Term)win->img->height));
#else
  return io_tup(e, f[0], io_tup(e, (Term)0, (Term)0));
#endif
}

static void __attribute__((constructor)) limits_full_use(void) {
  io_eff(CID(filled), filled_run);
  io_eff(CID(left), left_run);
}
