// IO
// ==

// As zone.c, from the same files, so both lanes give a machine's zone the
// same name (Intl names some zones by an older alias). A browser has no
// files: there the name is Intl's.
function io_zone_named(s) {
  return /^[A-Za-z0-9_+-]+(\/[A-Za-z0-9_+-]+)*$/.test(s);
}

function io_zone_is(fs, path) {
  try {
    return fs.statSync(path).isFile();
  } catch (_) {
    return false;
  }
}

function io_zone_path(fs, path) {
  let real;
  try {
    real = fs.realpathSync(path);
  } catch (_) {
    return null;
  }
  const z    = real.indexOf("/zoneinfo");
  const cut  = z < 0 ? -1 : real.indexOf("/", z + 1);
  const name = cut < 0 ? "" : real.slice(cut + 1);
  return io_zone_is(fs, real) && io_zone_named(name) ? name : null;
}

function io_zone_file(fs, name) {
  return io_zone_named(name) && io_zone_is(fs, "/usr/share/zoneinfo/" + name)
    ? name : null;
}

function io_zone_now() {
  if (typeof process === "undefined") {
    const name = Intl.DateTimeFormat().resolvedOptions().timeZone ?? "";
    return io_zone_named(name) ? name : null;
  }
  const fs = require("fs");
  // An empty TZ is an unset one: Bun cannot tell them apart.
  let tz  = process.env.TZ ?? "";
  let got = null;
  if (tz.startsWith(":")) {
    tz = tz.slice(1);
  }
  if (tz === "" || tz === "/etc/localtime") {
    got = io_zone_path(fs, "/etc/localtime");
    tz  = "";
    if (got === null) {
      try {
        tz = fs.readFileSync("/etc/timezone", "utf8").split(/[\r\n]/)[0];
      } catch (_) {
      }
    }
  }
  return got ?? (tz.startsWith("/") ? io_zone_path(fs, tz)
    : io_zone_file(fs, tz));
}

function io_zone() {
  const got = io_zone_now();
  return got === null ? io_fail(2) : io_done(got);
}

io_eff(CID(IO.zone), io_zone);
