function window_limits_full_probe(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(filled), window_limits_full_probe);
io_eff(CID(left), window_limits_full_probe);
