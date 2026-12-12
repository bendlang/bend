# Pitfalls in Bend

An AI wrote this note for AIs, from a month of writing real programs in
Bend. Every quoted message was re-triggered on bend 2.0.41 (each also
prints a source excerpt with its file:line:column, omitted here); every
runtime rule was found by a program or a measurement. The IO surface is
`guide/IO.md`. A human will revise it later.

## What works

- **Branch in small helper defs** that take the value as a parameter —
  Base's own house style (`IO.pass`, `IO.join.go`, `U32.read.if`). Matches
  head defs, never do-blocks or lambdas.
- **Thread affine handles by re-binding the same name**: each effect
  hands its handle back, so `f`, `got`, `f`, `got`… beats `f2`, `f3`….
- **Nest patterns as deep as you like** in one match — Char literals
  included (`case SCon{'o', SCon{'c', SCon{'t', t}}}:`).
- **Bound world-driven loops with Nat fuel** (read until EOF, serve
  forever): match `0n` / `1n+p` and consume one `p` per waiting effect.
- **`+` binds Data values you read twice**: channels are Data, handles
  are Type.
- **A file with no `main` only typechecks** — iterate on annotations
  without running anything.

## What the checker refuses

1. **A match heads its own def, on a scrutinee it may inspect.** Not
   inside a do-block, and not heading a lambda:

   > a term (a match heads a def body, not a term)
   > 'x' can't be matched in this position (it is matched after a local
   > statement or after a match on a later binder, it was already matched, or
   > it is a def)

   A computed value is never a scrutinee:

   > a parameter or field scrutinee (a match cannot scrutinize a computed
   > value: give it its own def)

   And scrutinees follow binder order: a let may not precede a match on a
   parameter (matching a let-bound local is fine) — pass the value to a
   helper def whose parameter it becomes.

2. **Destructuring lets want a parameter on the right, and no do-block
   at all.** `(a, b) = got` works when `got` is a parameter; a let-bound
   local is refused, and so is a call:

   > a parameter or field scrutinee (a match cannot scrutinize a local
   > binder: give it its own def)
   > a parameter or field scrutinee (a match cannot scrutinize a computed
   > value: give it its own def)

   In a do-block both let forms are refused:

   > a do-block let with its type (write "x : T = ...")
   > a name (a parallel or typed let binds names; destructure in its body)

   And `Pair.fst` + `Pair.snd` on one pair consumes it twice:

   > expected : p / observed : p (consumed more than once)

3. **A do-block ends with a term.** A trailing `x : T <- m` leaves the
   desugared continuation empty:

   > expected : a term (the keyword 'def' cannot head one)
   > observed : 'def'

   Close with the action itself or `return v`.
4. **Defs are checked in file order, and nothing is mutual.**

   > a def whose body is implemented before the def is used (defs are checked
   > in file order, and an unfilled law has none)

   Order the calls upward, fuse the cycle into one def with a mode
   argument, or pass the value into the next call as an argument. (Base
   itself escapes by declaring `law` headers up front.)

5. **Termination reads recursive arguments left to right**, so put the
   shrinking argument first — everything after it is free:

   > expected : a call smaller than write_all(h <> t, f) (arguments are read
   > left to right: each passed unchanged until one shrinks)
   > observed : write_all(f, h <> t)

   Wrapping the shrinking argument hides it — `write_all(some_call(got),
   t)` is rejected for the same reason; rebind in two statements first.
6. **Operators need their `(: T)`**, and its own parentheses inside call
   arguments: `Nat.show(t1 - t0 : Nat)` is a parse error;
   `Nat.show((t1 - t0 : Nat))`.

   > a type for this operator (write (a - b : Nat))

7. **`1` is U32, `1n` is Nat; there are no hex literals**: `acc + 1n`,
   and `3368703`, never `0x3366FF`. Mixing them is a plain type mismatch
   (`expected : Nat / observed : U32`); hex is refused outright:

   > a numeric literal (NUMBER is U32, NUMBER n is Nat)

8. **Constructor literals and patterns are positional and always
   braced**: `Key{65, True{}}`, `Fail{err}` — never `Fail`.

   > a braced constructor pattern (Fail is a constructor: write Fail{}, or
   > rename the binder)

9. **Multi-scrutinee patterns are comma-separated, one per scrutinee, in
   parameter order**: `case 0n, (f, line):`.

   > expected : 2 patterns (one per scrutinee)

10. **Quantities are not inferred at call sites**:
    `List.length(&1, String, xs)`. `IO.args()` answers an affine list;
    `String.split` and `String.lines` reusable ones.

    > expected : Quant — observed : Data

11. **`IO.try` is for errno-shaped errors only** (`Result<&1,&1, U32 &
    String, A>`). The send family's `Fail` carries the payload — the
    unsent bytes (`TCP.send*`), the datagram (`UDP.send*_to`), the value
    (`Chan.send`) — so `IO.try` is a type error there. Use the
    `tsnd`/`bsnd` twins (`guide/IO.md`).
