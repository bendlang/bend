---
name: bend
description: >-
  Write, check, and run Bend programs with the bend CLI. Use when installing
  Bend, reading bend guide / bend base, checking or running .bend files,
  emitting C/JS/BendTT with -o, bundling HTML, or publishing to the hub.
---

# Bend CLI and workflow

Bend is a dependently typed, affine language. Syntax looks like Python;
semantics are closer to Lean/Haskell with affine resources. Read
`guide/GUIDE.md` (also `bend guide`) before inventing syntax. Do not invent
features: if it is not in the guide, Base, or `bend --help`, it is not there.

## Install

```bash
curl -fsSL https://bend-lang.com/install.sh | sh
bend version
```

The installed `bend` ignores a project's `bunfig.toml` and `.env`. From a
checkout, `bun bend2/main.ts` reads them — prefer installed `bend` on
untrusted code.

## Commands (`bend --help`)

```bash
bend <file.bend> [args]                 # check, then run main with args
bend <file.bend> -o <out>               # binary, or .c / .js / .mjs / .bendtt
bend <file.bend> --check-only           # check imports; run nothing
bend <file.bend> --verdict              # check, then BendTT kernel recheck
bend <file.bend> --publish [<name>@<v>] # publish file + imports (name needs login)
bend link <name>@<version> 0x<hash>     # name a package already on the hub
bend login                              # BendAI login for named publish
bend <page.html> -o <dir>               # bundle a page that imports .bend
bend base [--types|<name>]              # print Base, its types, or a name
bend update                             # install latest bend
bend version
bend guide                              # print guide/GUIDE.md
bend guide shaders                      # print guide/SHADERS.md
bend guide effects                      # print guide/EFFECTS.md
```

`-o` by extension: no ext → native binary (clang 14+; 19+/Metal/CUDA for `!`);
`.c` → C source; `.js`/`.cjs` → JS; `.mjs` → ES module of non-IO defs;
`.bendtt` → BendTT text for the kernel.

## Minimal program

```python
import Base

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("Hello, world!")
```

```bash
bend hello.bend
```

- `main` returning `IO` runs compiled.
- `main` returning a value is normalized by the checker and printed.
- No `main` → check only.

## Agent defaults (from README)

When using Bend in a project:

- run `bend guide` to learn it
- keep important rules in `LAWS.bend` (see skill `bend-laws`)
- run `bend PROOF.bend` before committing
- parallelize when speed matters (see skill `bend-parallel`)

## Layout pointers

| Path | Role |
|------|------|
| `guide/GUIDE.md` | Language guide (`bend guide`) |
| `guide/EFFECTS.md` | Custom effects in C/JS; building `-o x.c` |
| `bend2/base.bend` | Prelude (`bend base`) |
| `demos/` | Apps, servers, proofs (each may have `LAWS.bend`) |
| `AGENTS.md` | Repo map for contributors; do not edit `bend2/bend.ts` |

## Limits to remember

No type classes/traits; no tactics; affine values (closures/arrays not freely
shared); Nat/U32/F32 only; no if-else (match on Bool); JS target is single-core;
native `!` needs clang 19+ and Metal or CUDA 12+. Full list: README Limitations.

## Support

- Site: https://bend-lang.com
- Discord: https://discord.bend-lang.com
- Issues: https://github.com/bendlang/bend/issues
