function terminals_run() {
  const tty = require('tty');
  return io_tup(tty.isatty(1), tty.isatty(2));
}

io_eff(CID(terminals), terminals_run);
