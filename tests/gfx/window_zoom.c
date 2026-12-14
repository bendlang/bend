Term zooms_run(Env e, Term* f, IoWork* w) {
#ifdef __OBJC__
  NSUserDefaults* def = NSUserDefaults.standardUserDefaults;
  NSString*       act = [def stringForKey:@"AppleActionOnDoubleClick"];
  if (act == nil) {
    act = [def boolForKey:@"AppleMiniaturizeOnDoubleClick"] ? @"Minimize" : @"Maximize";
  }
  BOOL z = [act isEqualToString:@"Maximize"] || [act isEqualToString:@"Fill"];
  return io_tup(e, f[0], (Term)(z ? 1 : 0));
#else
  return io_tup(e, f[0], (Term)0);
#endif
}

static void __attribute__((constructor)) zooms_use(void) {
  io_eff(CID(zooms), zooms_run);
}
