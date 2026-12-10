function checkup_import_grammar() {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const bun = typeof Bun !== "undefined";
  const command = bun ? process.execPath : "bun";
  const cli = bun && Bun.main.startsWith("/$bunfs/")
    ? [] : [path.resolve("bend2/main.ts")];
  // A dot-free root: an absolute .bend import must stay inside the loader's
  // plain-name grammar, which a dotted temp-dir component would break.
  const dir = fs.mkdtempSync("/tmp/bend-checkup-grammar-");
  try {
    const proj = path.join(dir, "proj");
    const secret = path.join(dir, "secretdir");
    const home = path.join(dir, "home");
    for (const at of [proj, secret, home]) fs.mkdirSync(at);
    const canary = "CANARY_checkup_grammar_7f3a";
    const printed = "PRINTED_checkup_grammar_9c1d";
    const grammar = "GRAMMAR_checkup_grammar_5e2b";
    const credentials = path.join(secret, "credentials");
    const code_txt = path.join(secret, "code.txt");
    const real = path.join(secret, "real.bend");
    const dotted = path.join(proj, "bad.name.bend");
    fs.writeFileSync(credentials, canary + " = swordfish\nsecond line\n");
    fs.writeFileSync(code_txt, "import Base\n\ndef main() -> IO(Unit):\n"
      + "  do IO<Unit>:\n    IO.print(\"" + printed + "\")\n");
    fs.writeFileSync(real, "import Base\n\ndef main() -> U32:\n  37\n");
    fs.writeFileSync(path.join(proj, "helper.bend"),
      "import Base\n\ndef main() -> U32:\n  9\n");
    fs.writeFileSync(dotted, grammar + "\n");
    fs.symlinkSync(credentials, path.join(proj, "leak.bend"));
    fs.symlinkSync(dotted, path.join(proj, "alias.bend"));
    fs.mkdirSync(path.join(proj, "0xab"));
    fs.writeFileSync(path.join(proj, "0xab", "hub.bend"),
      "import Base\n\ndef main() -> IO(Unit):\n"
      + "  do IO<Unit>:\n    IO.print(\"" + printed + "\")\n");
    const env = { ...process.env, BEND_NO_TELEMETRY: "1", HOME: home,
      BEND_LIB: path.join(dir, "lib"), BEND_HUB: "http://127.0.0.1:1" };
    const checkup = (name, target) => {
      const entry = path.join(proj, name);
      fs.writeFileSync(entry, "import Base\nimport " + target
        + " as L\ndef main() -> U32:\n  1\n");
      return child.spawnSync(command, [...cli, entry, "--checkup"],
        { encoding: "utf8", timeout: 8000, env });
    };
    const suffix = "an import of a .bend file";
    const names = "an import path of plain names";
    const blocked = (name, target, expected = suffix) => {
      const got = checkup(name, target);
      const out = got.stdout + got.stderr;
      return got.status === 1 && !out.includes(canary)
        && !out.includes(printed) && !out.includes(grammar)
        && got.stderr.includes("- expected : " + expected)
        && got.stderr.includes("- observed : '" + target + "'");
    };
    const accepted = (name, target, value) => {
      const got = checkup(name, target);
      return got.status === 0 && got.stdout.includes(value);
    };
    let code = 1;
    if (!blocked("rel.bend", "../secretdir/credentials")) return code;
    code++;
    if (!blocked("abs.bend", credentials)) return code;
    code++;
    if (!blocked("link.bend", "./leak.bend")) return code;
    code++;
    if (!blocked("code.bend", "../secretdir/code.txt")) return code;
    code++;
    if (!blocked("dotted-entry.bend", "./bad.name.bend", names)) return code;
    code++;
    if (!blocked("alias-entry.bend", "./alias.bend", names)) return code;
    code++;
    if (!blocked("hub-entry.bend", "./0xab/hub.bend", names)) return code;
    code++;
    if (!accepted("ok_out.bend", "../secretdir/real.bend", "37")) return code;
    code++;
    if (!accepted("ok_abs.bend", real, "37")) return code;
    code++;
    if (!accepted("ok_local.bend", "./helper.bend", "9")) return code;
    return 0;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Checkup.import_grammar), checkup_import_grammar);
