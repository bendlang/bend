#ifdef __OBJC__
#include <fcntl.h>
#include <sys/file.h>

static NSArray<NSPasteboardItem*>* window_paste_kept;
#endif

// Keeps the clipboard as it is, every item in every type it has, for give
// to put back. The clipboard is one per user: a lock held until the
// program ends makes a second run of this test (or of window_copy's, which
// takes the same lock) wait for the first.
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
    window_paste_kept = kept;
  }
#endif
  return f[0];
}

// Puts back what keep kept.
Term give_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    [NSPasteboard.generalPasteboard clearContents];
    if (window_paste_kept.count > 0) {
      [NSPasteboard.generalPasteboard writeObjects:window_paste_kept];
    }
  }
#endif
  return f[0];
}

// The clipboard's text becomes `text` (cleared when it is empty).
Term put_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  @autoreleasepool {
    uint64_t n = 0;
    char* text = io_cstr(e, f[1], &n);
    NSPasteboard* board = NSPasteboard.generalPasteboard;
    [board clearContents];
    if (n > 0) {
      [board setString:[[NSString alloc] initWithBytes:text length:n
        encoding:NSUTF8StringEncoding] forType:NSPasteboardTypeString];
    }
    free(text);
  }
#endif
  return f[0];
}

static void __attribute__((constructor)) put_use(void) {
  io_eff(CID(keep), keep_run);
  io_eff(CID(give), give_run);
  io_eff(CID(put), put_run);
}
