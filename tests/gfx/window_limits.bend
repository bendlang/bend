# Window.limits lets the window's size change between two sizes, and
# Window.size follows it: a window the user makes 120 x 90 gives a 120 x 90
# image, narrower limits bring it inside them from its top left corner, and
# equal ones fix it again. X11 keeps the window as it opened, and the probes
# answer that. With no display, Window.open fails with ENOTSUP and the
# lines still read True.
import Base

# Gives the window's content w x h points, as the user's drag would, and
# answers the size its image should then have.
def drag(window: Window, w: U32, h: U32) -> IO(Window & U32 & U32):
  import "./window_limits.c"
  import "./window_limits.js"

# The size the image should have once limits bring the window inside w x h.
def fit(window: Window, w: U32, h: U32) -> IO(Window & U32 & U32):
  import "./window_limits.c"
  import "./window_limits.js"

# 1 if the user can resize the window.
def loose(window: Window) -> IO(Window & U32):
  import "./window_limits.c"
  import "./window_limits.js"

def check(got: Window & U32 & U32, w: U32, h: U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (v, gw, gh) = got
  next(v, U32.is_eq(gw, w) && U32.is_eq(gh, h))

# Window.size against the size wanted.
def same(want: Window & U32 & U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, w, h) = want
  do IO<Unit>:
    got : Window & U32 & U32 <- Window.size(window)
    check(got, w, h, next)

def last(bit: Window & U32, ok: Bool) -> IO(Unit):
  (v, b) = bit
  do IO<Unit>:
    u : Unit <- IO.print(Bool.show(ok))
    Window.close(v)
    IO.print(Bool.show(U32.is_zero(b)))

def fixed(window: Window, ok: Bool) -> IO(Unit):
  do IO<Unit>:
    w : Window <- Window.limits(window, 100, 80, 100, 80)
    bit : Window & U32 <- loose(w)
    last(bit, ok)

def narrow(window: Window, ok: Bool) -> IO(Unit):
  do IO<Unit>:
    w : Window <- Window.limits(window, 64, 48, 100, 80)
    want : Window & U32 & U32 <- fit(w, 100, 80)
    same(want, v => eq => fixed(v, ok && eq))

def first(window: Window, was: Bool) -> IO(Unit):
  do IO<Unit>:
    w : Window <- Window.limits(window, 64, 48, 200, 160)
    want : Window & U32 & U32 <- drag(w, 120, 90)
    same(want, v => ok => narrow(v, was && ok))

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      same((window, 64, 48), v => ok => do IO<Unit>:
        frame : Window & Image & List<Event> <- Window.frame(v, Pix{0})
        first(Pair.fst(Window, Image & List<Event>, frame), ok))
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
