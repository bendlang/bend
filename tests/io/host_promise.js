io_eff(CID(Host.microtask), k => {
  let seen = 0;
  Promise.resolve().then(() => { seen = 1; });
  let polls = 0;
  function poll() {
    if (seen || polls++ === 5) return seen;
    io_park_on(undefined, false, k, poll, io_until(2));
  }
  return poll();
});

let send;
io_eff(CID(Host.event), k => {
  const event = new Promise(resolve => { send = resolve; });
  io_park_promise(event, k, value => value + 1);
});

io_eff(CID(Host.send), () => {
  setTimeout(() => send(39), 0);
  return { $: CID(Unit) };
});

io_eff(CID(Host.recover), k => {
  io_park_promise(Promise.reject(2), k, () => 0, code => code);
});
