# gfx (gfx_window_command_keys): keys with Command on the Mac. Each step
# feeds the window's own handlers (window_command_keys.c) and compares the
# Key events of the next 8 frames:
# - a d let go while Command is held comes up;
# - Command, held as another window took the keys and let go there, goes
#   down again when pressed after;
# - a v sent by another program, with Command only in its flags, comes
#   between Command's down and up;
# - Command held as the window takes the keys: a v comes the same way, its
#   repeat alone, and Command let go after is no key going down;
# - a keyboard's left Shift, Command and right Shift, down and up in turn,
#   each by its own key;
# - both Shifts from another program, with no bit to tell them apart: the
#   one let go first comes up;
# - a w with Command whose first event here is a repeat still comes between
#   Command's down and up;
# - a z with Command and Shift only in its flags comes between both;
# - a v with the right Command's bit in its flags comes between that key's
#   down and up;
# - a 1 pressed with Command and Shift repeats and comes up as ! even
#   after Shift is let go. Its next press is a 1.
# X11 and a machine with no display print True for each.
import Base

def feed(window: Window, step: U32) -> IO(Window & U32):
  import "./window_command_keys.c"
  import "./window_command_keys.js"

def line(e: Event) -> String:
  match e:
    case Key{code, down}:
      U32.show(code) ++ Bool.pick(String, down, "+ ", "- ")
    case _:
      ""

def lines(events: List<Event>, got: String) -> String:
  match events:
    case Nil{}:
      got
    case e <> rest:
      lines(rest, got ++ line(e))

# The lines step gives; none where feed does nothing (X11 answers 0).
def want(mac: U32, step: U32) -> String:
  match mac step:
    case 0 _:
      ""
    case _ 0:
      "65591+ 100+ 100- 65591- "
    case _ 1:
      "65591+ 65591- 65591+ 97+ 97- 65591- "
    case _ 2:
      "65591+ 118+ 65591- 118- "
    case _ 3:
      "65591+ 118+ 65591- 118+ 118- "
    case _ 4:
      "65592+ 65591+ 65596+ 65596- 65591- 65592- "
    case _ 5:
      "65592+ 65596+ 65596- 65592- "
    case _ 6:
      "65591+ 119+ 65591- 119- "
    case _ 7:
      "65591+ 65592+ 122+ 65592- 65591- 122- "
    case _ 8:
      "65590+ 118+ 65590- 118- "
    case _ _:
      "65591+ 65592+ 33+ 65592- 65591- 33+ 33- 65591+ 49+ 65591- 49- "

def seen(
  f: Window & Image & List<Event>, got: String,
  rest: Window -> String -> IO(Unit)
) -> IO(Unit):
  (window, image, events) = f
  rest(window, lines(events, got))

def watch(
  fuel: Nat, window: Window, got: String, rest: Window -> String -> IO(Unit)
) -> IO(Unit):
  match fuel:
    case 0n:
      rest(window, got)
    case 1n+m:
      do IO<Unit>:
        f : Window & Image & List<Event> <- Window.frame(window, Pix{0})
        seen(f, got, w => g => watch(m, w, g, rest))

def check(
  fed: Window & U32, +step: U32, rest: Window -> IO(Unit)
) -> IO(Unit):
  (window, mac) = fed
  watch(8n, window, "", w => got => do IO<Unit>:
    IO.print(Bool.show(String.eq(got, want(mac, step))))
    rest(w))

def try(window: Window, +step: U32, rest: Window -> IO(Unit)) -> IO(Unit):
  do IO<Unit>:
    fed : Window & U32 <- feed(window, step)
    check(fed, step, rest)

def opened(result: Result<&1, &1, U32 & String, Window>) -> IO(Unit):
  match result:
    case Done{window}:
      watch(8n, window, "", w => got => try(w, 0, w0 => try(w0, 1, w1 =>
        try(w1, 2, w2 => try(w2, 3, w3 => try(w3, 4, w4 => try(w4, 5, w5 =>
          try(w5, 6, w6 => try(w6, 7, w7 => try(w7, 8, w8 =>
            try(w8, 9, w9 => Window.close(w9))))))))))))
    case Fail{(+code, message)}:
      +none = Bool.show(U32.is_eq(code, 45) || U32.is_eq(code, 95))
      do IO<Unit>:
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)
        IO.print(none)

def main() -> IO(Unit):
  do IO<Unit>:
    result : Result<&1, &1, U32 & String, Window> <- Window.open("Bend", 64, 48)
    opened(result)

#|True
#|True
#|True
#|True
#|True
#|True
#|True
#|True
#|True
#|True
