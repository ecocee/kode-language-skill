# 02. Syntax, Types & Constants

## Lexical Rules & Program Entry

- Comments: `// line comment`, `/// doc comment` (used by `kode doc`).
- Statements are separated by **newlines** (no semicolons).
- **Entry point:** Top-level statements in the entry `.kode` file execute in order. Defining `fn main()` does **not** run it unless `main()` is called at the top level. Imported modules cannot contain top-level statements (`E0403`).
- **Nesting limit:** Expressions and blocks nest at most **128 levels** (`E0118`). A chain of 129+ `+` operations on one line exceeds this limit; build large text with `StringBuilder()`.

## Variables, Constants & Type Inference

```kode
n = 42                      // int (64-bit signed)
f = 3.5                     // float (64-bit IEEE-754)
ok = true                   // bool
s = "hello ${n}"            // string (UTF-8, ${expr} interpolation)
explicit: int = 0           // explicit annotation (written once)
mask = 0xff                 // bases: 0b1010, 0o755, 0xff
const MAX_ITEMS = 100       // compile-time constant
```

- All types: `int`, `float`, `bool`, `string`, `bytes`, `[T]`, `{string: T}`, classes, enums, interfaces, `Task<T>`, `Channel<T>`, `fn(T) -> R`, `T?`.
- **No implicit conversions:** `int` and `float` never coerce automatically. Use `int(x)`, `float(x)`, `string(x)`.

## Operators & Checked Arithmetic

- **Logical operators are words:** `and`, `or`, `not`. (`&&`, `||`, `!` are not logical operators: `|| 0` is a closure, `&` and `|` are bitwise, `x!` unwraps an optional.)
- **Bitwise operators:** `&`, `|`, `^`, `<<`, `>>`.
- **Integer overflow:** `+`, `-`, `*`, and unary `-` on `int` **trap on overflow** (`E0315` at compile time if constant, runtime abort otherwise).
- **Explicit overflow alternatives:**
  - `wrapping_add(a, b)`, `wrapping_sub(a, b)`, `wrapping_mul(a, b)`, `wrapping_neg(a)`
  - `saturating_add(a, b)`, `saturating_sub(a, b)`, `saturating_mul(a, b)`, `saturating_neg(a)`
  - `checked_add(a, b)`, `checked_sub(a, b)`, `checked_mul(a, b)`, `checked_neg(a)` -> `int?` (`none` on overflow)

## Compile-Time Functions (`const fn`)

```kode
const fn square(x: int) -> int {
    return x * x
}

const SIZE = square(8)
```

- A `const fn` takes scalar parameters and returns a scalar.
- Its body may use scalars, `if`, `while`, `return`, local assignment, and calls to other `const fn`s (`E0424` for I/O or heap operations; `E0315` on constant overflow; `E0425` on division by zero or step limit).

## Control Flow

```kode
if x > 10 {
    print("big")
} else if x > 0 {
    print("pos")
} else {
    print("non-pos")
}

for i in 0..5 { print(i) }          // 0, 1, 2, 3, 4
for i in 0..=5 { print(i) }         // 0..5 inclusive
for x in xs { print(x) }
for i, x in xs { print(i, x) }
for k, v in m { print(k, v) }       // insertion order

while cond {
    if skip { continue }
    if stop { break }
}
```

