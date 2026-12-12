function window_resize_unavailable() {
  throw new Error("Window.open_resizable returned a window on the JS backend");
}

io_eff(CID(resize), window_resize_unavailable);
io_eff(CID(sized), window_resize_unavailable);
