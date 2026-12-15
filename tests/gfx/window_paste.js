function window_paste_put(window, text) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(keep), window_paste_put);
io_eff(CID(give), window_paste_put);
io_eff(CID(put), window_paste_put);
