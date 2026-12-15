// IO
// ==

// As zone.c, from the same files, so both lanes give a machine's zone the
// same name (Intl names some zones by an older alias). A browser has no
// files: there the name is Intl's.
function io_zone_named(s) {
  return /^[A-Za-z0-9_+-]+(\/[A-Za-z0-9_+-]+)*$/.test(s);
}

// realpathSync.native spells the path as the folder does, as realpath(3).
function io_zone_path(fs, path) {
  const magic = Buffer.alloc(4);
  let file;
  try {
    const real = fs.realpathSync.native(path);
    // the last zoneinfo folder (macOS may keep it as zoneinfo.default)
    const name = /^.*\/zoneinfo(?:\.[^\/]*)?\/(.+)$/.exec(real)?.[1] ?? "";
    if (!io_zone_named(name) || !fs.statSync(real).isFile()
      || fs.realpathSync.native("/usr/share/zoneinfo/" + name) !== real) {
      return null;
    }
    file = fs.openSync(real, "r");
    fs.readSync(file, magic, 0, 4, 0);
    return magic.toString("latin1") === "TZif" ? name : null;
  } catch (_) {
    return null;
  } finally {
    if (file !== undefined) {
      fs.closeSync(file);
    }
  }
}

// /etc/timezone is believed only while its zone's file is the same as the
// copy in /etc/localtime.
function io_zone_same(fs, a, b) {
  try {
    return fs.readFileSync(a).equals(fs.readFileSync(b));
  } catch (_) {
    return false;
  }
}

function io_zone_now() {
  if (typeof process === "undefined") {
    const name = Intl.DateTimeFormat().resolvedOptions().timeZone ?? "";
    return io_zone_named(name) ? name : null;
  }
  const fs  = require("fs");
  const dir = "/usr/share/zoneinfo/";
  // Bun reads an empty TZ it inherited as undefined, as an unset one, but
  // lists it among the environment's keys.
  const set = Object.keys(process.env).includes("TZ");
  let tz    = process.env.TZ ?? (set ? "" : null);
  let got   = null;
  let copy  = false;
  if (tz !== null && tz.startsWith(":")) {
    tz = tz.slice(1);
  }
  if (tz === null || tz === "/etc/localtime") {
    got  = io_zone_path(fs, "/etc/localtime");
    tz   = "";
    copy = true;
    if (got === null) {
      try {
        tz = fs.readFileSync("/etc/timezone", "utf8").split(/[\r\n]/)[0];
      } catch (_) {
      }
    }
  }
  if (got === null && !copy && tz.startsWith("/") && !tz.endsWith("/")) {
    got = io_zone_path(fs, tz);
  } else if (got === null && io_zone_named(tz)
    && (!copy || io_zone_same(fs, dir + tz, "/etc/localtime"))) {
    got = io_zone_path(fs, dir + tz);
  }
  return got;
}

function io_zone() {
  const got = io_zone_now();
  return got === null ? io_fail(2) : io_done(got);
}

io_eff(CID(IO.zone), io_zone);
