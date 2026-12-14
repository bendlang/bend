// Window
// ======

function window_click_time(window) {
  return io_tup(window, 500);
}

io_eff(CID(Window.click_time), window_click_time);
