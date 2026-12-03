# Window.paste reads the clipboard's text: the whole text when max holds it,
# its first max bytes less a split character otherwise, "" for max 0, and
# ENOENT when the clipboard holds no text. The test's own effect puts a text
# there (or clears it) and hands back what was there, which is put back at
# the end. X11 does not read the clipboard: ENOTSUP, and the lines still
# read True; so does a machine with no display, where Window.open fails.
import Base

def put(window: Window, text: String) -> IO(Window & String):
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

def say(ok: Bool) -> IO(Unit):
  IO.print(Bool.show(ok))

def rest(kept: Window & String) -> IO(Unit):
  (w0, before) = kept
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
          gone : Window & String <- put(w3, "")
          empty : Window & Result<&1, &1, U32 & String, String> <- Window.paste(Pair.fst(Window, String, gone), 64)
          none(empty, w4 => d => do IO<Unit>:
            u4 : Unit <- say(d)
            back : Window & String <- put(w4, before)
            Window.close(Pair.fst(Window, String, back))))))

def run(window: Window) -> IO(Unit):
  do IO<Unit>:
    kept : Window & String <- put(window, "olá, 👍 Bend")
    rest(kept)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      run(window)
    case Fail{(+code, message)}:
      do IO<Unit>:
        u1 : Unit <- say(unsup(code))
        u2 : Unit <- say(unsup(code))
        u3 : Unit <- say(unsup(code))
        say(unsup(code))

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
#|True
#|True
