function window_scale_drawn(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(drawn), window_scale_drawn);
io_eff(CID(backing), window_scale_drawn);
