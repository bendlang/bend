// IO
// ==

function io_get_env(name) {
  name = str_out(name);
  // Node cuts a name at a NUL; reject it like get_env.c (#1449).
  // Node's getenv may also read "A=B" as A's entry "A=B=C"; reject a "=" too.
  if (name.includes("\0") || name.includes("=")) return io_fail(2);
  if (!Object.hasOwn(process.env, name)) return io_fail(2);
  const value = process.env[name];
  // Bun owns a few names, such as TZ, even when unset, and reads them as
  // undefined when inherited empty too: then only its keys tell the two apart.
  return value === undefined && !Object.keys(process.env).includes(name)
    ? io_fail(2) : io_done(value ?? "");
}

io_eff(CID(IO.get_env), io_get_env);
