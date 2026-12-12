# Resize the actual content area. Check the image and the reported size,
# then draw once more without resizing: a stale Resize must not repeat.
import Base

def resize(window: Window) -> IO(Window):
  import "./window_resize.c"
  import "./window_resize.js"

def sized(window: Window) -> IO(Window & Bool):
  import "./window_resize.c"
  import "./window_resize.js"

def sizes(events: List<Event>) -> String:
  match events:
    case Nil{}: ""
    case Resize{w, h} <> rest: U32.show(w) ++ "x" ++ U32.show(h) ++ sizes(rest)
    case _ <> rest: sizes(rest)

def last(frame: Window & Image & List<Event>, ok: Bool) -> IO(Unit):
  (window, image, events) = frame
  do IO<Unit>:
    Window.close(window)
    IO.print(Bool.show(ok && String.eq(sizes(events), "")))

def check(pair: Window & Bool, events: List<Event>) -> IO(Unit):
  (window, ok) = pair
  do IO<Unit>:
    frame : Window & Image & List<Event> <- Window.frame(window, Pix{0})
    last(frame, ok && String.eq(sizes(events), "321x189"))

def first(frame: Window & Image & List<Event>) -> IO(Unit):
  (window, image, events) = frame
  do IO<Unit>:
    pair : Window & Bool <- sized(window)
    check(pair, events)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        w : Window <- resize(window)
        frame : Window & Image & List<Event> <- Window.frame(w, Pix{0})
        first(frame)
    case Fail{(+code, message)}:
      IO.print(Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95)))

def main() -> IO(Unit):
  do IO<Unit>:
    r : Result<&1, &1, U32 & String, Window> <- Window.open_resizable("Resize", 256, 128)
    opened(r)

#|True
