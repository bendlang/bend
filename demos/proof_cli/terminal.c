Term terminals_run(Env e, Term* f, IoWork* w) {
  return io_tup(e, term_pak(isatty(1) ? CID(True) : CID(False), 0),
    term_pak(isatty(2) ? CID(True) : CID(False), 0));
}

static void __attribute__((constructor)) terminals_use(void) {
  io_eff(CID(terminals), terminals_run);
}
