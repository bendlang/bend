// IO
// ==

#include <limits.h>
#include <sys/stat.h>

#define IO_ZONES "/usr/share/zoneinfo/"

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

static bool io_zone_is(const char* path) {
  struct stat st;
  return stat(path, &st) == 0 && S_ISREG(st.st_mode);
}

// The name a zone file's path gives: what follows the zoneinfo folder of
// the file the path leads to, links followed (/etc/localtime is a link to
// its zone's file). NULL when it leads to no file, or to one outside a
// zoneinfo folder.
static const char* io_zone_path(const char* path, char* buf) {
  if (realpath(path, buf) == NULL || !io_zone_is(buf)) {
    return NULL;
  }
  const char* z = strstr(buf, "/zoneinfo");
  const char* s = z != NULL ? strchr(z + 1, '/') : NULL;
  return s != NULL && io_zone_named(s + 1) ? s + 1 : NULL;
}

// A name is one only when the system holds its zone: "UTC0" and "BRT3"
// read as names and are rules.
static const char* io_zone_file(const char* name, char* buf) {
  if (!io_zone_named(name) || strlen(name) >= PATH_MAX - sizeof IO_ZONES) {
    return NULL;
  }
  strcpy(buf, IO_ZONES);
  strcat(buf, name);
  return io_zone_is(buf) ? name : NULL;
}

// TZ, when set, is the process's zone: a name, or the path of a zone's
// file. Unset or empty (or naming /etc/localtime, which says the same), the
// system's zone is where /etc/localtime points; a system that keeps a copy
// there names the zone in /etc/timezone.
Term io_zone_run(Env e, Term* f, IoWork* w) {
  char        buf[PATH_MAX], name[256];
  const char* tz  = getenv("TZ");
  const char* got = NULL;
  if (tz != NULL && *tz == ':') {
    tz += 1;
  }
  if (tz == NULL || *tz == '\0' || strcmp(tz, "/etc/localtime") == 0) {
    got = io_zone_path("/etc/localtime", buf);
    tz  = "";
    FILE* file = got == NULL ? fopen("/etc/timezone", "r") : NULL;
    if (file != NULL) {
      if (fgets(name, sizeof name, file) != NULL) {
        name[strcspn(name, "\r\n")] = '\0';
        tz = name;
      }
      fclose(file);
    }
  }
  if (got == NULL) {
    got = *tz == '/' ? io_zone_path(tz, buf) : io_zone_file(tz, buf);
  }
  return got == NULL ? io_fail(e, ENOENT, NULL)
    : io_done(e, io_str(e, got, strlen(got)));
}

static void __attribute__((constructor)) io_zone_use(void) {
  io_eff(CID(IO.zone), io_zone_run);
}
