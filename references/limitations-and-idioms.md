# Limitations & Idiomatic Kode Patterns

## Current Unsupported Features & Hard Limits

Do not invent syntax or workarounds for features the compiler does not have yet:

1. **Numeric widths:** Only 64-bit `int` and 64-bit `float` exist (`u8`, `i32`, `f64` are `E0303`). Use `bytes(n)` for byte buffers.
2. **Map keys:** Maps only allow `string` keys (ADR 0014); integer map keys are not supported.
3. **Optional scalars in maps:** `int?`, `float?`, `bool?` work in locals, fields, params, returns, and `[int?]` lists, **not** as `{string: int?}` map values (`E0219`).
4. **Generics:** Generic functions, classes, and methods infer type arguments from calls. Explicit type arguments (`first::<int>(xs)`, `Box<int>(1)`) and trait/interface constraints are not supported yet.
5. **Classes:** No inheritance (`extends` does not exist); compose classes or implement an `interface`.
6. **Closures:** Single-expression body `|x: T| expr`, explicit parameter types required (`E0241`), cannot capture `this` fields directly (`E0242`), and cannot capture `int?`/`float?`/`bool?` (`E0219`).
7. **Task & channel payloads:** `spawn` and `Channel<T>` only accept `int`, `float`, `bool`, `string`, and `Channel<T>`. No bounded channels (`channel(16)`), no `shared` classes, and every `spawn` uses an OS thread.
8. **Modules:** Imported modules share one program-wide namespace (ADR 0011) and may not contain top-level statements (`E0403`).
9. **Nesting limit:** Expressions and blocks nest at most 128 levels (`E0118`).
10. **Self-hosting:** The `selfhost/` Kode compiler port lexes, parses, typechecks, lowers to MIR, and interprets, but does not yet emit native binaries itself.

## Idiomatic Kode Patterns

- **Avoid quadratic string concatenation:** Use `StringBuilder()` (`sb.push(...)`, `sb.build()`) inside loops instead of `s = s + chunk`.
- **Break reference cycles explicitly:** Mark parent/back-pointer fields `weak` (`weak parent: Node? = none`) and verify with `KODE_LEAK_CHECK=1`.
- **Use `const fn` for compile-time pure scalar tables/math:** `const fn` evaluates at compile time when called with constant scalar arguments.
- **Pass structured data across tasks via JSON:** Serialize with `json.stringify(...)`, send the `string` over `Channel<string>`, and `json.parse(...)` in the receiver.
- **Always type empty collections and channels:** `xs: [int] = []`, `m: {string: int} = {}`, `ch: Channel<int> = channel()`.
- **Use `--format=json` in agent loops:** Parse structured diagnostics from `kode check file.kode --format=json` rather than scraping colored terminal text.
