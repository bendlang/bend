# A completion belongs to the request that started it. Use a fresh ticket
# for each request; cancelling retires the current ticket.
import Base

type State is Data:
  Idle{}
  Waiting{ticket: Nat}
  Visible{ticket: Nat}

type Action is Data:
  Start{ticket: Nat}
  Cancel{}
  Finish{ticket: Nat}

def finish(state: State, ticket: Nat) -> State:
  match state:
    case Idle{}: Idle{}
    case Waiting{+n}:
      Bool.pick(State, Nat.is_eq(n, ticket), Visible{n}, Waiting{n})
    case Visible{n}: Visible{n}

def step(action: Action, state: State) -> State:
  match action:
    case Start{n}: Waiting{n}
    case Cancel{}: Idle{}
    case Finish{n}: finish(state, n)

def replay(actions: List<&2, Action>, state: State) -> State:
  match actions:
    case Nil{}: state
    case a <> rest: replay(rest, step(a, state))

def main() -> State:
  replay([Start{1n}, Cancel{}, Start{2n}, Finish{1n}, Finish{2n}], Idle{})
