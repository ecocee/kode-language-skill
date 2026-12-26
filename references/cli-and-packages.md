# CLI, Packages, Testing & Debugging

## Core CLI Commands (`kode 0.3.17`)

| Command | Purpose |
|---|---|
| `kode run <file.kode> [-- args]` | Compile and run |
| `kode build <file.kode> [-o out]` | Compile native binary |
| `kode check <file.kode>` | Typecheck only (fast) |
| `kode test [file-or-folder]` | Run `test "..." { ... }` blocks (default: `.`) |
| `kode fmt <paths>...` | Format source (`--check` exits 1 if unformatted) |
| `kode explain <CODE>` | Explain diagnostic code (e.g., `kode explain E0201`) |
| `kode doctor` | Verify compiler, target, backend, linker, ABI, packages |
| `kode lsp` | Language server on stdio |
| `kode doc <folder> [-o dir]` | Generate HTML docs for `pub` items |
| `kode tokens\|ast\|mir <file.kode>` | Inspect compiler stages |

### Key Flags

- `--format=json`: Emit structured JSON diagnostics on stdout (`severity`, `code`, `message`, `file`, `line`, `column`, `end_column`, `help`).
- `--strict`: Treat warnings as errors.
- `--release`: Strip symbols from the output binary.
- `-g` / `--debug-info`: Emit DWARF line tables and runtime backtraces (keeps optimizations).
- `--debug`: Skip MIR optimization and emit line tables.
- `--opt=none`: Disable MIR and clang optimizations (for measurements).
- `--target <name>`: Cross-compile (`kode target list`, `kode target add <dir>`, `kode target remove <name>`).
- `--link-lib <name>`, `--link-search <dir>`: Link C libraries for `extern fn`.

## Packages (`kode.toml` & `kode.lock`)

Create a package with `kode init [name]` or `kode new <name>`:

```toml
[package]
name = "myapp"
version = "0.1.0"
root = "src"
kode = "0.3"

[dependencies]
utils = { path = "../utils" }
shared = { git = "https://example.com/shared.git", rev = "<40-hex-commit>" }
```

- Bare imports (`import "models/user"`) resolve relative to `root` (`src/models/user.kode`).
- Relative imports (`import "./util"`, `from "./util" import add`) resolve relative to the current file.
- `import "utils/helper"` resolves inside dependency `utils`.
- Manage dependencies:
  - `kode add <name> --path <folder>`
  - `kode add <name> --git <url> --rev <commit>` (full commit hash required; branches/tags rejected)
  - `kode add <name> --registry <url> --version <version>`
  - `kode remove <name>`
  - `kode install` (writes `kode.lock`; `--check` verifies lockfile is current)

## Testing & Leak Checking

```kode
test "math works" {
    assert(1 + 1 == 2)
}
```

- Run `kode test file.kode` or `kode test .`.
- Bare `kode test` discovers files containing `test` blocks.
- Check reference-counting balance with `KODE_LEAK_CHECK=1 kode run file.kode` (exits `3` if live heap objects remain at program exit).

## Cross-Compilation & WebAssembly

- List targets: `kode target list` (`macos-aarch64`, `macos-x86_64`, `linux-x86_64`, `linux-aarch64`, `linux-x86_64-musl`, `linux-aarch64-musl`, `windows-x86_64`, `wasm32-wasi`).
- Static musl binaries: shipped `linux-x86_64-musl` and `linux-aarch64-musl` runtime packs build self-contained static ELFs.
- WASI preview 1 (`--target wasm32-wasi`): needs `clang` + `wasm-ld` (or `rust-lld`). Currently supports scalar printing and checked `int` arithmetic only; collections, float printing, I/O, and C FFI are rejected at codegen.
