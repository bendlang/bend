function env_empty_tz() {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  const cli = bun && Bun.main.startsWith("/$bunfs/")
    ? [] : [path.resolve("bend2/main.ts")];
  const tmp = require("node:os").tmpdir();
  const dir = fs.mkdtempSync(path.join(tmp, "bend_t_tz_"));
  try {
    const file = path.join(dir, "main.bend");
    fs.writeFileSync(file, `import Base

def got(r: Result<&1, &1, U32 & String, String>) -> String:
  match r:
    case Done{value}:
      "[" ++ value ++ "]"
    case Fail{(code, message)}:
      "fail " ++ U32.show(code)

def out(r: Result<&1, &1, U32 & String, U32 & (String & String)>) -> String:
  match r:
    case Done{(code, (stdout, stderr))}:
      stdout
    case Fail{(code, message)}:
      "fail " ++ U32.show(code)

def main() -> IO(Unit):
  do IO<Unit>:
    a : Result<&1, &1, U32 & String, String> <- IO.get_env("TZ")
    x : Unit <- IO.print(got(a))
    b : Result<&1, &1, U32 & String, U32 & (String & String)> <-
      Process.run("/bin/sh", ["-c", "printf %s \\"[\${TZ-unset}]\\""],
        "", 128, 5000)
    IO.print(out(b))
`);
    // Bun misreads only a TZ it started with, so each case is a new process.
    const run = (tz) => {
      const env = { ...process.env, BEND_NO_TELEMETRY: "1" };
      delete env.TZ;
      const ran = child.spawnSync(command, [...cli, file], {
        encoding: "utf8", env: { ...env, ...tz },
      });
      if (ran.error || ran.status !== 0) {
        throw ran.error ?? new Error(ran.stderr);
      }
      return ran.stdout.split("\n");
    };
    const empty = run({ TZ: "" });
    const unset = run({});
    // one bit per failure: get_env then the child, TZ empty then unset
    return (empty[0] === "[]" ? 0 : 1) + (empty[1] === "[]" ? 0 : 2)
      + (unset[0] === "fail 2" ? 0 : 4) + (unset[1] === "[unset]" ? 0 : 8);
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Host.env_empty_tz), env_empty_tz);
