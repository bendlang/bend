io_eff(CID(Browser.run), async () => {
  const fs = require("node:fs");
  const path = require("node:path");
  const child = require("node:child_process");
  const dir = fs.mkdtempSync(path.join(require("node:os").tmpdir(), "bend-browser-"));
  try {
    const input = path.join(dir, "app.bend");
    const web = path.join(dir, "app.io.mjs");
    const pure = path.join(dir, "app.mjs");
    fs.writeFileSync(input, `import Base

def add(x: U32, y: U32) -> U32:
  U32.add(x, y)

def value(args: List<String>) -> IO(U32):
  import "./value.js"

def main() -> IO(Unit):
  do IO<Unit>:
    IO.sleep(1)
    args : List<String> <- IO.args()
    n : U32 <- value(args)
    IO.exit(add(n, 2))
`);
    fs.writeFileSync(path.join(dir, "value.js"), `io_eff(CID(value), async args => {
  if (args.$ === CID(Nil)) throw new Error("no argument");
  return Number(args.head);
});
`);
    const bun = typeof Bun !== "undefined";
    const prefix = bun && Bun.main.startsWith("/$bunfs/") ? [] : [path.resolve("bend2/main.ts")];
    child.execFileSync(bun ? process.execPath : "bun", [...prefix, input, "-o", web, "-o", pure], {
      env: { ...process.env, BEND_NO_TELEMETRY: "1" },
    });
    const { pathToFileURL } = require("node:url");
    const { default: lib } = await import(pathToFileURL(pure).href);
    if (Object.keys(lib).join() !== "add" || lib.add(20)(22) !== 42) return 1;
    const { default: run } = await import(pathToFileURL(web).href);
    const [a, b] = await Promise.all([run(["40"]), run(["5"])]);
    if (b !== 7) return 2;
    try {
      await run();
      return 3;
    } catch (e) {
      if (e.message !== "no argument") throw e;
    }
    return a;
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});
