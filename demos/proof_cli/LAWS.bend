import Base
import ./command.bend as Cli
import ./model.bend as M

law usage_error:
  {M.model(M.World{["pkg", "--frob"], [], True{}, False{}})
    == M.Ran{2, "", "error: unexpected argument '--frob' found\n"} : M.Ran}

law help:
  {M.model(M.World{["pkg", "--help"], [], False{}, True{}})
    == M.Ran{0, "usage: pkg --help\n", ""} : M.Ran}

law no_color:
  {M.model(M.World{["pkg", "--help"], [("NO_COLOR", "1")], True{}, True{}})
    == M.Ran{0, "usage: pkg --help\n", ""} : M.Ran}

law terminal:
  {M.model(M.World{["pkg", "--help"], [], True{}, False{}})
    == M.Ran{0, SCon{Chr{27}, "[1musage:" ++ SCon{Chr{27}, "[0m pkg --help\n"}}, ""} : M.Ran}

law missing:
  {M.model(M.World{["pkg"], [], False{}, False{}})
    == M.Ran{2, "", "usage: pkg --help\n"} : M.Ran}

law stop:
  for rest: Cli.Script
  {M.observe(Cli.Stop{7, rest}, "a", "b") == M.Ran{7, "a", "b"} : M.Ran}

law die:
  for rest: Cli.Script
  {M.observe(Cli.Die{3, "bad", rest}, "a", "b") == M.Ran{3, "a", "bbad\n"} : M.Ran}
