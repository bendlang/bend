function window_zoom_zooms(window) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(zooms), window_zoom_zooms);
