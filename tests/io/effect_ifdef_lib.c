Term answer_run(Env e, Term* f, IoWork* w) {
  return (Term)42;
}

static void __attribute__((constructor)) answer_use(void) {
#ifdef CID_answer
  io_eff(CID(answer), answer_run);
#endif
}
