# 11. CLI, Packages, Editors & Cross-Targets

## CLI Commands (`kode 0.3.19`)

| Command | Purpose |
|---|---|
| `kode run <file.kode> [-- args]` | Compile and execute |
| `kode build <file.kode> [-o out]` | Compile native executable |
| `kode check <file.kode>` | Typecheck only (incremental; sub-ms clean fast-path) |
| `kode test [file-or-folder]` | Run `test "..." { ... }` blocks (`--failed`, `--last`, `--slowest`, `--list`, `--seed`, `--replay`, `--deterministic-tasks`) |
| `kode cache [status\|prune]` | Inspect or prune the incremental cache (`--max-gb`, `--dry-run`) |
| `kode show <name> [path]` | Show definition + doc comments (`--callers` lists call sites) |
| `kode lint [path] [--dead]` | Report unused private definitions (`--strict`, `--format=json`) |
| `kode fmt <paths>...` | Format source (`--check` exits 1 if unformatted) |
| `kode explain <CODE>` | Explain error/warning code (e.g. `E0201`) |
| `kode doctor` | Check compiler, backend, linker, ABI, and package config |
| `kode lsp` | Language server on stdio (go-to-def, refs, rename, quick-fixes) |
| `kode doc <folder> [-o dir]` | Generate HTML docs for `pub` declarations |
| `kode completions <shell>` | `bash`, `zsh`, `fish`, or `powershell` |
| `kode tokens\|ast\|mir <file.kode>` | Dump compiler IR/syntax stages (`--format=json` on tokens/ast) |

### Essential Flags

- `--format=json`: Machine-readable diagnostics on stdout (`severity`, `code`, `message`, `file`, `line`, `column`, `end_column`, `help`).
- `--strict`: Treat warnings (`W0xxx`) as errors.
- `--release`: Strip symbols from output binary.
- `-g` / `--debug-info`: Emit DWARF line tables + runtime backtraces (keeps optimizations).
- `--debug`: Skip MIR optimization + emit line tables (supports both Apple `ld64` and `ld64.lld` on macOS).
- `--opt=none`: Disable MIR and `clang` optimizations (for benchmarking).
- `--no-cache`: Disable incremental check/build/test caches (`KODE_INCREMENTAL_CACHE=off`).
- `--self-profile`: Print per-stage compiler timing breakdown on `check`, `build`, `run`, `test`.
- `--link-lib <name>`, `--link-search <dir>`: Link C libraries for `extern fn`.

## Packages (`kode.toml` & `kode.lock`)

```toml
[package]
name = "shop"
version = "0.1.0"
root = "src"
kode = "0.3"

[dependencies]
utils = { path = "../utils" }
shared = { git = "https://example.com/shared.git", rev = "<40-hex-commit>" }
```

- `kode init [name]` / `kode new <name>`: Initialize a package.
- Bare imports (`import "models/user"`) resolve under `root` (`src/models/user.kode`).
- Relative imports (`import "./util"`, `from "./util" import add`) resolve relative to the current file.
- `pub` gates `from "..." import ...` and `import "..." as alias` qualified access.
- Dependency management:
  - `kode add <name> --path <folder>`
  - `kode add <name> --git <url> --rev <full-commit-sha>` (branches/tags rejected)
  - `kode add <name> --registry <url> --version <ver>`
  - `kode remove <name>`
  - `kode install` (writes `kode.lock`; `--check` verifies lockfile is up to date)

## Cross-Compilation & WebAssembly

- `kode target list`: Lists `macos-aarch64`, `macos-x86_64`, `linux-x86_64`, `linux-aarch64`, `linux-x86_64-musl`, `linux-aarch64-musl`, `windows-x86_64`, `wasm32-wasi`.
- Static Linux ELFs: `--target linux-x86_64-musl` or `linux-aarch64-musl` (shipped musl packs).
- `wasm32-wasi` (preview): `kode build --target wasm32-wasi prog.kode -o prog.wasm` (needs `clang` + `wasm-ld` or `rust-lld`; scalar printing and checked `int` arithmetic only).

