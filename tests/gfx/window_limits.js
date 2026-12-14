function window_limits_probe(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(drag), window_limits_probe);
io_eff(CID(fit), window_limits_probe);
io_eff(CID(loose), window_limits_probe);
