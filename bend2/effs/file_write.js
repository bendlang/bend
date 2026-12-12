// File
// ====

// Mark borrowed standard handles above the fd range. An ordinary File.open
// may itself get fd 1 or 2, and still owns and closes it.
const FILE_STD = 2 ** 32;
const FILE_ROOM = 65536;

function file_result(file, error) {
  return io_tup(file, error ? io_fail(error.code) : io_done({ $: CID(Unit) }));
}

// On failure, at is the first byte a buffered retry must send.
function file_send(fd, b, offset = null, at = 0, end = b.length) {
  const fs = require("fs");
  while (at < end) {
    try {
      const n = fs.writeSync(fd, b, at, end - at,
        offset === null ? null : offset + at);
      // no progress would retry forever (#1445)
      if (n === 0) {
        return { at, code: 5 };
      }
      at += n;
    } catch (e) {
      const code = Math.abs(e.errno ?? 5);
      if (code !== 4) {
        return { at, code };
      }
    }
  }
}

class FileBuffer {
  constructor(file) {
    this.file = file;
    this.n = 0;
  }

  put(b) {
    if (b.length > 0) {
      this.data ??= new Uint8Array(FILE_ROOM);
      this.data.set(b, this.n);
      this.n += b.length;
    }
    return file_result(this.file);
  }

  flush() {
    if (this.n > 0) {
      this.error = file_send(this.file, this.data, null, this.error?.at, this.n);
      if (!this.error) this.n = 0;
      return this.error;
    }
  }

  // Close and exit have no Result. Retry a pending suffix, but don't turn
  // a failure already handed to the program into a fatal error.
  finish() {
    const reported = this.error;
    if (this.flush() && !reported) {
      return "bend: a short write on a buffered file";
    }
  }
}

function file_buffered(file) {
  if (file < FILE_STD) {
    const files = io_active.files ??= new Map();
    io_active.flush ??= () => {
      let error;
      for (const buf of files.values()) {
        error = buf.finish() ?? error;
      }
      files.clear();
      if (error) throw error;
    };
    if (!files.has(file)) files.set(file, new FileBuffer(file));
  }
  return file;
}

function file_flush(file, k) {
  const buf = io_active.files?.get(file);
  if (!buf?.n) {
    if (file === FILE_STD + 1) io_sync();
    return file_result(file);
  }
  io_park_on(undefined, 0, k, () => file_result(file, buf.flush()), 0);
}

function file_write_data(file, b, k) {
  if (file >= FILE_STD) {
    if (file === FILE_STD + 1) {
      io_std(b);
    } else {
      io_sync();
      io_out(2, b);
    }
    return file_result(file);
  }
  const buf = io_active.files?.get(file);
  if (buf && !buf.error && buf.n + b.length < FILE_ROOM) {
    return buf.put(b);
  }
  // Drain before accepting new bytes. A large write needs no staging copy.
  io_park_on(undefined, 0, k, () => {
    const error = buf?.flush();
    if (error) return file_result(file, error);
    return buf && b.length < FILE_ROOM ? buf.put(b)
      : file_result(file, file_send(file, b));
  }, 0);
}

function file_write(file, data, k) {
  return file_write_data(file, io_bytes(data), k);
}

function file_write_bytes(file, data, k) {
  const b = io_unlist(data);
  return b === null ? io_tup(file, io_fail(22)) : file_write_data(file, b, k);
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
  const fd = file >>> 0;
  if (b === null || file_appends(fd)) {
    return io_tup(file, io_fail(22));
  }
  io_park_on(undefined, 0, k, () => file_result(file,
    io_active.files?.get(file)?.flush() ?? file_send(fd, b, offset)), 0);
}

io_eff(CID(File.stdout), () => FILE_STD + 1);
io_eff(CID(File.stderr), () => FILE_STD + 2);
io_eff(CID(File.buffered), file_buffered);
io_eff(CID(File.flush), file_flush);
io_eff(CID(File.write_at), file_write_at);
io_eff(CID(File.write), file_write);
io_eff(CID(File.write_bytes), file_write_bytes);
