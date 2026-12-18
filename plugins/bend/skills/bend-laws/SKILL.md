---
name: bend-laws
description: >-
  Author LAWS.bend claims and PROOF.bend proofs so Bend blocks incorrect AI
  edits. Use when adding or checking laws, proving equalities, running
  bend PROOF.bend or --verdict, or formalizing app invariants.
---

# Laws and proofs

A **law** is a claim; a **def of the same name** is its proof. Bend rejects
broken laws at check time — that is how Bend blocks AI mistakes.

## Project convention

Keep two root files:

1. `LAWS.bend` — human-owned claims; import the code; the AI must not weaken them.
2. `PROOF.bend` — imports `LAWS.bend` and proves each law. Bend refuses a
   `PROOF.bend` beside `LAWS.bend` that does not import it.

```bash
bend PROOF.bend            # SOME PROOFS FAIL until every law holds; then ALL PROOFS CHECK
bend PROOF.bend --verdict  # second check with the proven BendTT kernel
bend PROOF.bend -o PROOF.bendtt   # write the kernel translation (read to confirm)
```

`--verdict` prints `ALL PROOFS CHECK` only when every def outside Base is a
valid proof both bend2 and the kernel accept, with no `@unsafe` or foreign
code. The TypeScript checker itself is not proven; the kernel is
(`bend2/bendtt.lean`).

## Shape of a law

From `guide/GUIDE.md` / README:

```python
import Base

# LAW: for every nat x, x + 0 equals x.
law add_zero:
  for x: Nat
  {Nat.add(x, 0n) == x : Nat}

# PROOF: induction on x
def add_zero(x):
  match x:
    case 0n:
      {==}
    case 1n+xp:
      %add_zero(xp) : {1n+Nat.add(xp, 0n) == 1n+_ : Nat}
      {==}
```

Rules:

- `{a == b : T}` is equality as a type; `{==}` when both sides compute equal.
- Match refines the goal; a recursive call is the induction hypothesis.
- `%e : P` rewrites with `e : {a == b : T}`; `_` in `P` marks where `b` goes.
- `for x: A` parameters; `for y: B where P(y)` packages a proof; `exs z: C`
  asks for a witness `(z, proof)`.
- `?name` prints the goal; `?TODO` leaves it open (proof incomplete).
- No tactics or proof search — a proof is ordinary Bend code.

A `law` paired with `def` of that name fills the claim. Under modules, a law
`sorted` in `LAWS` is proven by `def Laws.sorted` in `PROOF.bend`.

## App invariant example

```python
# LAWS.bend — "winning is impossible"
law you_cant_win:
  for moves: List<Game.Move>
  board = Game.replay(Game.start(), moves)
  {Game.is_won(board) == False{} : Bool}
```

See `demos/app_win_is_bug_2d/` for a full game + law + proof. After edits:

```bash
bend PROOF.bend
```

## Agent workflow

1. Formalize must-not-break rules in `LAWS.bend` (human intent).
2. Implement code; prove each law in `PROOF.bend`.
3. Gate commits with `bend PROOF.bend` (add `--verdict` when mathematical
   validity matters).
4. Never "fix" a failure by deleting or weakening a law unless the human asks.

## References

- `guide/GUIDE.md` — laws section and proof forms
- `demos/proof_insertion_sort/`, `demos/proof_numerics/`, `demos/app_win_is_bug_2d/`
- `paper/BendTT.pdf`, `bend2/bendtt.lean` — theory / kernel
