// Mic
// ===

// A microphone that hears nothing.
function mic_open(rate) {
  if (rate < 8000 || rate > 192000) {
    return io_fail(22);
  }
  return io_done({ rate });
}

io_eff(CID(Mic.open), mic_open);
