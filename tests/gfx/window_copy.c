#ifdef __OBJC__
#include <fcntl.h>
#include <sys/file.h>

static NSArray<NSPasteboardItem*>* window_copy_kept;
#endif

// Keeps the clipboard as it is, every item in every type it has, for give
// to put back. The clipboard is one per user: a lock held until the
// program ends makes a second run of this test wait for the first.
Term keep_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    int lock = open("/tmp/bend-window-copy.lock", O_RDONLY | O_CREAT, 0644);
    if (lock >= 0) {
      flock(lock, LOCK_EX);
    }
    NSMutableArray<NSPasteboardItem*>* kept = [NSMutableArray array];
    for (NSPasteboardItem* item in
      NSPasteboard.generalPasteboard.pasteboardItems) {
      NSPasteboardItem* copy = [[NSPasteboardItem alloc] init];
      for (NSPasteboardType type in item.types) {
        NSData* data = [item dataForType:type];
        if (data != nil) {
          [copy setData:data forType:type];
        }
      }
      [kept addObject:copy];
    }
    window_copy_kept = kept;
  }
#endif
  return f[0];
}

// Puts back what keep kept.
Term give_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    [NSPasteboard.generalPasteboard clearContents];
    if (window_copy_kept.count > 0) {
      [NSPasteboard.generalPasteboard writeObjects:window_copy_kept];
    }
  }
#endif
  return f[0];
}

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
  io_eff(CID(keep), keep_run);
  io_eff(CID(give), give_run);
  io_eff(CID(held), held_run);
}
