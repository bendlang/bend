# Window.zoom does what a double click on the title bar does, as the
# system's settings say. When they say zoom, the window grows to the screen
# and the next zoom brings back its size; when they say minimize or nothing,
# and on X11, it keeps its size. Window.click_time is the system's double
# click, in ms. With no display, Window.open fails with ENOTSUP and the
# lines still read True.
import Base

# 1 if the system's settings say a double click on the title bar zooms.
def zooms(window: Window) -> IO(Window & U32):
  import "./window_zoom.c"
  import "./window_zoom.js"

def spread(got: Window & U32 & U32, next: Window -> U32 -> U32 -> IO(Unit)) -> IO(Unit):
  (v, w, h) = got
  next(v, w, h)

def size(window: Window, next: Window -> U32 -> U32 -> IO(Unit)) -> IO(Unit):
  do IO<Unit>:
    got : Window & U32 & U32 <- Window.size(window)
    spread(got, next)

def time(pair: Window & U32) -> IO(Unit):
  (window, +ms) = pair
  do IO<Unit>:
    Window.close(window)
    IO.print(Bool.show(U32.is_ge(ms, 100) && U32.is_le(ms, 5000)))

def back(window: Window) -> IO(Unit):
  do IO<Unit>:
    w : Window <- Window.zoom(window)
    size(w, v => gw => gh => do IO<Unit>:
      u : Unit <- IO.print(Bool.show(U32.is_eq(gw, 64) && U32.is_eq(gh, 48)))
      pair : Window & U32 <- Window.click_time(v)
      time(pair))

def zoomed(pair: Window & U32) -> IO(Unit):
  (window, +z) = pair
  do IO<Unit>:
    w : Window <- Window.zoom(window)
    size(w, v => gw => gh => do IO<Unit>:
      u : Unit <- IO.print(Bool.show(Bool.not(Bool.xor(U32.is_gt(gw, 64) && U32.is_gt(gh, 48),
        U32.is_eq(z, 1)))))
      back(v))

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        w : Window <- Window.limits(window, 64, 48, 16384, 16384)
        frame : Window & Image & List<Event> <- Window.frame(w, Pix{0})
        pair : Window & U32 <- zooms(Pair.fst(Window, Image & List<Event>, frame))
        zoomed(pair)
    case Fail{(+code, message)}:
      do IO<Unit>:
        u : Unit <- IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))
        v : Unit <- IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))
        IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
#|True
