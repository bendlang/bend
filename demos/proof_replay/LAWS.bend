import Base
import ./main.bend as App

# Dropping a late completion after cancel changes nothing, even when
# further events arrive. The state before cancellation is arbitrary.
law cancelled:
  for state: App.State
  for n: Nat
  for +rest: List<&2, App.Action>
  {App.replay(App.Cancel{} <> App.Finish{n} <> rest, state)
    == App.replay(rest, App.Idle{}) : App.State}

law replaced:
  {App.replay([App.Start{1n}, App.Start{2n}, App.Finish{1n}], App.Idle{})
    == App.Waiting{2n} : App.State}

law completed:
  {App.main() == App.Visible{2n} : App.State}
