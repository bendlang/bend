// File
// ====

function file_write_result(file, b, offset, value) {
  const fs = require("fs");
  let at = 0;
  try {
    while (at < b.length) {
      const n = fs.writeSync(file, b, at, b.length - at,
        offset === null ? null : offset + at);
      // no progress would retry forever (#1445)
      if (n === 0) {
        return io_fail(5);
      }
      at += n;
    }
    return io_done(value);
  } catch (e) {
    return io_fail(Math.abs(e.errno ?? 5));
  }
}

function file_write_buffer(file, b, offset = null) {
  return io_tup(file, file_write_result(file, b, offset, { $: CID(Unit) }));
}

function file_write(file, data, k) {
  io_park_on(undefined, 0, k, () => file_write_buffer(file, io_bytes(data)), 0);
}

function file_write_bytes(file, data, k) {
  const b = io_unlist(data);
  if (b === null) {
    return io_tup(file, io_fail(22));
  }
  io_park_on(undefined, 0, k, () => file_write_buffer(file, b), 0);
}

// An fd can append without File.open's "a" (a shell's >> on stdout), so ask
// the fd, as C does, after the handles File.open made with "a". A host
// without bun:ffi (node) can't ask, and knows only those.
function file_appends(file) {
  if (io_file_append.has(file)) {
    return true;
  }
  try {
    const sys = io_sys();
    const flags = sys.fcntl(file, 3, 0);
    return flags >= 0 && (flags & (sys.mac ? 8 : 0x400)) !== 0;
  } catch (_) {
    return false;
  }
}

function file_write_at(file, offset, data, k) {
  const b = io_unlist(data);
  if (b === null || file_appends(file)) {
    return io_tup(file, io_fail(22));
  }
  io_park_on(undefined, 0, k, () => file_write_buffer(file, b, offset), 0);
}

function file_write_packed_at(file, offset, n, words, k) {
  if (n > 4 * words.length || file_appends(file)) {
    return io_tup(file, words, io_fail(22));
  }
  io_park_on(undefined, 0, k, () => {
    const b = new Uint8Array(n);
    const view = new DataView(b.buffer);
    let i = 0;
    for (; i + 4 <= n; i += 4) {
      view.setUint32(i, words[i / 4], true);
    }
    for (; i < n; i++) {
      b[i] = words[i >>> 2] >>> (8 * (i & 3));
    }
    return io_tup(file, words, file_write_result(file, b, offset, n));
  }, 0);
}

io_eff(CID(File.write_packed_at), file_write_packed_at);
io_eff(CID(File.write_at), file_write_at);
io_eff(CID(File.write), file_write);
io_eff(CID(File.write_bytes), file_write_bytes);
