# Installing & Verifying Kode

Authoritative sources:
- Repository: https://github.com/ecocee/Kode
- Website: https://kode.ecocee.in
- Agent setup page: https://kode.ecocee.in/setup.md

## 1. Check Current Installation

```sh
kode --version
kode doctor
```

`kode doctor` verifies the compiler, target, LLVM backend (`clang` or bundled `kode-codegen`), linker driver (`cc`/`ld64.lld`/`gcc`), runtime archive + ABI, and package state, and compiles a test program. Always run `kode doctor` first if builds fail.

## 2. Install Released Binaries (Recommended)

Do not require Rust or a C toolchain upfront when using the full setup scripts.

### macOS or Linux

Full setup (installs `kode`, plus `clang`/C linker if missing, and runs `kode doctor`):

```sh
curl -fsSL https://kode.ecocee.in/setup.sh | sh
```

Compiler only (when `clang` and a C linker are already installed):

```sh
curl -fsSL https://kode.ecocee.in/install.sh | sh
```

Pin a specific release or pass options:

```sh
curl -fsSL https://kode.ecocee.in/install.sh | sh -s -- --version 0.3.17
```

Supported `install.sh` flags: `--version <version>`, `--update`, `--uninstall`, `--from <archive>`, `--dry-run`, `--sums <file>`, `--prefix <dir>`, `--bin-dir <dir>`, `--print-platform`.

### Windows (Preview, PowerShell)

Full setup (installs `kode`, offers LLVM + MinGW-w64 via `winget`, runs `kode doctor`):

```powershell
irm https://kode.ecocee.in/setup.ps1 | iex
```

Compiler only:

```powershell
& ([scriptblock]::Create((irm https://kode.ecocee.in/install.ps1)))
```

Matches `-Version`, `-Update`, `-Uninstall`, `-InstallDir`, `-BinDir`, `-NoPath`, `-From`, `-Sums`, `-DryRun`.
GUI installer `Kode-Setup.exe` is also published on GitHub Releases.

### Self-Update & Uninstall

```sh
kode self-update            # check for newer release
kode self-update --apply    # install newer release
```

## 3. Build from Source (Only When Needed)

Source builds require **Rust 1.91+** (stable) and **clang 15+** (plus `cc`/Xcode CLT on macOS, `gcc` on Linux, or MinGW-w64 `gcc` on Windows).

```sh
git clone https://github.com/ecocee/Kode.git
cd Kode
cargo build --release -p kode-cli
./target/release/kode --version
./target/release/kode doctor
```

Compiler binary paths in a source checkout:
- Release: `./target/release/kode`
- Debug: `./target/debug/kode`

Environment overrides for source checkouts:
- `KODE_CLANG` / `CLANG`: override `clang` path
- `KODE_CC` / `CC`: override C linker driver
- `KODE_WASM_LD`: override `wasm-ld` / `rust-lld` for `--target wasm32-wasi`

## 4. Verify with a Program

```sh
printf 'print("hello, kode")\n' > hello.kode
kode run hello.kode
kode check hello.kode --format=json
kode build --release hello.kode -o hello
./hello
```

## 5. Platform Support Summary

| Platform | Status | Notes |
|---|---|---|
| macOS 14+ (arm64) | Supported | Native; `-g` backtraces via `.dSYM` + `atos` |
| Linux glibc (arm64, x86-64) | Supported | Native; `-g` backtraces via `addr2line` |
| Windows (x86-64) | Preview | MinGW-w64 + LLD (`clang` + `gcc`); MSVC unsupported |
| `wasm32-wasi` | Preview | Scalar printing + checked `int` arithmetic only (ADR 0064) |
| `linux-{x86_64,aarch64}-musl` | Cross-target | Shipped static musl runtime packs |
