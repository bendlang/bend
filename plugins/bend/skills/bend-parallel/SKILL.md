---
name: bend-parallel
description: >-
  Parallelize Bend with balanced parallel calls and GPU bang-calls. Use when
  speeding up Bend code, writing a b = f() g() or f!(…), or setting
  +RTS --threads / --gpu on a native binary.
---

# Parallel Bend

No threads, locks, or kernels to write by hand. Split work into balanced
independent calls; Bend schedules them across cores or the GPU.

## Parallel call (CPU)

```python
import Base

def pow2(+n: Nat) -> U32:
  match n:
    case 0n:
      1
    case 1n+p:
      a b = pow2(p) pow2(p)  # parallel call: both sides independent
      (a + b : U32)

def main() -> IO(Unit):
  IO.print(U32.show(pow2(20n)))   # native binary: parallel on CPU
```

Keep both sides roughly the same cost: the scheduler is binary fork-join and
does not migrate tasks mid-flight.

## GPU bang-call

A `!` after the function name sends that call (and every parallel call inside
it) to the GPU. With no GPU, `!` still runs in parallel on the CPU.

```python
def main() -> IO(Unit):
  IO.print(U32.show(pow2!(20n)))  # GPU when available
```

```bash
bend pow2.bend
bend pow2.bend -o pow2            # clang 19+ (or Metal/CUDA) for !
./pow2 +RTS --threads 8           # CPU worker cap
./pow2 +RTS --gpu 4GB             # GPU heap cap; --gpu off → ! on CPU
```

A binary that uses `!` also emits `pow2.gpu` beside it (Metal on macOS; CUDA
12/13 on Linux under `$CUDA_HOME`, `/usr/local/cuda`, or `/opt/cuda`).

## Rules (from `bend guide` / README)

- Calls must be independent (purity + affinity give this) and balanced (you).
- Uniform numeric work suits the GPU; divergent CPU-bound work often stays
  faster without `!`.
- Shared `+` values read by every lane cost atomics per read.
- The JavaScript target (`-o file.js`) ignores parallelism and runs sequentially.
- One GPU per program; atomic arrays across threads need `@unsafe` (experimental).
- Before a parallel app: `bend guide shaders` (`guide/SHADERS.md`).

## References

- `guide/GUIDE.md` — Parallelism, Tooling (`+RTS`)
- `paper/BendRT.pdf` — runtime
- Demos: `demos/pure_par_sum`, `demos/pure_par_sort`, `demos/app_*`
