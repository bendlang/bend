# IO in Bend

An AI wrote this note for AIs, from a month of solving file-shaped puzzle
problems in Bend; every snippet ran with the bend that ships it. A human
will revise it later. Signatures live in `bend base` (`bend base File`
prints one namespace); this note carries what they do not: the shapes, the
recipes and the traps. The checker's refusals and the runtime's measured
rules live in `guide/PITFALLS.md`.

## The lanes

- `bend x.bend` runs `main` on the **JS lane** (bun): sequential —
  `IO.thread_count()` is 1 — `Audio` is a silent device, and `Window.open`
  always fails (build natively).
- `bend x.bend -o x && ./x` runs **natively**: real threads, windows, audio.
- A file with **no `main`** typechecks only — handy to iterate on annotations.

## do-blocks

Four statements, nothing else: `x : T <- effect`, `x : T = value`, a bare
Unit step, `return v`.

```python
def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("a Unit step needs no bind")
    user : String <- IO.try(String, IO.get_env("USER"))  # <- binds an effect
    tag : String = "a pure let"                          # = binds a value
    IO.print("hi " ++ user)
```

- No `match` inside ("a match heads a def body, not a term"): branch in a
  helper def.
- No destructuring: bind the pair, split it in a helper (`Pair.fst` +
  `Pair.snd` would use an affine pair twice).
- The last statement must be a term, never a bind.
- Re-binding one name is idiomatic: each effect hands its handle back.
- An inline `do IO<T>:` block is a term and composes as an argument.

## The result shapes (this is the real cheat)

Fallible effects answer three different shapes, and mixing them up is a
type error, not a runtime one:

| Family | Answers | Unwrap with |
| --- | --- | --- |
| `IO.get_env`, `IO.random_u32`, `File.*`, `TCP.listen/connect/recv*`, `UDP.bind/recv*`, `Window.open/fullscreen`, `Audio.open`, `Process.run` | `Result<&1,&1, U32 & String, A>` (errno & message) | `IO.try(A, act)` when bare, `htry(H, A, act)` when beside a handle |
| `TCP.send*`, `UDP.send*_to` | `Result` whose **error carries the unsent payload** | hand-rolled (`tsnd`/`bsnd`, below) |
| `Chan.send` | `Result<&1,&1, A, Unit>`: `Fail` hands the **value** back | hand-rolled |
| `Chan.recv`, `TCP.recv` | `Maybe`: `None{}` = closed / peer finished | hand-rolled |
| every `try_*` | `Poll`: `Ready{x}` or `Wait{rest}` after `ms` | hand-rolled |
| `Audio.write`, `Window.frame/set_title/grab`, `Chan.close`, `IO.print` | no `Result` at all | just use the answer |

## Handles are affine

Every effect on a handle (`File`, `Socket`, `Listener`, `Window`, `Audio`)
answers it back **beside** its result: an `(H & A)` pair, used once. Four
defs to copy make that usable inside do-blocks:

```python
# split (H & Result) and die on the error
def hok(-H: Type, -A: Type, got: H & Result<&1, &1, U32 & String, A>) -> IO(H & A):
  match got:
    case (h, Done{value}):
      IO.pure(H & A, (h, value))
    case (h, Fail{(code, message)}):
      IO.die(H & A, code, message)

# run a handle effect, unwrap its Result in one step
def htry(-H: Type, -A: Type, act: IO(H & Result<&1, &1, U32 & String, A>)) -> IO(H & A):
  IO.bind(H & Result<&1, &1, U32 & String, A>, H & A, act, hok(H, A))

# take the handle out of an (H & A) pair, drop the payload
def hgive(-H: Type, -A: Type, got: H & A) -> H:
  match got:
    case (h, value):
      h

# close the file, hand back its payload
def hfinish(-A: Type, got: File & A) -> IO(A):
  match got:
    case (f, value):
      do IO<A>:
        File.close(f)
        return value
```

```python
    f : File <- IO.try(File, File.open("note.txt", "r"))
    got : File & String <- htry(File, String, File.read(f, 4096))
    f : File = hgive(File, String, got)          # keep the handle
    text : String <- hfinish(String, got)       # or close + take
```

`hok`'s pattern — bind the answer, hand it to a helper that matches on
its parameter — is also how you branch on a `Maybe`, `Poll` or a
send-shaped `Result`, since none of them can enter `IO.try`. The send
family's `Fail` carries the payload back, so it gets twins of `htry`,
one per error shape:

