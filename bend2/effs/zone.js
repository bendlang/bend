// IO
// ==

// As zone.c: TZ, when set, is the process's zone, name or not; unset, the
// host's own, which Intl names.
function io_zone_name(s) {
  if (s.startsWith(":")) s = s.slice(1);
  const z = s.indexOf("/zoneinfo");
  if (z >= 0) {
    const cut = s.indexOf("/", z + 1);
    if (cut < 0) return null;
    s = s.slice(cut + 1);
  } else if (s.startsWith("/")) {
    return null;
  }
  return /^[A-Za-z0-9_+\/-]+$/.test(s) ? s : null;
}

function io_zone() {
  const tz = Object.hasOwn(process.env, "TZ") ? process.env.TZ : undefined;
  let got = null;
  if (tz !== undefined) {
    got = io_zone_name(tz);
  } else {
    try {
      got = io_zone_name(Intl.DateTimeFormat().resolvedOptions().timeZone || "");
    } catch (_) {
      got = null;
    }
  }
  return got === null ? io_fail(2) : io_done(got);
}

io_eff(CID(IO.zone), io_zone);
