function output_input_links() {
  const fs = require("node:fs");
  const os = require("node:os");
  const path = require("node:path");
  const child = require("node:child_process");
  // Outside the repo, so a run the alarm kills leaves no files in the tree.
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "bend-output-input-"));
  const inputs = new Map([
    ["main.bend", 'import Base\nimport ./lib.bend as Lib\n'
      + 'def Probe.value() -> IO(U32):\n'
      + '  import "./effect.js"\n  import "./effect.c"\n'
      + 'def main() -> IO(Unit):\n  do IO<Unit>:\n'
      + '    n : U32 <- Probe.value()\n    IO.print(U32.show(U32.add(n, Lib.value())))\n'],
    ["lib.bend", "import Base\ndef value() -> U32:\n  42\n"],
    ["effect.js", "io_eff(CID(Probe.value), () => 0);\n"],
    ["effect.c", '#include "helper.c"\n'],
  ].map(([name, text]) => [path.join(dir, name), text]));
  const main = path.join(dir, "main.bend");
  const options = { encoding: "utf8", timeout: 4000,
    env: { ...process.env, HOME: dir, BEND_ORIGIN: "http://127.0.0.1:9",
      BEND_NO_TELEMETRY: "1" },
  };
  const build = (...outs) => child.spawnSync(process.execPath,
    [path.resolve("bend2/main.ts"), main, ...outs.flatMap((out) => ["-o", out])],
    options);
  const intact = () => [...inputs].every(([file, text]) =>
    fs.readFileSync(file, "utf8") === text);
  const rejects = (got, msg) => got.status === 1 && got.stderr.includes(msg)
    && intact();
  try {
    for (const [file, text] of inputs) fs.writeFileSync(file, text);
    const link = path.join(dir, "out.js");
    const ok = path.join(dir, "ok.js");
    let code = 1;
    if (!rejects(build(main), "is a file the program reads")) return code;
    code++;
    fs.symlinkSync(main, link);
    if (!rejects(build(link), "is a file the program reads")) return code;
    fs.unlinkSync(link);
    code++;
    for (const file of inputs.keys()) {
      fs.linkSync(file, link);
      if (!rejects(build(link), "is a file the program reads")) return code;
      fs.unlinkSync(link);
      code++;
    }
    if (!rejects(build(dir), "or a directory")) return code;
    code++;
    // A rejected output fails the build before any output is written.
    fs.linkSync(main, link);
    if (!rejects(build(ok, link), "is a file the program reads")
      || fs.existsSync(ok)) return code;
    fs.unlinkSync(link);
    code++;
    const binary = path.join(dir, "collision");
    const sentinel = "unchanged\n";
    const existing = [link, binary, binary + ".gpu"];
    for (const out of existing) fs.writeFileSync(out, sentinel);
    const alias = path.join(dir, "alias");
    fs.symlinkSync(dir, alias);
    const fresh = path.join(dir, "fresh.js");
    const normalized = dir + "/./out.js";
    for (const outs of [[link, normalized],
      [fresh, path.join(alias, "fresh.js")],
      [binary, binary + ".gpu"], [binary + ".gpu", binary]]) {
      const got = build(ok, ...outs);
      if (!rejects(got, "conflicts with -o")
        || !outs.every((out) => got.stderr.includes("-o " + out + " "))
        || fs.existsSync(ok) || fs.existsSync(fresh)
        || !existing.every((out) => fs.readFileSync(out, "utf8") === sentinel)) {
        return code;
      }
      code++;
    }
    const header = path.join(dir, "helper.c");
    const header_alias = path.join(dir, "alias.c");
    const header_text = "// Local include.\n";
    fs.writeFileSync(header, header_text);
    inputs.set(header, header_text);
    fs.linkSync(header, header_alias);
    if (!rejects(build(ok, header_alias), "is a file the program reads")
      || fs.existsSync(ok)) return code;
    code++;
    if (build(ok).status !== 0 || !intact()) return code;
    const run = child.spawnSync(process.execPath, [ok], options);
    if (run.status !== 0 || run.stdout.trim() !== "42") return code;
    code++;
    // A GPU archive is an output too, even though it has no -o.
    const bin = path.join(dir, "program");
    const cache = bin + ".gpu";
    const entry = path.join(dir, "gpu.bend");
    const text = "import Base\ndef main() -> U32:\n  42\n";
    fs.unlinkSync(ok);
    fs.writeFileSync(cache, text);
    inputs.set(cache, text);
    fs.symlinkSync(cache, entry);
    const got = child.spawnSync(process.execPath, [path.resolve("bend2/main.ts"),
      entry, "-o", ok, "-o", bin], options);
    if (!rejects(got, "GPU output") || fs.existsSync(ok)
      || fs.existsSync(bin)) return code;
    return 0;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Output.input_links), output_input_links);
