function cli_separator() {
  const child = require("node:child_process");
  const fs = require("node:fs");
  const path = require("node:path");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  // The Bun launcher consumes the first separator when running from source.
  const cli = bun && Bun.main.startsWith("/$bunfs/") ? [] : [path.resolve("bend2/main.ts"), "--"];
  const dir = fs.mkdtempSync(path.join(require("node:os").tmpdir(), "bend-separator-"));
  const run = (...args) => child.spawnSync(command, [...cli, ...args], {
    cwd: dir, encoding: "utf8", env: { ...process.env, BEND_NO_TELEMETRY: "1" },
  });
  try {
    const name = "-program.bend";
    fs.writeFileSync(path.join(dir, name), `import Base

def main() -> IO(Unit):
  do IO<Unit>:
    xs : List<String> <- IO.args()
    IO.print(List.show(~&1, ~String, ~(s => s), xs))
`);
    const before = run("--", name, "--sample", "--", "--help");
    if (before.status !== 0 || before.stdout !== "[-program.bend, --sample, --, --help]\n") return 1;
    const after = run("./" + name, "x", "--", "--sample");
    if (after.status !== 0 || after.stdout !== "[./-program.bend, x, --sample]\n") return 2;
    const check = run("--check-only", "--", name);
    if (check.status !== 0 || !check.stdout.startsWith("ALL PROOFS CHECK\n")) return 3;
    const bad = run("--check-only", "--", name, "--sample");
    return bad.status === 1 && bad.stderr.includes("arguments go to a run") ? 0 : 4;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Cli.separator), cli_separator);
