function build_stop() {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  const cli = bun && Bun.main.startsWith("/$bunfs/") ? [] : [path.resolve("bend2/main.ts")];
  // Outside the repo, so a run the alarm kills leaves no files in the tree.
  const dir = fs.mkdtempSync(path.join(require("node:os").tmpdir(), "bend-build-stop-"));
  const at = path.join(dir, "pid");
  const alive = () => {
    try {
      return process.kill(Number(fs.readFileSync(at, "utf8")), 0);
    } catch {
      return false;
    }
  };
  try {
    const tmp = path.join(dir, "tmp");
    const cc = path.join(dir, "cc");
    fs.mkdirSync(tmp);
    fs.writeFileSync(path.join(dir, "main.bend"),
      'import Base\n\ndef main() -> IO(Unit):\n  IO.print("built")\n');
    // $CC passes for clang, says where it runs, and never ends by itself
    fs.writeFileSync(cc, '#!/bin/sh\nif [ "$1" = --version ]; then\n'
      + '  echo "clang version 19.0.0"\n  exit\nfi\necho $$ > "' + at
      + '"\nexec sleep 30\n', { mode: 0o755 });
    // bend builds in the background; once its compiler runs, it is told to stop
    const got = child.spawnSync("sh", ["-c", '"$0" "$@" main.bend -o out 2> err &\n'
      + 'b=$!\nn=0\nwhile [ ! -s pid ] && [ $n -lt 60 ]; do\n  sleep 0.05\n'
      + '  n=$((n + 1))\ndone\nkill -TERM $b\nwait $b\necho $?\n', command, ...cli],
      { cwd: dir, encoding: "utf8", timeout: 4000,
        env: { ...process.env, CC: cc, TMPDIR: tmp, BEND_NO_TELEMETRY: "1" } });
    if (!fs.existsSync(at)) {
      return 1;
    }
    if (got.stdout.trim() !== "1" || !fs.readFileSync(path.join(dir, "err"), "utf8")
      .includes("cc was stopped building out")) {
      return 2;
    }
    if (alive()) {
      return 3;
    }
    return fs.readdirSync(tmp).length === 0 && !fs.existsSync(path.join(dir, "out"))
      ? 0 : 4;
  } finally {
    if (alive()) {
      process.kill(Number(fs.readFileSync(at, "utf8")));
    }
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Build.stop), build_stop);
