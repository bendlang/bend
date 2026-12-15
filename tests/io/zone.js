// Set or unset TZ, for zone to read: "-" unsets it.
function put_tz(value) {
  value = str_out(value);
  if (value === "-") delete process.env.TZ; else process.env.TZ = value;
  return { $: CID(Unit) };
}

io_eff(CID(put_tz), put_tz);
