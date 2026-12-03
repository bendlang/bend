// IO
// ==

#include <unistd.h>

// A zone's name out of a TZ value or a path: what follows the "zoneinfo"
// folder, or all of a value that is not a path. NULL when it is not a name:
// a rule such as "<-03>3", a path outside zoneinfo, nothing.
static const char* io_zone_name(const char* s) {
  if (s == NULL) return NULL;
  if (*s == ':') s++;
  const char* z = strstr(s, "/zoneinfo");
  if (z != NULL) {
    s = strchr(z + 1, '/');
    if (s == NULL) return NULL;
    s++;
  } else if (*s == '/') {
    return NULL;
  }
  if (*s == '\0') return NULL;
  for (const char* p = s; *p != '\0'; p++) {
    char c = *p;
    int ok = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')
      || (c >= '0' && c <= '9') || c == '_' || c == '-' || c == '+' || c == '/';
    if (!ok) return NULL;
  }
  return s;
}

// TZ, when set, is the process's zone, name or not. Unset, the system's is
// where /etc/localtime points; a system that keeps a copy there names the
// zone in /etc/timezone.
Term io_zone_run(Env e, Term* f, IoWork* w) {
  char buf[1024];
  const char* tz = getenv("TZ");
  const char* got = io_zone_name(tz);
  if (tz == NULL) {
    ssize_t n = readlink("/etc/localtime", buf, sizeof(buf) - 1);
    if (n > 0) {
      buf[n] = '\0';
      got = strstr(buf, "/zoneinfo") != NULL ? io_zone_name(buf) : NULL;
    }
    if (got == NULL) {
      FILE* file = fopen("/etc/timezone", "r");
      if (file != NULL) {
        if (fgets(buf, sizeof(buf), file) != NULL) {
          buf[strcspn(buf, "\r\n")] = '\0';
          got = io_zone_name(buf);
        }
        fclose(file);
      }
    }
  }
  return got == NULL ? io_fail(e, ENOENT, NULL)
    : io_done(e, io_str(e, got, strlen(got)));
}

static void __attribute__((constructor)) io_zone_use(void) {
  io_eff(CID(IO.zone), io_zone_run);
}
