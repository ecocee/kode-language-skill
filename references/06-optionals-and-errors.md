# 06. Optionals & Error Handling

## Optionals (`T?`)

```kode
class Profile {
    name: string
    bio: string? = none
}

p: Profile? = none
print(p == none)
name = p?.name ?? "guest"              // ?. short-circuits on none; ?? gives default
```

- `T?` works for heap types (`string`, lists, maps, classes) and scalar types (`int?`, `float?`, `bool?`).
- Optional scalars (`int?`, `float?`, `bool?`) are unboxed `(value, present)` pairs in locals, class fields, parameters, returns, `[int?]` lists, closure captures, and `{string: int?}` maps (ADR 0041, ADR 0058, ADR 0072, ADR 0074).
- `debug_assert(cond)` and `debug_assert(cond, msg)` throw in dev/`kode test` builds and are stripped under `--release` (ADR 0075).
- A `T?` cannot be used as `T` directly (`E0220`). Unwrap via:
  - Default: `x ?? fallback`
  - Safe field read: `obj?.field`
  - Force unwrap: `x!` (stops program if `none`; not catchable)
  - Flow narrowing: `if x != none { ... }`, `while x != none { ... }`, or early exit `if x == none { return }` / `throw`. Reassigning `x` ends narrowing.

## Recoverable Errors (`throw`, `catch`, `try`, `finally`)

```kode
fn divide(a: int, b: int) -> int {
    if b == 0 {
        throw Error(message: "division by zero", code: 400)
    }
    return a / b
}

// Expression form
res = divide(10, 0) catch e {
    print("err:", e.message, e.code)
    0
}

// Block form
try {
    print(divide(10, 2))
} catch err {
    print(err.message)
} finally {
    print("always runs")
}
```

- `throw "msg"` is shorthand for `throw Error(message: "msg")`.
- Errors propagate automatically to callers; uncaught errors at top level print `kode: error: ...` and exit `1`.
- Expression `catch e { ... }` must end with a matching value or `return` / `break` / `continue` / `throw` (`E0227`).
- `finally` runs on normal completion, thrown error, rethrow, `return`, `break`, and `continue`, and cannot swallow an error. `try { ... } finally { ... }` without `catch` is valid for cleanup.
- `assert(cond)` throws `Error("assertion failed at line N")` when false.
- Note: out-of-bounds index/key errors, `/` by zero, integer overflow traps, and `!` on `none` abort the program and are not catchable.

