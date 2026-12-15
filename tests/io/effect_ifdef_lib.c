Term answer_run(Env e, Term* f, IoWork* w) {
  return (Term)42;
}

static void __attribute__((constructor)) answer_use(void) {
#ifdef CID_answer
  io_eff(CID(answer), answer_run);
#endif
#ifndef CID_answer
#error imported CID guards must be namespaced
#endif
#if !defined(CID_answer)
#error imported CID guards must be namespaced
#endif
#if 0
#elif !defined(CID_answer)
#error imported CID guards must be namespaced
#endif
}
