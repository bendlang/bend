# Loops

`while` and `for` loops for Bend, each with an invariant, and a decreasing
size for `while`. This folder is all of it: no other file of the repo changes,
so a sync with upstream cannot conflict with it.

| File | What it holds |
| --- | --- |
| `loop.bend` | The library: `run_while`, `run_for` and their theorems |
| `main.bend` | Two examples: division by subtraction, and a sum |
| `SPEC.bend`, `LAWS.bend`, `PROOF.bend` | What the examples must do, and the proofs |
| `test.sh` | Checks all of it, and that four broken loops are refused |

## Why

Bend repeats work by recursion on a part of an input. A loop that subtracts
`b` from `r` always ends, but `r - b` is not a part of `r`, so Bend refuses it.
Here the recursion is on a count of turns instead, and a proof shows the loop
ends before the count does.

## Use

```python
import ../loops/loop.bend as Loop

# while go(s):  s = body(s)
Loop.run_while(~S, ~go, ~body, ~size, s)

# for i in 0 .. n:  s = body(i, s)
Loop.run_for(~S, ~body, n, s)
```

`S` is the type of the state, a `Data`. `size` is a `Nat` that gets smaller.

| Theorem | You prove, for one turn | You get, for the loop |
| --- | --- | --- |
| `while_inv` | `keep`: the turn keeps `Inv(s)` | `Inv` holds after the loop |
| `while_end` | `less`: the turn makes `size` smaller | `go` is `False` after the loop |
| `for_inv` | `keep`: `Inv(i, s)` gives `Inv(1n+i, body(i, s))` | `Inv(n, ...)` holds after the loop |

Prove `while_end` for every `while`. Without it the loop still stops, but it
may stop early, when it runs out of turns.

## Limits

- This is a library, not syntax: the condition, body and size are defs.
- `go`, `body`, `size` and `Inv` are compile-time arguments, so they are named
  defs and cannot capture local values. Put those values in the state.
- Proofs are written by hand.

## After a sync

```sh
git fetch upstream && git merge upstream/main
sh demos/loops/test.sh             # add --verdict for the Lean kernel
```

A failure means Bend itself changed something the loops use. The fix stays in
this folder.
