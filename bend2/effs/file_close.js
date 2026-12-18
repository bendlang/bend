// File
// ====

function file_close(file) {
  if (file >= 2 ** 32) {
    if (file === 2 ** 32 + 1) io_sync();
    return { $: CID(Unit) };
  }
  const buf = io_active.files?.get(file);
  if (buf) {
    io_active.files.delete(file);
    io_sync();
  }
  const error = buf?.finish();
  const fs = require("fs");
  try {
    fs.closeSync(file);
  } catch (e) {
  }
  io_file_append.delete(file);
  if (error) throw error;
  return { $: CID(Unit) };
}

io_eff(CID(File.close), file_close);
