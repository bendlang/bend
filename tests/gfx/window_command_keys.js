function window_command_keys_feed(window, step) {
  throw new Error("Window.open returned a window on the JS backend");
}

io_eff(CID(feed), window_command_keys_feed);
