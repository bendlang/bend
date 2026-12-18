// A single CPU with no clock or descriptors. Calls run inline; as on a
// helper, each answer goes back to the loop before its continuation runs.
static Term io_work(IoWork* w, IoCall call, IoPack pack) {
  call(w);
  w->pack = pack;
  io_push(&io_jobs, w);
  io_busy += 1;
  return IO_PARK;
}

static void io_take(Env e) {
  while (io_jobs) {
    io_resume(e, io_pop(&io_jobs));
    io_busy -= 1;
  }
}

static void io_wait(Env e, bool block) {
  if (io_park) err_fail("no timers or descriptors");
  io_take(e);
}

int main(void) {
  io_loop(corpus_setup(false, 1, 1 << 20));
  io_sync();
  return 0;
}
