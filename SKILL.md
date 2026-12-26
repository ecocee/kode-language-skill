---
name: kode-language-skill
description: Write, build, test, debug, and package programs in the Kode programming language (v0.3.17). Use when working with .kode files, kode.toml/kode.lock projects, kode CLI commands (run, build, check, test, fmt, doctor, lsp), Kode syntax, reference-counted memory (weak), tasks/channels, or installing the Kode toolchain.
license: Apache-2.0
compatibility: Supports macOS (arm64), Linux (x86_64, arm64), Windows (x86_64 preview), and wasm32-wasi (preview). Requires kode CLI or setup.sh/setup.ps1.
metadata:
  author: ecocee
  version: "0.3.17"
  kode-version: "0.3.17"
  language-version: "0.3"
  runtime-abi: "0006"
  repository: "https://github.com/ecocee/Kode"
  website: "https://kode.ecocee.in"
---

# Kode Language Skill

Verified against **`kode 0.3.17`** (language `0.3`, runtime ABI `0006`).
Kode is a statically typed, reference-counted language that compiles ahead-of-time via LLVM to one self-contained native binary with no VM and no tracing GC.

## 1. Check the Environment First

Before writing or running Kode code, verify what is installed:

```sh
kode --version
kode doctor
```

If `kode` is missing or `kode doctor` fails, see [references/installation.md](references/installation.md) for official one-line installers (`setup.sh` / `setup.ps1`), released archives, and source builds.

## 2. Core Workflow for Agents

1. **Fast check with JSON diagnostics:**
   ```sh
   kode check file.kode --format=json
   ```
   Clean files print nothing and exit `0`. Look up any error code with `kode explain E0201`.
2. **Run and test:**
   ```sh
   kode run file.kode [-- args]
   kode test [file-or-folder]
   ```
3. **Format and build:**
   ```sh
   kode fmt file.kode
   kode build --release file.kode -o app
   ```
4. **Check for reference cycles / leaks during testing:**
   ```sh
   KODE_LEAK_CHECK=1 kode run file.kode
   ```

## 3. Critical Language Rules (Do Not Guess)

- **Top-level execution:** Top-level statements run automatically as the program entry point. Defining `fn main()` does **not** run unless `main()` is called at top level (and modules imported by another file cannot have top-level statements).
- **Types & numbers:** Only 64-bit `int` and 64-bit `float` exist (`u8`, `i32`, `f64` do not exist). No implicit `int`/`float` conversion — use `int(x)` or `float(x)`. Integer `+ - *` and unary `-` trap on overflow (`wrapping_*`, `saturating_*`, `checked_*` are available).
- **Functions & closures:** Parameter types are always required. Value-returning functions **must** declare `-> RetType`. Closures use `|x: int| expr` (single expression body, explicit parameter types, capture by value).
- **Collections:** Lists `[T]` and maps `{string: V}` are reference-counted. Maps **only** support `string` keys. Empty lists/maps require a type annotation (`xs: [int] = []`, `m: {string: int} = {}`). `xs.sort(cmp)` takes `cmp: fn(T, T) -> int` (`< 0` puts `a` first).
- **Classes & interfaces:** Reference types instantiated with `User(name: "Asha")` (no `new`, no `{ ... }` struct literals, no inheritance). Use interfaces and composition.
- **Optionals & errors:** `T?` with `?.`, `??`, `!`, and flow narrowing (`if x != none { ... }`). `int?`/`float?`/`bool?` work in locals, fields, params, returns, and lists — **not** in maps. Recoverable errors use `throw`, `expr catch e { ... }`, and `try { ... } catch e { ... } finally { ... }`.
- **Memory:** Atomic reference counting (`weak` breaks cycles; optional `KODE_CYCLE_COLLECT=1` trial-deletion collector exists).
- **Concurrency:** `spawn f(args)` and `Channel<T>` only accept sendable types (`int`, `float`, `bool`, `string`, `Channel<T>`). Lists, maps, classes, and functions cannot cross task boundaries (serialize with `json.stringify`/`json.parse` instead).

## 4. Reference Guide (Load On Demand)

| Topic | File |
|---|---|
| Install, `kode doctor`, release vs source build, platforms | [references/installation.md](references/installation.md) |
| Syntax, types, `const fn`, classes, enums, optionals, errors, RC/`weak` | [references/language-guide.md](references/language-guide.md) |
| Stdlib (`json`, `http`, `fs`, `pg`, `math`, `time`), `spawn`/`Channel<T>`, `extern fn` | [references/stdlib-and-concurrency.md](references/stdlib-and-concurrency.md) |
| CLI flags, `kode.toml`/`kode.lock`, `kode test`, `kode lsp`, `wasm32-wasi`, musl | [references/cli-and-packages.md](references/cli-and-packages.md) |
| Unsupported features, hard limits, idiomatic Kode patterns | [references/limitations-and-idioms.md](references/limitations-and-idioms.md) |

## 5. Runnable Examples

- [examples/basics.kode](examples/basics.kode) — types, `const fn`, enums, `match`, classes, interfaces
- [examples/collections_sort.kode](examples/collections_sort.kode) — lists, slices, maps, `sort(cmp)`, `map`/`filter`
- [examples/errors_optionals.kode](examples/errors_optionals.kode) — `T?`, narrowing, `throw`, `try`/`catch`/`finally`
- [examples/concurrency.kode](examples/concurrency.kode) — `spawn`, `await`, `Channel<T>`, `send`/`recv`/`close`
- [examples/project_demo/](examples/project_demo/) — package layout with `kode.toml`, module imports, and `test` blocks
