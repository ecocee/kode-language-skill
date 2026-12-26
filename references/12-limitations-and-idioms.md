# 12. Limitations, Idioms & Common Agent Pitfalls

## Verified Unsupported Features & Limits

Never emit code assuming these exist:

1. **No fixed-width integer/float types:** Only 64-bit `int` and `float` (`u8`, `i32`, `f64` are `E0303`). Use `bytes(n)` for byte buffers.
2. **No non-string map keys:** Maps are `{string: V}` only (ADR 0014).
3. **No optional scalars in maps:** `{string: int?}` is `E0219` (use `[int?]` or a wrapper class).
4. **No explicit generic type args or constraints:** `first::<int>(xs)` and generic interfaces are not supported yet; type parameters are inferred from call arguments.
5. **No class inheritance:** Use `interface` + composition (`implements`).
6. **No multi-statement closures or implicit closure param types:** Always write `|x: int| expr`; copy `this` fields to locals before capturing (`E0242`); cannot capture `int?`/`float?`/`bool?` (`E0219`).
7. **No non-sendable types in `spawn` / `Channel<T>`:** Only `int`, `float`, `bool`, `string`, `Channel<T>` can cross tasks (`E0230`, `E0243`). No bounded channels (`channel(16)`) or `shared` classes yet.
8. **No top-level statements in imported modules (`E0403`):** Only the entry file runs top-level code.
9. **128-level nesting limit (`E0118`):** Avoid huge chained `+` expressions on one line.
10. **Logical keywords:** Use `and`, `or`, `not` (never `&&`, `||`, `!`).

## Common Mistakes AI Agents Make (And How to Avoid Them)

| Mistake | Fix in Kode |
|---|---|
| Writing `fn main() { ... }` and expecting it to run automatically | Put entry calls at top level, or call `main()` at the bottom of the entry file |
| Using `struct { ... }` or `new User(...)` | Construct classes with `User(name: "Asha")` |
| Using `&&` / `||` / `!x` | Write `and`, `or`, `not` |
| Writing `xs = []` without a type | Write `xs: [int] = []` (and `m: {string: int} = {}`, `ch: Channel<int> = channel()`) |
| Concatenating strings in a loop with `+` | Use `sb = StringBuilder()`, `sb.push(s)`, `sb.build()` |
| Creating parent/child cycles with strong fields | Mark back-reference `weak parent: Node? = none` and test with `KODE_LEAK_CHECK=1` |
| Calling `serve_tls` with `.pem` files | Convert cert and key to **DER** format (`openssl ... -outform der`) |
