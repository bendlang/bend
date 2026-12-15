# Window.paste reads the clipboard's text: the whole text when max holds it,
# its first max bytes less a split character otherwise, "" for max 0,
# ENOENT when the clipboard holds no text, and "" again when the empty text
# is what Window.copy put there. The test's own effects put a text
# there (or clear it), and keep what was there first (every item, in every
# type) to give it back at the end; a second run on the machine waits for
# the first, since the clipboard is one. X11 does not read the clipboard:
# ENOTSUP, and the lines still read True; so does a machine with no display,
# where Window.open fails.
import Base

def keep(window: Window) -> IO(Window):
  import "./window_paste.c"
  import "./window_paste.js"

def give(window: Window) -> IO(Window):
  import "./window_paste.c"
  import "./window_paste.js"

def put(window: Window, text: String) -> IO(Window):
  import "./window_paste.c"
  import "./window_paste.js"

def unsup(+code: U32) -> Bool:
  U32.is_eq(code, 45) || U32.is_eq(code, 95)

def reads(got: Window & Result<&1, &1, U32 & String, String>, want: String,
  next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, result) = got
  match result:
    case Done{text}:
      next(window, String.eq(text, want))
    case Fail{(+code, message)}:
      next(window, unsup(code))

def none(got: Window & Result<&1, &1, U32 & String, String>,
  next: Window -> Bool -> IO(Unit)) -> IO(Unit):
  (window, result) = got
  match result:
    case Done{text}:
      next(window, False{})
    case Fail{(+code, message)}:
      next(window, U32.is_eq(code, 2) || unsup(code))

def after(done: Window & Result<&1, &1, U32 & String, Unit>) -> Window:
  (window, result) = done
  window

def say(ok: Bool) -> IO(Unit):
  IO.print(Bool.show(ok))

def rest(w0: Window) -> IO(Unit):
  do IO<Unit>:
    whole : Window & Result<&1, &1, U32 & String, String> <- Window.paste(w0, 64)
    reads(whole, "olá, 👍 Bend", w1 => a => do IO<Unit>:
      u1 : Unit <- say(a)
      cut : Window & Result<&1, &1, U32 & String, String> <- Window.paste(w1, 3)
      reads(cut, "ol", w2 => b => do IO<Unit>:
        u2 : Unit <- say(b)
        zero : Window & Result<&1, &1, U32 & String, String> <- Window.paste(w2, 0)
        reads(zero, "", w3 => c => do IO<Unit>:
          u3 : Unit <- say(c)
          gone : Window <- put(w3, "")
          empty : Window & Result<&1, &1, U32 & String, String> <- Window.paste(gone, 64)
          none(empty, w4 => d => do IO<Unit>:
            u4 : Unit <- say(d)
            done : Window & Result<&1, &1, U32 & String, Unit> <- Window.copy(w4, "")
            blank : Window & Result<&1, &1, U32 & String, String> <- Window.paste(after(done), 64)
            reads(blank, "", w5 => f => do IO<Unit>:
              u5 : Unit <- say(f)
              back : Window <- give(w5)
              Window.close(back))))))

def run(window: Window) -> IO(Unit):
  do IO<Unit>:
    kept : Window <- keep(window)
    w0 : Window <- put(kept, "olá, 👍 Bend")
    rest(w0)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      run(window)
    case Fail{(+code, message)}:
      do IO<Unit>:
        u1 : Unit <- say(unsup(code))
        u2 : Unit <- say(unsup(code))
        u3 : Unit <- say(unsup(code))
        u4 : Unit <- say(unsup(code))
        say(unsup(code))

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
#|True
#|True
#|True
