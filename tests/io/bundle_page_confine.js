function bundle_page_confine() {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const dir = fs.mkdtempSync(path.join(process.cwd(), ".bend-page-confine-"));
  const env = { ...process.env, HOME: dir, BEND_NO_TELEMETRY: "1",
    BEND_ORIGIN: "http://127.0.0.1:9" };
  const canary = "CANARY_bd3311 = hunter2";
  const build = (page, out) => child.spawnSync(process.execPath,
    [path.resolve("bend2/main.ts"), page, "-o", out],
    { encoding: "utf8", env, timeout: 20000 });
  const pageDir = path.join(dir, "page");
  const secretDir = path.join(dir, "secretdir");
  const libDir = path.join(dir, "lib");
  const outs = path.join(dir, "outs");
  const leaks = (root) => {
    for (const ent of fs.readdirSync(root, { withFileTypes: true })) {
      const at = path.join(root, ent.name);
      if (ent.isDirectory() && leaks(at)) return true;
      if (ent.isFile() && fs.readFileSync(at, "utf8").includes(canary)) {
        return true;
      }
    }
    return false;
  };
  const inline = (spec) => '<script type="module">import * as G from '
    + JSON.stringify(spec) + '; console.log(G);</script>\n';
  try {
    for (const at of [pageDir, secretDir, libDir, outs]) fs.mkdirSync(at);
    fs.writeFileSync(path.join(secretDir, "credentials"),
      canary + "\nsecond SECRET2\n");
    fs.writeFileSync(path.join(pageDir, "good.bend"),
      "import Base\ndef value() -> U32:\n  42\n");
    fs.writeFileSync(path.join(libDir, "helper.bend"),
      "import Base\ndef value() -> U32:\n  7\n");
    fs.symlinkSync(path.join(secretDir, "credentials"),
      path.join(pageDir, "leak.bend"));
    // A bare specifier through node_modules must not reach the same secret.
    const modules = path.join(pageDir, "node_modules");
    fs.mkdirSync(modules);
    fs.symlinkSync(secretDir, path.join(modules, "pkg"));
    const absolute = path.join(secretDir, "credentials");
    for (const [name, spec] of [["rel", "../secretdir/credentials"],
      ["abs", absolute], ["link", "./leak.bend"], ["bare", "pkg/credentials"]]) {
      fs.writeFileSync(path.join(pageDir, name + ".html"), inline(spec));
    }
    fs.writeFileSync(path.join(pageDir, "ok.html"),
      '<script type="module">import G from "./good.bend";'
      + " console.log(G.value());</script>\n");
    // A real out-of-tree .bend module is compiled, not copied as an asset.
    fs.writeFileSync(path.join(pageDir, "out.html"),
      '<script type="module">import G from "../lib/helper.bend";'
      + " console.log(G.value());</script>\n");
    for (const [name, want] of [["ok", "42"], ["out", "7"]]) {
      const ok = build(path.join(pageDir, name + ".html"), path.join(outs, name));
      if (ok.status !== 0) return 1;
      const js = fs.readdirSync(path.join(outs, name))
        .find((f) => f.endsWith(".js"));
      if (js === undefined || child.spawnSync(process.execPath,
        [path.join(outs, name, js)], { encoding: "utf8" }).stdout.trim() !== want) {
        return 2;
      }
    }
    // Every escaping import is refused with a clean CLI error, not a crash.
    for (const name of ["rel", "abs", "link", "bare"]) {
      const r = build(path.join(pageDir, name + ".html"), path.join(outs, name));
      if (r.status !== 1 || !r.stderr.includes("outside the page directory")
        || r.stderr.includes("Bundle failed")
        || r.stderr.includes("AggregateError")) {
        return 3;
      }
    }
    // No output directory copied the out-of-tree secret.
    if (leaks(outs)) return 4;
    return 0;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
}

io_eff(CID(Bundle.page_confine), bundle_page_confine);
