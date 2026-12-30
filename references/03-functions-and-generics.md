# 03. Functions, Closures, Generics & C FFI

## Function Declarations

```kode
fn add(a: int, b: int) -> int {
    return a + b
}

fn double(n: int) -> int => n * 2      // single-expression body

fn greet(name: string, prefix: string = "hi") {
    print(prefix, name)
}

greet(name: "Asha")                    // named arguments (positional first)
```

- Functions are top-level only and may be called before their textual definition.
- Parameter types are required. **Value-returning functions must declare `-> Type`** (ADR 0007).
- Every path of a value-returning function must `return` (`E0305`).
- Built-ins (`print`, `len`, `int`, `float`, `string`, `assert`, etc.) cannot be redefined (`E0302`).

## Function Values & Closures

```kode
fn apply(f: fn(int) -> int, n: int) -> int => f(n)

f = double
print(f(21))                           // 42
print(apply(|x: int| x * x, 7))        // 49
```

- Function type syntax: `fn(A, B) -> R` or `fn()` for unit return.
- Closures `|x: int| expr` have a single-expression body and **must annotate parameter types** (`E0241`).
- Captures are **by value** from the enclosing scope at closure creation.
- Restrictions:
  - Inside a method, `this` fields are not directly visible inside a closure (`E0242`); copy the field into a local variable first.
  - Optional scalars (`int?`, `float?`, `bool?`) can be captured by value (ADR 0072).
  - Call a function value by variable name (`f(1)`), not directly on a call expression (`make()(1)`).
  - Function values are not printable (`E0203`).

## Generic Functions (Monomorphized)

```kode
fn first<T>(xs: [T]) -> T => xs[0]
fn apply_all<T, U>(xs: [T], f: fn(T) -> U) -> [U] => xs.map(f)
```

- Type arguments are inferred from call arguments (`first([1, 2])`); explicit `first::<int>(...)` and generic constraints are not supported yet.
- Every type parameter must appear in at least one parameter type (`E0250`), and generic functions cannot be stored as uninstantiated function values (`f = first` is `E0251`).
- Compiled via monomorphization (ADR 0030): zero runtime dispatch overhead.

## C FFI (`extern fn`)

```kode
extern fn llabs(x: int) -> int
print(llabs(-5))
```

- Declares an external C symbol with no body (`extern` is a keyword only before `fn`).
- Supported types: `int`, `float`, `bool`, and unit (`->` omitted). Strings, pointers, optionals, collections, and callbacks are rejected (`E0427`).
- Names starting with `kode_` or colliding with existing declarations are `E0428`.
- Link libraries with `--link-lib <name>` and `--link-search <dir>` on `kode run` / `kode build` (`libc` symbols like `llabs` need no flags).
- Unsafe boundary: match the C signature exactly; Kode reference counting does not apply inside C.

