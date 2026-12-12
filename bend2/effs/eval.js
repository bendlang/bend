// IO
// ==

// The closure stays on the JS thread; its continuation yields as on C.
function io_eval(f, k) {
  io_push(k, f(0), false);
}

io_eff(CID(IO.eval), io_eval);
