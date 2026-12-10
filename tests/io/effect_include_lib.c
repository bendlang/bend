#if 0
#include "effect_include_missing.c"
#endif

# include "effect_include_value.c" // The file is beside this effect.

static Term answer_run(Env e, Term* f, IoWork* w) {
  return answer_value();
}

static void __attribute__((constructor)) answer_use(void) {
  io_eff(CID(answer), answer_run);
}
