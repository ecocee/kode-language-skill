# Kode Language Guide

## Lexical & Program Entry

- Comments: `// line` and `/// doc` (for `kode doc`). Statements are separated by newlines (no semicolons).
- Nesting limit: expressions and blocks nest at most **128 levels** (`E0118`); avoid 129+ chained `+` operations on one line.
- Entry point: top-level statements in the entry file execute in order. Modules imported by another file cannot contain top-level statements (`E0403`).

## Variables, Constants & Types

```kode
n = 42                      // int (64-bit signed)
f = 3.5                     // float (64-bit IEEE-754)
ok = true                   // bool
s = "count=${n}"            // string (UTF-8, ${expr} interpolation)
explicit: int = 0           // explicit type annotation
mask = 0xff                 // 0b1010, 0o755, 0xff
const MAX_ITEMS = 100       // compile-time constant
```

- Core types: `int`, `float`, `bool`, `string`, `bytes`, `[T]`, `{string: T}`, classes, enums, interfaces, `Task<T>`, `Channel<T>`, `fn(T) -> R`, `T?`.
- No implicit numeric conversions: use `int(x)`, `float(x)`, `string(x)`.
- `int` arithmetic (`+`, `-`, `*`, unary `-`) **traps on overflow** (`E0315` at compile time if constant, runtime abort otherwise). Use `wrapping_add/sub/mul/neg`, `saturating_add/sub/mul`, `checked_add/sub/mul` when overflow behavior must be explicit.

## Functions, `const fn`, Closures & Generics

```kode
fn add(a: int, b: int) -> int {
    return a + b
}

fn double(n: int) -> int => n * 2      // single-expression body

const fn square(x: int) -> int {       // evaluated at compile time
    return x * x
}

fn apply(f: fn(int) -> int, x: int) -> int => f(x)
print(apply(|n: int| n + 1, 10))       // closure (explicit param type required)
```

- Functions are top-level only (can be called before their textual definition).
- Value-returning functions **must** declare `-> Type`; all paths must `return` (`E0305`).
- Named arguments: `greet(name: "Asha")` (positional arguments first).
- Closures (`|x: int| expr`) take a single expression body, require explicit parameter types (`E0241`), and capture visible variables **by value**. Inside a class method, copy `this` fields into a local before capturing (`E0242`). Optional scalars (`int?`, `float?`, `bool?`) cannot be captured (`E0219`).
- Generics: `fn first<T>(xs: [T]) -> T { return xs[0] }`. Type arguments are inferred at calls (`first([1, 2])`); explicit `first::<int>(...)` and generic constraints are not supported yet.

## Control Flow

- `if cond { ... } else if cond2 { ... } else { ... }`
- `while cond { ... }` (`break`, `continue`)
- `for i in 0..10 { ... }` (exclusive) and `for i in 0..=10 { ... }` (inclusive)
- `for x in xs { ... }`, `for i, x in xs { ... }`
- `for k, v in map { ... }` (insertion order)
- `match value { Pattern => expr, _ => fallback }` (must be exhaustive, `E0224`)

## Classes, Enums & Interfaces

```kode
interface Describable {
    fn describe() -> string
}

enum Status {
    Ok
    Err(code: int, msg: string)
}

class User implements Describable {
    name: string
    age: int = 0
    weak parent: User? = none

    fn describe() -> string => "${name} (${age})"
}

u = User(name: "Asha", age: 30)
```

- Classes are reference-counted heap objects (`v = u` aliases the same object).
- Construct with `ClassName(field: val, ...)` or positional arguments.
- No class inheritance — use `interface` and composition.
- Enums support unit variants and payload variants (`match` / `is`).

## Optionals & Error Handling

```kode
score: int? = none
score = 10
print(score ?? 0, score!)
if score != none {
    print(score + 1)        // flow-narrowed to int
}
```

- `?.` safely accesses a field on an optional object.
- `T!` unwraps or aborts at runtime if `none` (not catchable).
- Flow narrowing applies inside `if x != none`, `while x != none`, and after `if x == none { return }` or `throw`. Assignment ends narrowing.
- Recoverable errors:
  - `throw "message"` or `throw Error(message: "bad", code: 1)`
  - Expression form: `val = parse(s) catch e { -1 }`
  - Block form: `try { ... } catch err { ... } finally { ... }`
  - `finally` always runs (including on `return`/`break`/`continue`/rethrow) and cannot swallow errors.
  - `assert(cond)` throws `Error` when false.

## Memory Management

- All strings, lists, maps, closures, and class instances use **atomic reference counting**.
- Use `weak` on back-reference class fields (`weak parent: Node? = none`) to break cycles.
- `KODE_LEAK_CHECK=1` counts live objects at exit and exits with code `3` if any leak.
- Optional opt-in cycle collector: `KODE_CYCLE_COLLECT=1` (off by default, trial deletion at exit).
