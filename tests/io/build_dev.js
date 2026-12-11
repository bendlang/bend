function build_dev() {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  const cli = bun && Bun.main.startsWith("/$bunfs/") ? [] : [path.resolve("bend2/main.ts")];
  // Outside the repo, so a run the alarm kills leaves no files in the tree.
  const dir = fs.mkdtempSync(path.join(require("node:os").tmpdir(), "bend-build-dev-"));
  try {
    const main = path.join(dir, "main.bend");
    const cc = path.join(dir, "cc");
    const log = path.join(dir, "log");
    const bin = path.join(dir, "out");
    fs.writeFileSync(main, "import Base\n\ndef pow2(+n: Nat) -> U32:\n  match n:\n"
      + "    case 0n:\n      1\n    case 1n+p:\n      a b = pow2(p) pow2(p)\n"
      + "      (a + b : U32)\n\ndef main() -> IO(Unit):\n"
      + "  IO.print(U32.show(pow2!(10n)))\n");
    // $CC is clang, and keeps what bend asked of it
    fs.writeFileSync(cc, '#!/bin/sh\n[ "$1" = --version ] || echo " $* " >> "' + log
      + '"\nexec clang "$@"\n', { mode: 0o755 });
    const run = (cmd, args) => child.spawnSync(cmd, args, { encoding: "utf8",
      env: { ...process.env, CC: cc, BEND_NO_TELEMETRY: "1" } });
    const refuses = (...args) => {
      const got = run(command, [...cli, main, ...args]);
      return got.status === 1 && got.stderr.includes("--dev builds a binary");
    };
    if (!refuses("--dev") || !refuses("-o", path.join(dir, "out.c"), "--dev")
      || fs.existsSync(log)) {
      return 1;
    }
    if (run(command, [...cli, main, "-o", bin, "--dev"]).status !== 0) {
      return 2;
    }
    const asked = fs.readFileSync(log, "utf8");
    if (!asked.includes(" -O1 ") || asked.includes(" -O3 ")
      || asked.includes(" -DBEND_") || fs.existsSync(bin + ".gpu")) {
      return 3;
    }
    const got = run(bin, []);
    return got.status === 0 && got.stdout.trim() === "1024" ? 0 : 4;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Build.dev), build_dev);
