# A match puts f, not x => f(x), in the kernel's goal. Reusing a proof
# must preserve that f in both a reconstructed field and a helper argument,
# even across two calls and a type alias (#1623).
import Base

type Box is Type:
  Box{value: Type -> Type}

def reflexive(-x: Box) -> {x == x : Box}:
  {==}

def reuse(h: Box) -> {h == h : Box}:
  match h:
    case Box{f}: reflexive(Box{f})

def Fn() -> Type:
  Type -> Type

def helper(f: Fn) -> {Box{f} == Box{f} : Box}:
  reflexive(Box{f})

def forward(f: Fn) -> {Box{f} == Box{f} : Box}:
  helper(f)

def via_arg(h: Box) -> {h == h : Box}:
  match h:
    case Box{f}: forward(x => f(x))

def direct(f: Fn) -> {Box{f} == Box{f} : Box}:
  helper(f)

def rewrite(-f: Fn, -g: Fn, e: {f == g : Fn}) -> {Box{f} == Box{g} : Box}:
  %e : {Box{f} == Box{_} : Box}
  {==}

def via_rewrite(h: Box) -> {h == h : Box}:
  match h:
    case Box{f}: rewrite(f, f, {==})

def pack(f: Fn) -> Box:
  Box{f}

def unpacked(f: Fn) -> {pack(f) == Box{x => f(x)} : Box}:
  {==}

def some(f: Fn) -> Maybe<&1, Fn>:
  Some{f}

def wrapped(f: Fn) -> {some(f) == Some{f} : Maybe<&1, Fn>}:
  {==}

# The abstract field and the same field at a function type must agree.
def rebuild(-A: Type, m: Maybe<&1, A>) -> Maybe<&1, A>:
  match m:
    case None{}: None{}
    case Some{x}: Some{x}

def rebuild_fn(m: Maybe<&1, Fn>) -> Maybe<&1, Fn>:
  match m:
    case None{}: None{}
    case Some{x}: Some{x}

def same(m: Maybe<&1, Fn>) -> {rebuild_fn(m) == rebuild(Fn, m) : Maybe<&1, Fn>}:
  match m:
    case None{}: {==}
    case Some{f}: {==}

# Named and partial functions still need applications for conversion.
def id(A: Type) -> Type:
  A

def mk() -> Box:
  Box{id}

def named() -> {mk() == Box{x => id(x)} : Box}:
  {==}

def compose(f: Fn, g: Fn) -> Fn:
  x => f(g(x))

def composed(f: Fn) -> {compose(f, id) == f : Fn}:
  {==}

def via_composed(f: Fn) -> {Box{x => f(id(x))} == Box{f} : Box}:
  helper(f)

def use_composed(h: Box) -> Type:
  match h:
    case Box{f}:
      p = composed(f)
      Type

def use_via(h: Box) -> Type:
  match h:
    case Box{f}:
      p = via_composed(f)
      Type

# A dependent, curried callback also forwards a function argument.
type Poly is Type:
  Poly{fn: @-A: Type -> (A -> A) -> A -> A}

def poly_refl(-x: Poly) -> {x == x : Poly}:
  {==}

def poly(p: Poly) -> {p == p : Poly}:
  match p:
    case Poly{f}: poly_refl(Poly{A => g => a => f(A, g, a)})

# These are not eta-redexes: the quantity differs or x occurs earlier.
type Erased is Type:
  Erased{f: @-x: Type -> Type, g: @-x: Type -> Type -> Type}

def live_arg(e: Erased) -> Box:
  match e:
    case Erased{f, g}: Box{x => f(x)}

def captured(e: Erased) -> Box:
  match e:
    case Erased{f, g}: Box{x => g(x, x)}

#|ALL PROOFS CHECK
#|Use --verdict for mathematical validity.
