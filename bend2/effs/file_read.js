// File
// ====

// read(2) answers what is there, not what was asked: a pipe, a terminal
// and a short read all stop before max. Fill the buffer or reach EOF, so
// a caller that asked for n bytes gets n unless the file ends first; a
// line stops after '\n'. Read ahead only for read-only regular files:
// Node has no seek to undo prefetch before a write on a writable handle.
// Pipes still read a byte at a time, so closing can't swallow later lines.
// An error after some bytes returns those bytes. Bun skips 0-byte readSync,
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

function file_read_line_buffer(fs, file) {
  try {
    if (!fs.fstatSync(file).isFile()) return null;
  } catch {
    return null;
  }
  return { data: Buffer.allocUnsafe(16384), head: 0, tail: 0 };
}

function file_read_grow(b, len) {
  const next = new Uint8Array(Math.min(len, b.length * 2));
  next.set(b);
  return next;
}

function file_read_with(file, max, offset, pack, line = false) {
  const fs = require("fs");
  const len = Math.min(max, 2147483647);
  const handle = offset === null && len > 0 ? io_files.get(file) : null;
  if (line && handle?.mode === "r" && handle.ahead === undefined) {
    handle.ahead = file_read_line_buffer(fs, file);
  }
  const ahead = handle?.ahead;
  let b;
  let got = 0;
  for (;;) {
    const buffered = ahead && (line || ahead.head < ahead.tail);
    if (!buffered) {
      b ??= new Uint8Array(file_read_room(fs, file, len, line, offset));
      if (got === b.length) b = file_read_grow(b, len);
    }
    let n;
    try {
      if (buffered) {
        if (ahead.head === ahead.tail) {
          ahead.tail = fs.readSync(file, ahead.data, 0, ahead.data.length, null);
          ahead.head = 0;
        }
      } else {
        const want = line && got < len ? 1 : Math.min(b.length, len) - got;
        const at = offset === null ? null : offset + got;
        n = want === 0 ? fs.readvSync(file, [b.subarray(0, 0)], at)
          : fs.readSync(file, b, got, want, at);
      }
    } catch (e) {
      // libuv retries EINTR for most calls, but not for read
      if (Math.abs(e.errno) === 4) {
        continue;
      }
      if (got === 0) {
        return io_tup(file, io_fail(Math.abs(e.errno ?? 5)));
      }
      break;
    }
    if (buffered) {
      const end = Math.min(ahead.tail, ahead.head + len - got);
      const chunk = ahead.data.subarray(ahead.head, end);
      const nl = line ? chunk.indexOf(10) : -1;
      n = nl < 0 ? chunk.length : nl + 1;
      ahead.head += n;
      // A whole answer in the buffer needs no copy. Across a refill,
      // assemble bytes first so a split UTF-8 character decodes once.
      if (got === 0 && (nl >= 0 || n === len || n === 0)) {
        return io_tup(file, io_done(pack(chunk, n)));
      }
      b ??= new Uint8Array(file_read_room(fs, file, len, line, offset));
      if (got + n > b.length) b = file_read_grow(b, len);
      b.set(n === chunk.length ? chunk : chunk.subarray(0, n), got);
    }
    got += n;
    if (n === 0 || got === len || (line && b[got - 1] === 10)) break;
  }
  return io_tup(file, io_done(pack(b, got)));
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

io_eff(CID(File.read), file_read);
io_eff(CID(File.read_line), file_read_line);
io_eff(CID(File.read_bytes), file_read_bytes);
io_eff(CID(File.read_at), file_read_at);
