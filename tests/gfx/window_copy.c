// The clipboard's text, "" when it holds none.
Term held_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    NSString* text = [NSPasteboard.generalPasteboard
      stringForType:NSPasteboardTypeString];
    NSData* data = [text dataUsingEncoding:NSUTF8StringEncoding
      allowLossyConversion:YES];
    return io_tup(e, f[0], io_str(e, data == nil ? "" : (const char*)data.bytes,
      data == nil ? 0 : data.length));
  }
#else
  return io_tup(e, f[0], io_str(e, "", 0));
#endif
}

static void __attribute__((constructor)) held_use(void) {
  io_eff(CID(held), held_run);
}
