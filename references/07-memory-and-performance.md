# 07. Memory Model & Performance

## Reference Counting Rules

Kode manages all heap objects (`string`, `[T]`, `{string: V}`, class instances, closures, task handles) via **automatic atomic reference counting** inserted at MIR lowering (`crates/kode-mir/src/lower/mod.rs`). Users never write `retain` or `release`.

- Shared header: `[refcount: i64][kind: i64]`. String literals use `refcount = -1` (static, never freed).
- Every function has a single exit block that releases all live heap locals, and error paths release live temporaries automatically.
- Reference counts are **atomic in every program** so values shared safely across tasks cannot race.

## Cycles, `weak` & Leak Checking

Strong cycles leak because reference counts never reach zero:

```kode
class Node {
    name: string
    child: Node? = none
    weak parent: Node? = none          // breaks parent <-> child cycle
}
```

- **Always run leak checks on tests/programs:**
  ```sh
  KODE_LEAK_CHECK=1 kode run app.kode
  ```
  Exits with code `3`, reports the live object count, and (when single-threaded) prints strong-cycle member hints suggesting `weak` back-edges if any heap objects leak at exit.
- **Opt-in cycle collector (ADR 0066):**
  ```sh
  KODE_CYCLE_COLLECT=1 kode run app.kode
  ```
  Runs a single-threaded trial-deletion pass at exit over class instances (off by default; does not collect cycles through lists or maps).

## Performance Optimization Tips

1. **Build stripped release binaries:** `kode build --release app.kode -o app`.
2. **Use `const fn`** for pure compile-time scalar calculations.
3. **Use `StringBuilder()`** instead of `+` in loops.
4. **Use `xs.sort()`** (zero-arg) when sorting `[int]`, `[float]`, `[string]`, or `[bool]` in natural ascending order (fast runtime sorter vs comparator closure overhead).
5. **Measure before/after** with `kode build --opt=none` vs default `--release`, and check the main repo's `benchmarks/run.sh` and `benchmarks/memory/rc_overhead.sh`.
6. **Compiler optimizations (ADR 0069):** MIR lowers non-escaping local classes into growable scoped bump arenas, borrows loop items without retain/release traffic, folds packed `0..N` fill loops (`ListFill8`), and proves non-overflowing loop reductions (`nsw`) and counted-loop counter increments.

