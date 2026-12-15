// IO
// ==

#include <limits.h>
#include <sys/stat.h>

// A zone's name: parts of letters, digits, "_", "-" and "+", with one "/"
// between them. A rule such as "<-03>3" is not one.
static bool io_zone_named(const char* s) {
  for (const char* p = s; *p != '\0'; p += 1) {
    char c    = *p;
    bool part = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')
      || (c >= '0' && c <= '9') || c == '_' || c == '-' || c == '+';
    if (!part && (c != '/' || p == s || p[1] == '/' || p[1] == '\0')) {
      return false;
    }
  }
  return *s != '\0';
}

// The name a zone file's path gives: what follows the last zoneinfo folder
// (macOS may keep it as zoneinfo.default) of the file the path leads to,
// links followed (/etc/localtime is a link to its zone's file) and spelled
// as the folder spells it. NULL unless that file is the one the system's
// zone folder holds under the name, and a zone's ("TZif" opens one).
static const char* io_zone_path(const char* path, char* buf) {
  char        full[PATH_MAX], real[PATH_MAX], magic[4] = { 0 };
  struct stat st;
  const char* s = NULL;
  if (realpath(path, buf) == NULL) {
    return NULL;
  }
  for (const char* z = buf; (z = strstr(z, "/zoneinfo")) != NULL; z += 1) {
    const char* end = z + 9;
    end += *end == '.' ? strcspn(end, "/") : 0;
    s    = *end == '/' ? end + 1 : s;
  }
  if (s == NULL || !io_zone_named(s) || snprintf(full, sizeof full,
    "/usr/share/zoneinfo/%s", s) >= (int)sizeof full
    || realpath(full, real) == NULL || strcmp(real, buf) != 0
    || stat(buf, &st) != 0 || !S_ISREG(st.st_mode)) {
    return NULL;
  }
  FILE* file = fopen(buf, "rb");
  if (file != NULL) {
    if (fread(magic, 1, 4, file) != 4) {
      magic[0] = '\0';
    }
    fclose(file);
  }
  return memcmp(magic, "TZif", 4) == 0 ? s : NULL;
}

static bool io_zone_same(const char* a, const char* b) {
  FILE* fa   = fopen(a, "rb");
  FILE* fb   = fopen(b, "rb");
  bool  same = fa != NULL && fb != NULL;
  for (size_t n = 4096; same && n == 4096;) {
    char xa[4096], xb[4096];
    n    = fread(xa, 1, sizeof xa, fa);
    same = fread(xb, 1, sizeof xb, fb) == n && memcmp(xa, xb, n) == 0;
  }
  if (fa != NULL) {
    fclose(fa);
  }
  if (fb != NULL) {
    fclose(fb);
  }
  return same;
}

// TZ, when set, is the process's zone: the path of a zone's file, or a
// name, which is one only when /usr/share/zoneinfo holds its file: "UTC0"
// and "BRT3" read as names and are rules. Unset (or naming /etc/localtime,
// which says the same), the system's zone is where /etc/localtime points;
// a system that keeps a copy there names the zone in /etc/timezone, which
// is believed only while that zone's file is the same as the copy.
Term io_zone_run(Env e, Term* f, IoWork* w) {
  char        buf[PATH_MAX], full[PATH_MAX], name[256] = "";
  const char* tz   = getenv("TZ");
  const char* got  = NULL;
  bool        copy = false;
  if (tz != NULL && *tz == ':') {
    tz += 1;
  }
  if (tz == NULL || strcmp(tz, "/etc/localtime") == 0) {
    got  = io_zone_path("/etc/localtime", buf);
    tz   = name;
    copy = true;
    FILE* file = got == NULL ? fopen("/etc/timezone", "r") : NULL;
    if (file != NULL) {
      if (fgets(name, sizeof name, file) != NULL) {
        name[strcspn(name, "\r\n")] = '\0';
      }
      fclose(file);
    }
  }
  if (got == NULL && !copy && *tz == '/' && tz[strlen(tz) - 1] != '/') {
    got = io_zone_path(tz, buf);
  } else if (got == NULL && io_zone_named(tz) && snprintf(full, sizeof full,
    "/usr/share/zoneinfo/%s", tz) < (int)sizeof full
    && (!copy || io_zone_same(full, "/etc/localtime"))) {
    got = io_zone_path(full, buf);
  }
  return got == NULL ? io_fail(e, ENOENT, NULL)
    : io_done(e, io_str(e, got, strlen(got)));
}

static void __attribute__((constructor)) io_zone_use(void) {
  io_eff(CID(IO.zone), io_zone_run);
}
