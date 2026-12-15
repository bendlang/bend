# A program that leaves fullscreen and closes its window without ever
# asking for a frame: each window effect builds without the others'
# helpers. A machine with no display opens no window, and prints the same.
import Base

def first(done: Window & Result<&1, &1, U32 & String, Unit>) -> Window:
  (window, result) = done
  window

def closed(window: Window) -> IO(Unit):
  do IO<Unit>:
    done : Window & Result<&1, &1, U32 & String, Unit> <- Window.fullscreen(window, False{})
    Window.close(first(done))

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      closed(window)
    case Fail{(+code, message)}:
      IO.pure(Unit, Unit{})

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    Unit <- opened(result)
    IO.print("closed")

#|closed
