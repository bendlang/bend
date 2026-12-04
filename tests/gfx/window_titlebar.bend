# Window.titlebar(window, False) gives the bar's strip to the image: the
# window's frame becomes the image's points, hung from the same top edge,
# and True brings the bar back. X11 leaves the frame alone, so its numbers
# stay as they were. With no display, Window.open fails with ENOTSUP and
# the lines still read True.
import Base

# The window's height over its image's, in points.
def bar(window: Window) -> IO(Window & U32):
  import "./window_titlebar.c"
  import "./window_titlebar.js"

# The window's top edge, in points.
def top(window: Window) -> IO(Window & U32):
  import "./window_titlebar.c"
  import "./window_titlebar.js"

def same(pair: Window & U32, +want: U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, +got) = pair
  next(window, U32.is_eq(got, want))

# Both numbers against the wanted ones.
def both(window: Window, +b: U32, +t: U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  do IO<Unit>:
    high : Window & U32 <- bar(window)
    same(high, b, w => ok => do IO<Unit>:
      edge : Window & U32 <- top(w)
      same(edge, t, v => eq => next(v, ok && eq)))

def on(window: Window, +b: U32, +t: U32) -> IO(Unit):
  do IO<Unit>:
    back : Window <- Window.titlebar(window, True{})
    both(back, b, t, w => ok => do IO<Unit>:
      Window.close(w)
      IO.print(Bool.show(ok)))

def off(edge: Window & U32, +b: U32) -> IO(Unit):
  (window, +t) = edge
  do IO<Unit>:
    bare : Window <- Window.titlebar(window, False{})
    shown : Window & Image & List<Event> <- Window.frame(bare, Pix{0})
    both(Pair.fst(Window, Image & List<Event>, shown), 0, t, w => ok => do IO<Unit>:
      u : Unit <- IO.print(Bool.show(ok))
      on(w, b, t))

def made(high: Window & U32) -> IO(Unit):
  (window, +b) = high
  do IO<Unit>:
    edge : Window & U32 <- top(window)
    off(edge, b)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        high : Window & U32 <- bar(window)
        made(high)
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
