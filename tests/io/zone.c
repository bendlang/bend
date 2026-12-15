// Set or unset TZ, for zone to read: "-" unsets it.
Term put_tz_run(Env e, Term* f, IoWork* w) {
  uint64_t n = 0;
  char* value = io_cstr(e, f[0], &n);
  if (strcmp(value, "-") == 0) unsetenv("TZ"); else setenv("TZ", value, 1);
  free(value);
  return term_pak(CID(Unit), 0);
}

static void __attribute__((constructor)) put_tz_use(void) {
  io_eff(CID(put_tz), put_tz_run);
}
