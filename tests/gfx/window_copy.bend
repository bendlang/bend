# Window.copy makes its text the clipboard's content: a text with accents
# and an emoji, then another over it, then the empty text. The test's own
# effects read the clipboard, and keep what was there first (every item, in
# every type) to give it back at the end; a second run on the machine waits
# for the first, since the clipboard is one. X11 does not write the
# clipboard: ENOTSUP, and the lines still read True; so does a machine with
# no display, where Window.open fails.
import Base

def keep(window: Window) -> IO(Window):
  import "./window_copy.c"
  import "./window_copy.js"

def give(window: Window) -> IO(Window):
  import "./window_copy.c"
  import "./window_copy.js"

def held(window: Window) -> IO(Window & String):
  import "./window_copy.c"
  import "./window_copy.js"

def unsup(+code: U32) -> Bool:
  U32.is_eq(code, 45) || U32.is_eq(code, 95)

def say(ok: Bool) -> IO(Unit):
  IO.print(Bool.show(ok))

def same(pair: Window & String, want: String, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, got) = pair
  next(window, String.eq(got, want))

# The text copied and read back: whether the clipboard holds it (or the
# window does not write the clipboard at all).
def copied(done: Window & Result<&1, &1, U32 & String, Unit>, want: String, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, result) = done
  match result:
    case Done{unit}:
      do IO<Unit>:
        pair : Window & String <- held(window)
        same(pair, want, next)
    case Fail{(+code, message)}:
      next(window, unsup(code))

def put(window: Window, +text: String, next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  do IO<Unit>:
    done : Window & Result<&1, &1, U32 & String, Unit> <- Window.copy(window, text)
    copied(done, text, next)

def rest(w0: Window) -> IO(Unit):
  put(w0, "olá, 👍 Bend", w1 => a => do IO<Unit>:
    u1 : Unit <- say(a)
    put(w1, "second", w2 => b => do IO<Unit>:
      u2 : Unit <- say(b)
      put(w2, "", w3 => c => do IO<Unit>:
        u3 : Unit <- say(c)
        w4 : Window <- give(w3)
        Window.close(w4))))

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      do IO<Unit>:
        w0 : Window <- keep(window)
        rest(w0)
    case Fail{(+code, message)}:
      do IO<Unit>:
        u1 : Unit <- say(unsup(code))
        u2 : Unit <- say(unsup(code))
        say(unsup(code))

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
#|True