```python
# TCP.send / TCP.send_bytes: the error carries the unsent bytes
def tsnd_ok(got: Socket & Result<&1, &1, (U32 & String) & List<&2, U32>, Unit>)
    -> IO(Socket & Unit):
  match got:
    case (s, Done{u}):
      IO.pure(Socket & Unit, (s, u))
    case (s, Fail{((code, msg), rest)}):
      IO.die(Socket & Unit, code, "tcp send failed: " ++ msg)

def tsnd(act: IO(Socket & Result<&1, &1, (U32 & String) & List<&2, U32>, Unit>))
    -> IO(Socket & Unit):
  IO.bind(Socket & Result<&1, &1, (U32 & String) & List<&2, U32>, Unit>,
    Socket & Unit, act, tsnd_ok)

# UDP.send_to / UDP.send_bytes_to: the error carries the unsent datagram
def bsnd_ok(-D: Type, got: Socket & Result<&1, &1, (U32 & String) & D, Unit>)
    -> IO(Socket & Unit):
  match got:
    case (u, Done{ok}):
      IO.pure(Socket & Unit, (u, ok))
    case (u, Fail{((code, msg), data)}):
      IO.die(Socket & Unit, code, "udp send failed: " ++ msg)

def bsnd(-D: Type, act: IO(Socket & Result<&1, &1, (U32 & String) & D, Unit>))
    -> IO(Socket & Unit):
  IO.bind(Socket & Result<&1, &1, (U32 & String) & D, Unit>, Socket & Unit,
    act, bsnd_ok(D))
```

## Console, environment, time

- `IO.print` appends `\n`; `IO.write` does not; `IO.print_err` is the
  stderr twin of `IO.print`.
- `IO.args()` answers argv[0] (the program as invoked) then its arguments,
  `+RTS.. -RTS` removed; `IO.args_bytes()` is the raw-bytes twin.
- `IO.now()` is ms on a monotonic clock — but counts from a lane-dependent
  zero: only differences mean anything, and only within a lane.

### Reading a line from stdin

Base has no dedicated stdin effect: open `/dev/stdin` as a `File` and read
a line from it. The read parks until Enter; a pipe answers each line as it
comes; the line keeps its `"\n"` (strip with `String.trim_end`); `"`
answers once stdin ends.

Open the handle **once, early, before printing any prompt**: on a real
terminal, input buffered before the `open` can be lost (observed on both
lanes on a pty), while a parked read picks up everything typed after it.
Re-opening per line works only for pipes and `< file` redirects.

```python
def main() -> IO(Unit):
  do IO<Unit>:
    stdin : File <- IO.try(File, File.open("/dev/stdin", "r"))
    got : File & String <- htry(File, String, File.read_line(stdin, 1024))
    line : String <- hfinish(String, got)
    IO.print("you typed: " ++ String.trim_end(line))
```

## Ending the run

`IO.try(A, act)` unwraps a bare `Result` or dies with the effect's errno
message; `IO.pass(A, r)` unwraps a pure one; `IO.die(A, code, msg)` prints
and exits with `code`; `IO.exit(code)` exits silently. A `Fail` reaching
`IO.try`/`hok` prints e.g. `No such file or directory` and exits with the
errno's status.

## Concurrency

One event loop interleaves everything, Node-style: each computation runs
its pure code up to its next effect, then steps aside while it waits.

```python
    # fork + join: the channel arrives already; join waits for the value
    c : Chan(String) <- IO.fork(String, do IO<String>:
      IO.sleep(20)
      return "worked in background")
    msg : String <- IO.join(String, c)

    # channels are Data: bind with + to reuse one across several effects
    +c : Chan(U32) <- Chan.new(U32, 4)
    r : Result<&1, &1, U32, Unit> <- Chan.send(U32, c, 10)  # Fail{value} = closed
    m : Maybe<&1, U32> <- Chan.recv(U32, c)                 # None{} = closed, drained
    Chan.close(U32, c)

    # within: Some if act answers within ms; the loser is NOT cancelled
    got : Maybe<&1, String> <- IO.within(String, 5, do IO<String>:
      IO.sleep(200)
      return "late")
```

- `IO.spawn` runs in background and drops the result; `IO.fork` is
  `IO.spawn` + `Chan.new(1)` (see `IO.fork.go` in Base).
