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

## 2. Install Released Binaries (Checksum-Verified)

Download release archives and `SHA256SUMS.txt` directly from GitHub Releases (`https://github.com/ecocee/Kode/releases`) and verify checksums before extracting or running:

### macOS or Linux

```sh
curl -fsSLO https://github.com/ecocee/Kode/releases/download/v0.3.19/kode-v0.3.19-macos-arm64.tar.gz
curl -fsSLO https://github.com/ecocee/Kode/releases/download/v0.3.19/SHA256SUMS.txt
shasum -a 256 -c SHA256SUMS.txt --ignore-missing
tar -xzf kode-v0.3.19-macos-arm64.tar.gz
```

Linux `.deb` packages and the Windows `Kode-Setup.exe` installer are also published on GitHub Releases alongside `SHA256SUMS.txt`. Checksum verification (`certutil -hashfile Kode-Setup.exe SHA256` on Windows, `sha256sum -c SHA256SUMS.txt --ignore-missing` on Linux) should always pass before installation.

### Checking for Updates

```sh
kode self-update            # check for newer release (read-only; only run --apply when explicitly requested by the user)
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
| Windows (x86-64) | Supported | MinGW-w64 + LLD (`clang` + `gcc`); MSVC unsupported |
| `wasm32-wasi` | Preview | Scalar printing + checked `int` arithmetic only (ADR 0064) |
| `linux-{x86_64,aarch64}-musl` | Cross-target | Shipped static musl runtime packs |

Cross-targets known by `kode target list`: `macos-aarch64`, `macos-x86_64`, `linux-x86_64`, `linux-aarch64`, `linux-x86_64-musl`, `linux-aarch64-musl`, `windows-x86_64`, `wasm32-wasi`. Manage packs with `kode target add <name> --path <dir>` and `kode target remove <name>`.

