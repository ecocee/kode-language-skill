# Kode Language Agent Skill

[![skills.sh](https://skills.sh/b/ecocee/kode-language-skill)](https://skills.sh/ecocee/kode-language-skill)

Official [Agent Skills](https://agentskills.io) package for the **Kode** programming language (`kode 0.3.19`, language `0.3`, runtime ABI `0006`).

Gives AI coding agents (Claude Code, Codex, Cursor, Gemini CLI, OpenCode, and any `skills`-compatible client) complete, compiler-verified documentation for Kode syntax, types, memory management, concurrency, web/HTTP/PostgreSQL, CLI workflows, packaging, and known limitations.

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

## Updating

Update the installed skill from GitHub:

```sh
npx skills check
npx skills update
```

Update the Kode compiler itself (when requested):

```sh
kode self-update
```

## Structure

- [`SKILL.md`](SKILL.md) — Concise Agent Skills entry point and progressive-disclosure index.
- [`references/`](references/) — 12 focused chapters covering installation, syntax/types, functions/generics/FFI, classes/enums/interfaces, collections/strings, optionals/errors, memory/performance, concurrency/channels, stdlib/`std/*`, web/HTTP/TLS/PostgreSQL, CLI/packages/`wasm32-wasi`, and limitations/idioms.
- [`examples/`](examples/) — Verified, runnable Kode programs (including `Router` API and a `kode.toml` package).
- [`scripts/kode_verify.py`](scripts/kode_verify.py) — Python verification helper for agents (`fmt --check`, `check --format=json`, `test`, `KODE_LEAK_CHECK=1`).
- [`tests/validate.sh`](tests/validate.sh) — Automated metadata, link, and compiler verification suite.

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
