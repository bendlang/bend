// IO
// ==

#ifdef __linux__
#include <sys/random.h>
#endif

// One word from the host's entropy source: getrandom never returns short
// for a request this small once the pool is ready. It answers in place, as
// IO.now does: a trip to a helper thread costs far more than the draw.
Term io_random_u32_run(Env e, Term* f, IoWork* w) {
  u32 word;
#ifdef __APPLE__
  arc4random_buf(&word, sizeof(word));
#else
  if (getrandom(&word, sizeof(word), 0) < 0) {
    return io_fail(e, (u32)errno, NULL);
  }
#endif
  return io_done(e, word);
}

static void __attribute__((constructor)) io_random_u32_use(void) {
  io_eff(CID(IO.random_u32), io_random_u32_run);
}