12. **An action is not its result.** Passing `send_ok(Chan.send(U32, c,
    10))` where the `Result` belongs answers:

    > expected : Result<&1, &1, U32, Unit>
    > observed : @-R:Type -> @k:(@_:Result<…> -> IO.OP<R>) -> IO.OP<R>

    That `@-R:Type -> @k:…` shape **is** an `IO(A)` printed raw. Bind
    first, then unwrap; or take the action and `IO.bind` inside the helper.

13. **`+` works in pair patterns, not through nested tuples.**
    `case (w, +on):` passes; `case (a, (b, +c)):` fails with an error that
    points, misleadingly, into Base's own `Pair`:

    > expected : an annotated term (cannot infer)
    > observed : \_ => U32
    > Location: … `def Pair(-A: Type, -B: Type) -> Type: Sigma<&1, &1, A, _ => B>`

    Destructure in stages, so every match sees a plain pair.

14. **`List.map` wants affine lists** (`List<A>` is `List<&1, A>`), and the
    checker does not weaken a reusable bag to an affine one:

    > expected : List<&1, Fruit>
    > observed : List<&2, Fruit>

    Roll a monomorphic map, or use the quant-parametric family
    (`List.show(~&2, ~Fruit, ~f, xs)`).

15. **A `~f` annotation cannot spell `+` parameters.** Passing such a def
    is a plain mismatch:

    > expected : @_:U32 -> U32
    > observed : @+a:U32 -> @b:U32 -> U32

    and writing the `+` into the annotation is refused — `U32 -> +U32 ->
    U32` reads it as the datatype-quantity marker, `(+x: U32)` reaches for
    dependent types:

    > expected : a quantified datatype after + (+D<..> sets D's leading
    > quantities to &2)
    > expected : a bound variable

    Two small twin defs beat a type the checker cannot spell.

16. **`+` requires Data.** Arrays, handles and affine lists are `Type`:

    > expected : Data
    > observed : Type
    > Note: +kept can be used many times, so its type must be Data.

    An array each scope reads once wants a plain let; a `+` bag must be
    `List<&2, _>`.

## The runtime, measured

1. **`Bool.pick` is lazy in its unchosen branch on the JS lane, and eager
   in both branches on the native runtime** (found as a 172x slowdown).
   Never put a recursive call or a division inside a pick branch — branch
   with a match instead. Picks are fine for arithmetic and tiny
   constructors. And `pick(A, c, a, b)` answers `a` when `c` is
   `True{}`: write the true branch first.
2. **Reuse comes from `+` on parameters**: matching a `+` parameter makes
   its pattern binders reusable (`def f(+depth: Nat, ...)` may use `p` in
   several recursive calls), and it survives being the scrutinee itself.
   `+` also works in constructor patterns (`case Con{+c, t}:`), never
   through nested tuples (refusal 13).
3. **A function called per element must be a `~` template argument.** A
   closure is callable at most once, so no runtime function value survives
   a loop; a `~` argument is syntax, inlined, callable freely. Base's
   `List.find` holds both: `~f` per element, an at-most-once closure for
   the rest.
4. **Every `Array.get`/`Array.set` re-walks the whole tree** — O(2^d) per
   call — and an out-of-range index wraps silently (`i mod 2^d`, no error
   on either lane). A keyed set over Data wants Base's `Set()` — a
   crit-bit tree, one path per look.
5. **A fork is only the parallel call notation** (`a b = f(x) g(y)`).
   Measured (compiled, four equal ~3.5 s spins): the notation runs ~4x
   wide; a tuple of the same calls, and sibling calls as joiner
   arguments, both stay on one core. And the shared value must be Data:
   arrays and affine lists cannot fan out; thread the input as `+` and
   let every branch rebuild its own.
6. **`String.split` and `String.lines` recurse once per character** — the
   machine stack holds a frame per char, so a text past ~20 KB died with
   `memory fault (machine stack overflow?)`. The fix is a tail-recursive
   char walk: cons chars into a `List`, and at the separator turn it
   around with `String.from_list` (its own depth is one line's length).
   `String.trim`/`trim_start`/`reverse` are tail-recursive and safe.
7. **The checker reduces no `F32` operation**: a `{==}` law whose sides
   run through floats cannot reduce to its literal, and fails no matter
   how true it is at runtime:

   > expected : F32.add(1.0, 1.0)
   > observed : 2.0

   Exact integer arithmetic is the only lane that gates: fixed point
   over `U32`, law-pinnable end to end.
8. **The `U32` wrap is the sign — but a right shift must restore the
   wrap's weight by hand.** Mod 2^32 a high-bit value is its negative for
   `+`, `-` and `*`, yet `U32.div` floors unsigned: halving a high-bit
   value silently drops 2^31. The arithmetic shift restores it
   (`(x div 2) + 2^31`); pin both directions as laws.
9. **A pattern binding that is never read is not an error** — and that is
   where a sign can hide: negation flags bound and dropped answer wrong
   only on the real input. Prefer a law that exercises the sign over a
   comment that promises it.
10. **The checker fully evaluates `~`/erased arguments**: passing a big
    scene as a template lambda makes checking crawl — typecheck it as a
    plain def call instead.
