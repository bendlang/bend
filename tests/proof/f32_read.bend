# Check the reader itself, not the compiler's native decimal conversion.
import Base

def one() -> {F32.read("1") == Some{1.0} : Maybe<&2, F32>}:
  {==}

def bits(s: String) -> Maybe<&2, U32>:
  Maybe.map(&2, F32, U32, F32.bits, F32.read(s))

def negative_zero() -> {bits("-0.0e999") == Some{2147483648} : Maybe<&2, U32>}:
  {==}

# Consecutive midpoints round in opposite directions.
def even_down() -> {F32.read("16777217") == Some{16777216.0} : Maybe<&2, F32>}:
  {==}

def even_up() -> {F32.read("16777219") == Some{16777220.0} : Maybe<&2, F32>}:
  {==}

# Just above 1 + 2^-24, though rounding through binary64 would lose it.
def above_tie() ->
  {bits("1.0000000596046447753906250001") == Some{1065353217} : Maybe<&2, U32>}:
  {==}

# -5^150 * 10^-150 = -2^-150 rounds to negative zero.
def half_min() ->
  {bits("-700649232162408535461864791644958065640130970938257885878534141944895541342930300743319094181060791015625e-150")
    == Some{2147483648} : Maybe<&2, U32>}:
  {==}

def subnormal() -> {bits("-7.01e-46") == Some{2147483649} : Maybe<&2, U32>}:
  {==}

# Rounding can carry from the largest subnormal to the smallest normal.
def min_normal() -> {bits("1.1754943e-38") == Some{8388608} : Maybe<&2, U32>}:
  {==}

# The last integer below 2^128 - 2^103 rounds to max finite, the tie to infinity.
def max_finite() ->
  {bits("340282356779733661637539395458142568447")
    == Some{2139095039} : Maybe<&2, U32>}:
  {==}

def overflow() ->
  {bits("340282356779733661637539395458142568448")
    == Some{2139095040} : Maybe<&2, U32>}:
  {==}

def missing_digit() -> {F32.read("1.e+") == None{} : Maybe<&2, F32>}:
  {==}

def main() -> U32:
  Maybe.default(&2, U32, bits("\t+.125E+2"), 0)

#|1095237632
