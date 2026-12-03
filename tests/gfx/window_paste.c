// The clipboard's text becomes `text` (cleared when it is empty); the answer
// is the text that was there, "" when there was none.
Term put_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    uint64_t n = 0;
    char* text = io_cstr(e, f[1], &n);
    NSPasteboard* board = NSPasteboard.generalPasteboard;
    NSString* was = [board stringForType:NSPasteboardTypeString];
    NSData* old = [was dataUsingEncoding:NSUTF8StringEncoding
      allowLossyConversion:YES];
    Term got = io_str(e, old == nil ? "" : (const char*)old.bytes,
      old == nil ? 0 : old.length);
    [board clearContents];
    if (n > 0) {
      [board setString:[[NSString alloc] initWithBytes:text length:n
        encoding:NSUTF8StringEncoding] forType:NSPasteboardTypeString];
    }
    free(text);
    return io_tup(e, f[0], got);
  }
#else
  return io_tup(e, f[0], io_str(e, "", 0));
#endif
}

static void __attribute__((constructor)) put_use(void) {
  io_eff(CID(put), put_run);
}
