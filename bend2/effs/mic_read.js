// Mic
// ===

function mic_read(mic) {
  return io_tup(mic, { $: CID(Nil) });
}

io_eff(CID(Mic.read), mic_read);
