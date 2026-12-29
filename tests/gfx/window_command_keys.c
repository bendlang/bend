// The test's keys, fed as the system's are: 1 on the Mac, 0 elsewhere.
// 0x1000000 in a key's flags is the test's own mark for a repeat.
#ifdef __OBJC__

static NSEvent* command_key(NSWindow* win, NSEventType type, NSString* s,
  u16 code, NSEventModifierFlags flags) {
  BOOL again = (flags & 0x1000000) != 0;
  return [NSEvent keyEventWithType:type location:NSZeroPoint
    modifierFlags:flags & ~0x1000000 timestamp:0
    windowNumber:win.windowNumber context:nil characters:s
    charactersIgnoringModifiers:s isARepeat:again keyCode:code];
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

// A modifier's key as a keyboard sends it: the flags carry 0x100 and the
// device's bit of each key held (0x2 the left Shift, 0x4 the right, 0x8
// the left Command) beside the modifier's own.
static void command_mod(NSWindow* win, u16 code, NSEventModifierFlags flags) {
  window_send(command_key(win, NSEventTypeFlagsChanged, @"", code,
    flags | 0x100));
}

Term feed_run(Env e, Term* f, IoWork* w) {
  NSWindow* win  = (__bridge NSWindow*)(void*)(uintptr_t)io_hand_v(f[0]);
  BendView* view = (BendView*)win.contentView;
  u32       step = (u32)f[1];
  NSNotification* came = [NSNotification notificationWithName:@"test"
    object:win];
  if (step == 2) {
    command_press(win, @"v", 9);
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 3) {
    [view windowDidResignKey:came];
    [view windowDidBecomeKey:came];
    window_send(command_key(win, NSEventTypeKeyDown, @"v", 9,
      NSEventModifierFlagCommand | 0x108));
    window_send(command_key(win, NSEventTypeKeyDown, @"v", 9,
      NSEventModifierFlagCommand | 0x108 | 0x1000000));
    window_send(command_key(win, NSEventTypeKeyUp, @"v", 9,
      NSEventModifierFlagCommand | 0x108));
    command_mod(win, 55, 0);
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 5) {
    u64 shift = NSEventModifierFlagShift;
    window_send(command_key(win, NSEventTypeFlagsChanged, @"", 56, shift));
    window_send(command_key(win, NSEventTypeFlagsChanged, @"", 60, shift));
    window_send(command_key(win, NSEventTypeFlagsChanged, @"", 60, shift));
    window_send(command_key(win, NSEventTypeFlagsChanged, @"", 56, 0));
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 6) {
    window_send(command_key(win, NSEventTypeKeyDown, @"w", 13,
      NSEventModifierFlagCommand | 0x1000000));
    window_send(command_key(win, NSEventTypeKeyUp, @"w", 13,
      NSEventModifierFlagCommand));
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 9) {
    u64 cmd = NSEventModifierFlagCommand;
    window_send(command_key(win, NSEventTypeKeyDown, @"!", 18,
      cmd | NSEventModifierFlagShift));
    window_send(command_key(win, NSEventTypeKeyDown, @"1", 18, cmd | 0x1000000));
    window_send(command_key(win, NSEventTypeKeyUp, @"1", 18, cmd));
    command_press(win, @"1", 18);
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 8) {
    window_send(command_key(win, NSEventTypeKeyDown, @"v", 9,
      NSEventModifierFlagCommand | 0x110));
    window_send(command_key(win, NSEventTypeKeyUp, @"v", 9,
      NSEventModifierFlagCommand | 0x110));
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 7) {
    u64 both = NSEventModifierFlagCommand | NSEventModifierFlagShift;
    window_send(command_key(win, NSEventTypeKeyDown, @"Z", 6, both));
    window_send(command_key(win, NSEventTypeKeyUp, @"Z", 6, both));
    return io_tup(e, f[0], (Term)1);
  }
  if (step == 4) {
    u64 shift = NSEventModifierFlagShift, command = NSEventModifierFlagCommand;
    command_mod(win, 56, shift | 0x2);
    command_mod(win, 55, shift | command | 0xA);
    command_mod(win, 60, shift | command | 0xE);
    command_mod(win, 60, shift | command | 0xA);
    command_mod(win, 55, shift | 0x2);
    command_mod(win, 56, 0);
    return io_tup(e, f[0], (Term)1);
  }
  command_flag(win, YES);
  if (step == 1) {
    [view windowDidResignKey:came];
    [view windowDidBecomeKey:came];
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
