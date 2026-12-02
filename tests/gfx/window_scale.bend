# Window.scale(window, True) gives the image the display's pixels: the
# drawable becomes the window's points times the answer, and False brings
# it back to 1. The answer is the window's own backing scale, 1 on X11.
# With no display, Window.open fails with ENOTSUP and the lines still read
# True.
import Base

def drawn(window: Window) -> IO(Window & U32):
  import "./window_scale.c"
  import "./window_scale.js"

def backing(window: Window) -> IO(Window & U32):
  import "./window_scale.c"
  import "./window_scale.js"

def same(pair: Window & U32, +want: U32, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, +got) = pair
  next(window, U32.is_eq(got, want))

def off(sized: Window & U32) -> IO(Unit):
  (window, +s) = sized
  do IO<Unit>:
    pair : Window & U32 <- drawn(window)
    same(pair, 64, w => ok => do IO<Unit>:
      Window.close(w)
      IO.print(Bool.show(U32.is_eq(s, 1) && ok)))

def on(sized: Window & U32) -> IO(Unit):
  (window, +s) = sized
  do IO<Unit>:
    frame : Window & Image & List<Event> <- Window.frame(window, Pix{0})
    pair : Window & U32 <- drawn(Pair.fst(Window, Image & List<Event>, frame))
    same(pair, (64 * s : U32), w => ok => do IO<Unit>:
      real : Window & U32 <- backing(w)
      same(real, s, v => eq => do IO<Unit>:
        u : Unit <- IO.print(Bool.show(ok && eq))
        back : Window & U32 <- Window.scale(v, False{})
        off(back)))

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        sized : Window & U32 <- Window.scale(window, True{})
        on(sized)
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
