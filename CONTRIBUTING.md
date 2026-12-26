# Contributing to `kode-language-skill`

This repository maintains the official Agent Skill for the [Kode programming language](https://github.com/ecocee/Kode).

## Rules for changes

1. **Compiler is the source of truth.** Never document syntax, CLI flags, standard library functions, or platform capabilities that are not verified against the current `kode` compiler and [official documentation](https://github.com/ecocee/Kode/tree/main/docs).
2. **Test every example.** Every `.kode` file in `examples/` must compile and pass `kode check`, `kode run`, or `kode test` with the documented Kode version.
3. **Keep `SKILL.md` concise.** Put detailed tables and edge cases in `references/` so agents load only what they need via progressive disclosure.
4. **Run validation before committing:**

```sh
./tests/validate.sh
```

5. **Sign off commits:** Use `git commit -s` (DCO).

