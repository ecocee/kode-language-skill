# Kode Language Agent Skill

Official [Agent Skills](https://agentskills.io) package for the **Kode** programming language (`kode 0.3.17`, language `0.3`, runtime ABI `0006`).

Gives AI coding agents (Claude Code, Codex, Cursor, Gemini CLI, OpenCode, and any `skills`-compatible client) accurate knowledge of Kode syntax, types, memory management, concurrency, standard library, CLI workflows, packaging, and known limitations.

## Install

Using the [skills CLI](https://skills.sh/):

```sh
npx skills add ecocee/kode-language-skill
```

Install globally for all supported agents:

```sh
npx skills add ecocee/kode-language-skill -g --all
```

Install from a local clone:

```sh
npx skills add ./kode-language-skill
```

## Structure

- [`SKILL.md`](SKILL.md) — Core instructions, quick reference, and progressive-disclosure index.
- [`references/installation.md`](references/installation.md) — Checking, installing released binaries, building from source, and `kode doctor`.
- [`references/language-guide.md`](references/language-guide.md) — Types, `const fn`, classes, enums, interfaces, optionals, errors, and RC/`weak` memory.
- [`references/stdlib-and-concurrency.md`](references/stdlib-and-concurrency.md) — Standard library, `json`/`http`/`fs`/`pg`/`math`/`time`, `spawn`/`Channel<T>`, and `extern fn`.
- [`references/cli-and-packages.md`](references/cli-and-packages.md) — CLI commands, `--format=json`, `kode.toml`, `kode.lock`, testing, debugging, and targets (`wasm32-wasi`, musl).
- [`references/limitations-and-idioms.md`](references/limitations-and-idioms.md) — Honest unsupported features, hard limits, and idiomatic Kode patterns.
- [`examples/`](examples/) — Verified, runnable Kode programs and a sample `kode.toml` package.
- [`tests/validate.sh`](tests/validate.sh) — Automated metadata, link, and compiler verification script.

## Verification

Run the validation suite with `kode` on `PATH` (or `KODE=/path/to/kode`):

```sh
./tests/validate.sh
```

## Links

- Kode repository: https://github.com/ecocee/Kode
- Kode website: https://kode.ecocee.in
- Agent setup guide: https://kode.ecocee.in/setup.md

## License

Apache-2.0 — see [LICENSE](LICENSE).
