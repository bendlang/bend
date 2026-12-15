// Window
// ======

function window_copy(window, text) {
  const code = process.platform === "darwin" ? 45 : 95;
  const why = "Window.copy: build a native binary and run it from a desktop session";
  return io_tup(window, { $: CID(Fail), error: io_tup(code, why) });
}

io_eff(CID(Window.copy), window_copy);
