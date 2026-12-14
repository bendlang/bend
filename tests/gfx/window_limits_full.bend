# Window.limits beside Window.fullscreen: fullscreen takes the screen
# whatever the limits say and keeps the image's size, and the window takes
# the limits set meanwhile as it leaves. Window.zoom on the way out does
# nothing. X11 keeps the window as it opened, and the probes answer that.
# With no display, Window.open fails with ENOTSUP and the lines still read
# True.
import Base

# Waits out the window's way into or out of fullscreen. 1 unless it is in
# fullscreen with a content no wider than w points.
def filled(window: Window, w: U32) -> IO(Window & U32):
  import "./window_limits_full.c"
  import "./window_limits_full.js"

# Waits likewise, and answers the size the image should have once the
# window is out of fullscreen and inside w x h.
def left(window: Window, w: U32, h: U32) -> IO(Window & U32 & U32):
  import "./window_limits_full.c"
  import "./window_limits_full.js"

def check(got: Window & U32 & U32, w: U32, h: U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (v, gw, gh) = got
  next(v, U32.is_eq(gw, w) && U32.is_eq(gh, h))

# Window.size against the size wanted.
def same(want: Window & U32 & U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, w, h) = want
  do IO<Unit>:
    got : Window & U32 & U32 <- Window.size(window)
    check(got, w, h, next)

# A desktop without fullscreen refuses it, keeping the window.
def go(p: Window & Result<&1, &1, U32 & String, Unit>, next: Window -> IO(Unit)) -> IO(Unit):
  (window, r) = p
  match r:
    case Done{u}:
      next(window)
    case Fail{e}:
      next(window)

def last(window: Window, ok: Bool, eq: Bool) -> IO(Unit):
  do IO<Unit>:
    u : Unit <- IO.print(Bool.show(ok))
    Window.close(window)
    IO.print(Bool.show(eq))

def leave(window: Window, ok: Bool) -> IO(Unit):
  do IO<Unit>:
    z : Window <- Window.zoom(window)
    want : Window & U32 & U32 <- left(z, 40, 30)
    same(want, v => eq => last(v, ok, eq))

def out(window: Window, ok: Bool) -> IO(Unit):
  do IO<Unit>:
    w : Window <- Window.limits(window, 32, 24, 40, 30)
    p : Window & Result<&1, &1, U32 & String, Unit> <- Window.fullscreen(w, False{})
    go(p, v => leave(v, ok))

def inside(bit: Window & U32) -> IO(Unit):
  (window, +b) = bit
  same((window, 64, 48), v => ok => out(v, ok && U32.is_eq(b, 1)))

def enter(window: Window) -> IO(Unit):
  do IO<Unit>:
    bit : Window & U32 <- filled(window, 200)
    inside(bit)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        w : Window <- Window.limits(window, 64, 48, 200, 160)
        frame : Window & Image & List<Event> <- Window.frame(w, Pix{0})
        p : Window & Result<&1, &1, U32 & String, Unit> <-
          Window.fullscreen(Pair.fst(Window, Image & List<Event>, frame), True{})
        go(p, enter)
    case Fail{(+code, message)}:
      do IO<Unit>:
        u : Unit <- IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))
        IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
