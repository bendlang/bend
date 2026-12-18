# `/` and `%` name T.div and T.mod, and T defaults to Nat: Nat.div and
# Nat.mod read the quotient and the remainder off Nat.divmod
import Base

# With a variable divisor, Nat.divmod cannot reduce to a pair.
def div_is_fst(a: Nat, b: Nat) ->
  {Nat.div(a, b) == Pair.fst(Nat, Nat, Nat.divmod(a, b)) : Nat}:
  {==}

def mod_is_snd(a: Nat, b: Nat) ->
  {Nat.mod(a, b) == Pair.snd(Nat, Nat, Nat.divmod(a, b)) : Nat}:
  {==}

def main() -> Nat & Nat:
  ((7n / 2n : Nat), (7n % 2n : Nat))

#|(3n, 1n)
