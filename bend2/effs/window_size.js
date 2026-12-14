// Window
// ======

function window_size(window) {
  return io_tup(window, io_tup(0, 0));
}

io_eff(CID(Window.size), window_size);
