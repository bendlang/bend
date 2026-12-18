// IO
// ==

// Only the loop touches the queue. From dispatch to wake one helper owns
// the pool and its root; the loop can still step on its own stack.
static IoWork* io_evals;

static void io_eval_call(IoWork* w) {
  if (!io_stk) pool_stack();
  io_lane = IO_EVAL;
  Term result = io_apply((Env){ CORPUS, ALC }, w->item, 0);
  __atomic_store_n(&w->item, result, __ATOMIC_RELEASE);
}

static Term io_eval_pack(Env e, IoWork* w) {
  // Acquire the result and pool state before handing off to the next owner.
  Term result = __atomic_load_n(&w->item, __ATOMIC_ACQUIRE);
  if (io_evals) {
    io_work(io_pop(&io_evals), io_eval_call, io_eval_pack);
  } else {
    io_lane = IO_MAIN;
  }
  return result;
}

Term io_eval_run(Env e, Term* f, IoWork* w) {
  w->item = f[0];
  if (io_lane == IO_SOLO) {
    io_push(&io_evals, w);
    return IO_PARK;
  }
  io_lane = IO_SOLO;
  return io_work(w, io_eval_call, io_eval_pack);
}

static void __attribute__((constructor)) io_eval_use(void) {
  io_eff(CID(IO.eval), io_eval_run);
}
