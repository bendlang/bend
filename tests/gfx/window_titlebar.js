function window_titlebar_bar(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(bar), window_titlebar_bar);
io_eff(CID(top), window_titlebar_bar);
