function cli_command_usage() {
  const child = require("node:child_process");
  const path = require("node:path");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  const cli = bun && Bun.main.startsWith("/$bunfs/") ? [] : [path.resolve("bend2/main.ts")];
  const run = (...args) => child.spawnSync(command, [...cli, ...args], {
    encoding: "utf8", env: { ...process.env, BEND_NO_TELEMETRY: "1" },
  });
  const help = run("--help");
  if (help.status !== 0 || !help.stdout.includes("bend guide [<name>]")) return 1;
  for (const [name, arg, usage] of [
    ["guide", "effects", "bend guide [<name>]"],
    ["base", "--types", "bend base [--types|<name>]"],
  ]) {
    const bad = run(name, arg, "surplus");
    if (bad.status !== 1 || !bad.stderr.includes(usage) || !bad.stderr.includes("surplus")) {
      return name === "guide" ? 2 : 3;
    }
  }
  return 0;
}

io_eff(CID(Cli.command_usage), cli_command_usage);
