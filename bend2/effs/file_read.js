// File
// ====

// read(2) answers what is there, not what was asked: a pipe, a terminal
// and a short read all stop before max. Fill the buffer or reach EOF, so
// a caller that asked for n bytes gets n unless the file ends first; a
// line stops after its '\n', read a byte at a time so nothing past it
// leaves the file. An error after some bytes answers them (a pipe has
// already given them up). Bun's readSync skips the syscall for 0 bytes,
// so a 0-byte read goes through readvSync and fails on a bad handle as C
// does; neither needs bun:ffi, which node lacks.
// max is a cap, not a size: the buffer starts at what a regular file holds
// past the given offset (one byte more, to see its end) or 64 KiB. It doubles
// up to max as bytes arrive, so a read capped far above the available data
// commits only what it reads (#1983). A line starts at 64 KiB whatever the file.
function file_read_room(fs, file, len, line, offset) {
  let room = 65536;
  try {
    // A cap within room already determines the buffer size.
    const st = line || len <= room ? null : fs.fstatSync(file);
    if (st?.isFile()) {
      room = Math.max(room, st.size - (offset ?? 0) + 1);
    }
  } catch {}
  return Math.max(Math.min(len, room), 1);
}

function file_read_result(file, max, offset, pack, line) {
  const fs = require("fs");
  const len = Math.min(max, 2147483647);
  let b = new Uint8Array(file_read_room(fs, file, len, line, offset));
  let got = 0;
  do {
    if (got === b.length) {
      const c = new Uint8Array(Math.min(len, b.length * 2));
      c.set(b);
      b = c;
    }
    const want = line && got < len ? 1 : Math.min(b.length, len) - got;
    let n;
    try {
      const at = offset === null ? null : offset + got;
      n = want === 0 ? fs.readvSync(file, [b.subarray(0, 0)], at)
        : fs.readSync(file, b, got, want, at);
    } catch (e) {
      // libuv retries EINTR for most calls, but not for read
      if (Math.abs(e.errno) === 4) {
        continue;
      }
      if (got === 0) {
        return io_fail(Math.abs(e.errno ?? 5));
      }
      break;
    }
    if (n === 0) {
      break;
    }
    got += n;
  } while (got < len && !(line && b[got - 1] === 10));
  return io_done(pack(b, got));
}

function file_read_with(file, max, offset, pack, line = false) {
  return io_tup(file, file_read_result(file, max, offset, pack, line));
}

function file_read(file, max, k) {
  io_park_on(undefined, 0, k,
    () => file_read_with(file, max, null, io_text), 0);
}

function file_read_line(file, max, k) {
  io_park_on(undefined, 0, k,
    () => file_read_with(file, max, null, io_text, true), 0);
}

function file_read_bytes(file, max, k) {
  io_park_on(undefined, 0, k,
    () => file_read_with(file, max, null, io_list), 0);
}

function file_read_at(file, offset, max, k) {
  io_park_on(undefined, 0, k,
    () => file_read_with(file, max, offset, io_list), 0);
}

function file_read_packed_at(file, offset, n, words, k) {
  if (n > 4 * words.length) {
    return io_tup(file, words, io_fail(22));
  }
  function pack(b, got) {
    const view = new DataView(b.buffer, b.byteOffset, got);
    let i = 0;
    for (; i + 4 <= got; i += 4) {
      words[i / 4] = view.getUint32(i, true);
    }
    if (i < got) {
      let last = 0;
      for (let j = got; j > i; j--) {
        last = last << 8 | b[j - 1];
      }
      words[i / 4] = last;
    }
    return got;
  }
  io_park_on(undefined, 0, k,
    () => io_tup(file, words, file_read_result(file, n, offset, pack, false)), 0);
}

io_eff(CID(File.read_packed_at), file_read_packed_at);
io_eff(CID(File.read), file_read);
io_eff(CID(File.read_line), file_read_line);
io_eff(CID(File.read_bytes), file_read_bytes);
io_eff(CID(File.read_at), file_read_at);
