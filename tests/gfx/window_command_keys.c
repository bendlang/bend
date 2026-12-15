// The test's keys, fed as the system's are: 1 on the Mac, 0 elsewhere.
#ifdef __OBJC__

static NSEvent* command_key(NSWindow* win, NSEventType type, NSString* s,
  u16 code, NSEventModifierFlags flags) {
  return [NSEvent keyEventWithType:type location:NSZeroPoint
    modifierFlags:flags timestamp:0 windowNumber:win.windowNumber context:nil
    characters:s charactersIgnoringModifiers:s isARepeat:NO keyCode:code];
}

static void command_flag(NSWindow* win, BOOL down) {
  window_send(command_key(win, NSEventTypeFlagsChanged, @"", 55,
    down ? NSEventModifierFlagCommand : 0));
}

static void command_press(NSWindow* win, NSString* s, u16 code) {
  window_send(command_key(win, NSEventTypeKeyDown, s, code,
    NSEventModifierFlagCommand));
  window_send(command_key(win, NSEventTypeKeyUp, s, code,
    NSEventModifierFlagCommand));
}

Term feed_run(Env e, Term* f, IoWork* w) {
  NSWindow* win  = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  BendView* view = (BendView*)win.contentView;
  u32       step = (u32)f[1];
  if (step == 2) {
    command_press(win, @"v", 9);
    return io_tup(e, f[0], (Term)1);
  }
  command_flag(win, YES);
  if (step == 1) {
    NSNotification* note = [NSNotification notificationWithName:@"test"
      object:win];
    [view windowDidResignKey:note];
    [view windowDidBecomeKey:note];
    command_flag(win, YES);
  }
  command_press(win, step == 0 ? @"d" : @"a", step == 0 ? 2 : 0);
  command_flag(win, NO);
  return io_tup(e, f[0], (Term)1);
}

#else

Term feed_run(Env e, Term* f, IoWork* w) {
  return io_tup(e, f[0], (Term)0);
}

#endif

static void __attribute__((constructor)) feed_use(void) {
  io_eff(CID(feed), feed_run);
}
