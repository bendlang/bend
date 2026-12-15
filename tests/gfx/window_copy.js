function window_copy_held(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(keep), window_copy_held);
io_eff(CID(give), window_copy_held);
io_eff(CID(held), window_copy_held);
