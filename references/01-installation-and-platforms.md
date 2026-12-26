# 01. Installation & Platforms

Authoritative sources:
- Repository: https://github.com/ecocee/Kode
- Website: https://kode.ecocee.in
- Agent setup guide: https://kode.ecocee.in/setup.md

## 1. Check What Is Installed

```sh
kode --version
kode doctor
```

`kode doctor` verifies the compiler, target, LLVM backend (`clang` or bundled `kode-codegen`), linker driver (`cc` / `ld64.lld` / `gcc`), runtime archive + ABI, and package state, and compiles a test program. Always run `kode doctor` first if builds fail.

## 2. Install Released Binaries (Recommended)

Always download release artifacts or installer scripts first, inspect them, and verify checksums (`SHA256SUMS.txt`) before executing.

### macOS or Linux

Download and inspect `setup.sh` (installs `kode`, plus `clang` / C linker if missing, and runs `kode doctor`) or `install.sh` (compiler only):

```sh
curl -fsSLO https://kode.ecocee.in/setup.sh
sh setup.sh
```

Or install directly from a checksum-verified release archive (`SHA256SUMS.txt` is published on every GitHub Release):

```sh
curl -fsSLO https://github.com/ecocee/Kode/releases/download/v0.3.17/kode-v0.3.17-macos-arm64.tar.gz
curl -fsSLO https://github.com/ecocee/Kode/releases/download/v0.3.17/SHA256SUMS.txt
shasum -a 256 -c SHA256SUMS.txt --ignore-missing
curl -fsSLO https://kode.ecocee.in/install.sh
sh install.sh --from ./kode-v0.3.17-macos-arm64.tar.gz --sums ./SHA256SUMS.txt
```

Supported `install.sh` flags: `--version <version>`, `--update`, `--uninstall`, `--from <archive>`, `--dry-run`, `--sums <file>`, `--prefix <dir>`, `--bin-dir <dir>`, `--print-platform`.

### Windows (Preview, PowerShell)

Download and inspect `setup.ps1` (installs `kode`, offers LLVM + MinGW-w64 via `winget`, runs `kode doctor`) or `install.ps1` (compiler only):

```powershell
Invoke-WebRequest -Uri https://kode.ecocee.in/setup.ps1 -OutFile setup.ps1
.\setup.ps1
```

Matches `-Version`, `-Update`, `-Uninstall`, `-InstallDir`, `-BinDir`, `-NoPath`, `-From`, `-Sums`, `-DryRun`.
GUI installer `Kode-Setup.exe` is also published on GitHub Releases with `SHA256SUMS.txt`.

### Self-Update

```sh
kode self-update            # check for newer release
kode self-update --apply    # install newer release
```

## 3. Build from Source (Only When Needed)

Requires **Rust 1.91+** (stable) and **clang 15+** (plus `cc`/Xcode CLT on macOS, `gcc` on Linux, or MinGW-w64 `gcc` on Windows):

```sh
git clone https://github.com/ecocee/Kode.git
cd Kode
cargo build --release -p kode-cli
./target/release/kode --version
./target/release/kode doctor
```

Environment overrides for source checkouts:
- `KODE_CLANG` / `CLANG`: override `clang` path
- `KODE_CC` / `CC`: override C linker driver
- `KODE_WASM_LD`: override `wasm-ld` / `rust-lld` for `--target wasm32-wasi`

## 4. Supported Platforms & Cross-Targets

| Platform | Status | Notes |
|---|---|---|
| macOS 14+ (arm64) | Supported | Native; `-g` backtraces via `.dSYM` + `atos` |
| Linux glibc (arm64, x86-64) | Supported | Native; `-g` backtraces via `addr2line` |
| Windows (x86-64) | Preview | MinGW-w64 + LLD (`clang` + `gcc`); MSVC unsupported |
| `wasm32-wasi` | Preview | Scalar printing + checked `int` arithmetic only (ADR 0064) |
| `linux-{x86_64,aarch64}-musl` | Cross-target | Shipped static musl runtime packs |

Cross-targets known by `kode target list`: `macos-aarch64`, `macos-x86_64`, `linux-x86_64`, `linux-aarch64`, `linux-x86_64-musl`, `linux-aarch64-musl`, `windows-x86_64`, `wasm32-wasi`. Manage packs with `kode target add <name> --path <dir>` and `kode target remove <name>`.

