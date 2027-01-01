---
name: kode-language-skill
description: Write, build, test, debug, and package programs in the Kode programming language (v0.3.19). Use when working with .kode files, kode.toml/kode.lock projects, kode CLI commands (run, build, check, test, cache, show, lint, fmt, doctor, lsp), Kode syntax, stdlib/HTTP/PostgreSQL, property testing (std/prop), reference-counted memory (weak), tasks/channels, or installing the Kode toolchain.
license: Apache-2.0
compatibility: Supports macOS (arm64), Linux (x86_64, arm64), Windows (x86_64 via MinGW-w64), and wasm32-wasi (preview). Requires kode CLI or setup.sh/setup.ps1.
metadata:
  author: ecocee
  version: "0.3.19"
  kode-version: "0.3.19"
  language-version: "0.3"
  runtime-abi: "0006"
  repository: "https://github.com/ecocee/Kode"
  website: "https://kode.ecocee.in"
---

# Kode Language Skill

Verified against **`kode 0.3.19`** (language `0.3`, runtime ABI `0006`).
Kode is a statically typed, reference-counted language compiled ahead-of-time via LLVM to one self-contained native binary with no VM and no tracing GC.

## When to Apply

Use this skill when:
- Writing, reviewing, or refactoring `.kode` programs and `kode.toml` packages
- Installing or troubleshooting the `kode` toolchain (`kode doctor`, `setup.sh` / `setup.ps1`)
- Using `const fn`, `extern fn` C FFI, `Router`/`http`/`pg`, `spawn`/`Channel<T>`, or `weak` references
- Fixing compiler diagnostics (`E0xxx`) or reference-counting leaks (`KODE_LEAK_CHECK=1`)

## 1. Check the Environment First

```sh
kode --version
kode doctor
```

If `kode` is missing or `kode doctor` fails, load [references/01-installation-and-platforms.md](references/01-installation-and-platforms.md).

## 2. Core Agent Workflow

```sh
kode check file.kode --format=json      # structured JSON diagnostics (empty + exit 0 when clean)
kode explain E0201                      # explain any error code
kode fmt file.kode                      # format source
kode test [file-or-folder]              # run `test "..." { ... }` blocks (--seed, --replay, --failed, --slowest)
kode lint [path] [--dead]               # find unused private definitions
kode show <name> [--callers]            # inspect symbol definition and call sites
kode cache status|prune                 # inspect or prune incremental cache
KODE_LEAK_CHECK=1 kode run file.kode    # run and verify zero RC leaks (prints cycle hints)
kode build --release file.kode -o app   # build stripped native binary
kode build --debug file.kode -o app     # unoptimized build with DWARF line tables & backtraces
```

Or run the bundled verification helper:

```sh
python3 scripts/kode_verify.py file.kode --run
```

## 3. Critical Rules (Never Guess from Other Languages)

- **Top-level execution:** Top-level statements run automatically. `fn main()` does **not** run unless called at top level. Imported modules cannot have top-level statements (`E0403`).
- **Numbers:** Only 64-bit `int` and `float` (`u8`/`i32`/`f64` are `E0303`). No implicit numeric coercion (`int(x)`, `float(x)`). `int` `+ - *` and unary `-` trap on overflow.
- **Logical ops:** Use `and`, `or`, `not` (not `&&`, `||`, `!`).
- **Functions & closures:** Value-returning functions require `-> Type`. Closures `|x: int| expr` take a single expression, require param types (`E0241`), capture by value, and cannot capture `this` fields directly (`E0242`).
- **Classes & enums:** Construct classes with `User(name: "Asha")` (no `new`, no `{ ... }`, no inheritance — use `interface` + composition). Enums support payloads + exhaustive `match`.
- **Collections:** Empty lists/maps/channels require types (`xs: [int] = []`, `m: {string: int} = {}`, `ch: Channel<int> = channel()`). Map keys are `string`-only; `xs.sort(cmp)` takes `fn(T, T) -> int` (`< 0` puts `a` first).
- **Memory & concurrency:** Atomic RC (`weak` breaks cycles). `spawn` and `Channel<T>` only accept sendable types (`int`, `float`, `bool`, `string`, `Channel<T>`).

## 4. Reference Chapters (Progressive Disclosure)

| Chapter | Topic |
|---|---|
| [01-installation-and-platforms.md](references/01-installation-and-platforms.md) | `setup.sh`/`setup.ps1`, source build, `kode doctor`, platforms & cross-targets |
| [02-syntax-and-types.md](references/02-syntax-and-types.md) | Lexical rules, types, `const fn`, overflow-safe ops, control flow |
| [03-functions-and-generics.md](references/03-functions-and-generics.md) | Functions, closures, monomorphized generics, `extern fn` C FFI |
| [04-classes-enums-interfaces.md](references/04-classes-enums-interfaces.md) | Classes, methods, interfaces, enums, `match`/`is` |
| [05-collections-and-strings.md](references/05-collections-and-strings.md) | `string`, `StringBuilder`, `bytes(n)`, `[T]`, `sort(cmp)`, slices, `{string: V}` |
| [06-optionals-and-errors.md](references/06-optionals-and-errors.md) | `T?`, `?.`, `??`, `!`, narrowing, `throw`, `try`/`catch`/`finally` |
| [07-memory-and-performance.md](references/07-memory-and-performance.md) | Atomic RC, `weak`, `KODE_LEAK_CHECK=1`, `KODE_CYCLE_COLLECT=1`, perf tips |
| [08-concurrency-and-channels.md](references/08-concurrency-and-channels.md) | `spawn`, `await`, `Task<T>`, `Channel<T>`, sendable rules |
| [09-stdlib-and-modules.md](references/09-stdlib-and-modules.md) | `std/*` modules, `json`, `math`, `fs`, `time`, `exec` |
| [10-web-http-tls-and-pg.md](references/10-web-http-tls-and-pg.md) | `serve`, `serve_tls` (DER), `Router`, `http_get`/`post`, `pg` client |
| [11-cli-packages-and-editors.md](references/11-cli-packages-and-editors.md) | CLI flags, `--format=json`, `kode.toml`/`kode.lock`, `kode lsp`, `wasm32-wasi` |
| [12-limitations-and-idioms.md](references/12-limitations-and-idioms.md) | Unsupported features, hard limits, idiomatic patterns, agent pitfalls |
| [13-tooling-cache-and-testing.md](references/13-tooling-cache-and-testing.md) | `kode cache`, `kode show`, `kode lint`, `std/prop`, `debug_assert`, `--debug` |

## 5. Runnable Examples & Scripts

- [examples/basics.kode](examples/basics.kode) — `const fn`, enums, `match`, classes, interfaces
- [examples/collections_sort.kode](examples/collections_sort.kode) — lists, maps, `sort(cmp)`, `map`/`filter`
- [examples/errors_optionals.kode](examples/errors_optionals.kode) — `T?`, narrowing, `throw`, `try`/`catch`/`finally`
- [examples/concurrency.kode](examples/concurrency.kode) — `spawn`, `await`, `Channel<T>`
- [examples/web_router.kode](examples/web_router.kode) — `Router`, `Request`, `Response`, `Json`, `std/math`
- [examples/tooling_and_prop.kode](examples/tooling_and_prop.kode) — `std/prop` property testing, `debug_assert`, `{string: int?}`, `test` blocks
- [examples/project_demo/](examples/project_demo/) — `kode.toml` package with module imports and `test` blocks
- [scripts/kode_verify.py](scripts/kode_verify.py) — agent verification runner (`fmt`, `--format=json`, `test`, leak check)