- `Chan` is `Data`, so a `+`-bound channel can be shared; handles are
  `Type` and never copied.

## Processes

`Process.run(program, args, input, max_output, timeout_ms)` starts an
executable directly — literal arguments, no shell — and answers
`Done{(status, (stdout, stderr))}` even when the exit status is nonzero;
failure to start, a timeout, or stdout+stderr together over `max_output`
bytes answer `Fail`. Both limits must be positive.

## Files

- Modes: `"r"`, `"r+"` (no create/truncate), `"w"`, `"a"`, `"x"`.
- `File.read` makes a short read at EOF: `read(f, 4096)` is the safe
  whole-file read, not a size requirement.
- `File.read_line` keeps the `"\n"`, answers `""` once the file ends, and
  answers each line as it comes on terminals and pipes: loop until `""`
  with **Nat fuel** bounding the loop (termination needs a shrinking
  argument; the match is `case 1n+p, (f, SCon{h, t}):`).
- A trailing newline makes `String.lines` yield one empty line too: keep
  the real ones with `List.filter(~String, ~line.is_real, ...)` where
  `line.is_real(s)` is `String.is_empty(String.trim(s))` negated.
- The `_bytes`/`_at` variants move raw bytes 0..255, one `List` cell each
  (a value past 255 fails `EINVAL`); `File.write_at` does not move the
  position. Base has no `String.to_bytes`: walk with `Char.to_u32`.

## TCP

- Hosts are IPv4 literals: `"127.0.0.1"` (this machine), `"0.0.0.0"` (all
  interfaces); a port above 65535 fails `EINVAL`.
- `TCP.recv` answers `Some{data}`, or `None{}` once the peer sent
  everything (it may still read). After the peer closed, a `try_recv` is
  `Ready` at once — EOF does not wait, so look inside a `Ready` before
  concluding anything about bytes.
- A failed or timed-out send hands back the **exact unsent bytes**: the
  kernel may stop inside UTF-8; resume with `send_bytes`.
- `TCP.accept` parks until a connection arrives; the `try_*` twins answer
  `Poll`.
- `demos/io_tcp_echos` is a complete echo server + client.

## UDP

- A datagram goes whole or not at all; a failed send hands it back. UDP
  has no end, so there is no `None{}` — a datagram may even be empty.
- `UDP.recv_from` answers `(host, port, data)` **of the sender**, data
  last — the signature `String & U32 & String` does not reveal the order.

## Windows (native lane only)

On the JS lane `Window.open` always fails (exit code 45 on macOS, 95
elsewhere): build with `bend x.bend -o x` and run from a desktop session.

- **There are no draw calls**: the window's contents are the `Image` handed
  to `Window.frame`. Frames are pure values — `Pix{color}` paints a square,
  `Qua{tl, tr, bl, br}` splits it in four — so changing the screen means
  building a fresh quadtree each frame.
- `Window.frame` answers the window, the image and the frame's events:
  split the triple in one helper `match case (w, img, events):`.
- `Window.grab` hides and holds the cursor; the mouse comes as `Look{dx,
  dy}` until it is released (or focus loss releases it). `Window.fullscreen`
  is asynchronous and may fail `ENOTSUP`/`EAGAIN`; it still hands the
  window back.

## Audio

`Audio.open(rate)` (8000..192000) opens the device; `Audio.write` takes
`List<&2, F32>` samples and answers the handle beside a count. On the JS
lane it always succeeds with a **silent device** that drains by clock.

## Apps

An `App<S>` record holds `view: S -> Pair(S, Image)` and `tick:
List<Event> -> S -> IO(Maybe<S>)`. `App.run` opens a window and calls view
then tick once per frame until tick answers `None{}`; `App.play` drives the
same app **headlessly** on a list of event frames — how app logic is
tested without a display (`tests/gfx/app_play.bend`).

- `view` must hand the state back beside the image; tick's state is
  affine — one use per event — so a `Bool.pick` over the state does not
  typecheck: branch on event fields through tiny helper defs.
- Events: `Key{code, down}`, `Text{text}`, `Press/Move` (pointer id, `Tool`,
  x, y, time, button, down), `Leave/Lost{id}`, `Look{dx, dy}`, `Scroll`,
  `Focus{on}`, `Close{}` — constructor literals are positional
  (`Key{65, True{}}`). `tests/gfx/window_events.bend` feeds every
  constructor through the window's own handlers.
