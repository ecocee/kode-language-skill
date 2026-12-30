# 05. Collections, Strings & Byte Buffers

## Strings (`string`)

- UTF-8 strings; `"hi ${x}"` interpolates expressions.
- `len(s)` counts Unicode characters; `s.size()` counts bytes.
- Methods:
  - `s.is_empty()`
  - `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)`, `s.find(t)` (`-1` if missing), `s.count(sub)`
  - `s.upper()`, `s.lower()`, `s.trim()`, `s.replace(a, b)`, `s.repeat(n)`
  - `s.split(sep)`, `s.lines()` (strips trailing `\r`)
  - `s.char_at(i)` (1-char string; error if out of range), `s.byte_at(i)`, `s.slice(a, b)` (byte range; error if not a char boundary)
  - `s.to_int()`, `s.to_float()` (raise catchable error if invalid)
- Free helper: `chr(n)` (`0 <= n <= 1114111`, non-surrogate).

## `StringBuilder` & `bytes(n)`

```kode
sb = StringBuilder()
for i in 0..5 {
    sb.push("${i},")
}
text = sb.build()                      // builder remains usable

buf = bytes(4)                         // 4 zero bytes
buf.set(0, 65)
print(buf.size(), buf.get(0))
```

- Always use `StringBuilder()` in loops instead of `s = s + part` to avoid quadratic copying.
- Neither `StringBuilder` nor `bytes` is printable (`E0203`). `bytes` indices and values (`0..=255`) are bounds-checked.

## Lists (`[T]`)

```kode
xs: [int] = []                         // empty list requires type annotation
xs = [3, 1, 2]
xs.add(4)
xs.sort()                              // [int], [float], [string], [bool]
xs.sort(|a: int, b: int| b - a)        // custom comparator (< 0 puts a first, stable, any [T])

part = xs[1..3]                        // copy; bounds are clamped
head = xs[..2]
tail = xs[2..]
inc = xs[0..=2]

doubled = xs.map(|x: int| x * 2)
evens = xs.filter(|x: int| x % 2 == 0)
```

- List methods: `len(xs)` / `xs.len()`, `add(v)`, `pop()`, `clear()`, `reverse()`, `contains(v)`, `index_of(v)` (`-1` if missing), `insert(i, v)`, `remove_at(i)`, `first()`, `last()`, `sort()`, `sort(cmp)`, `map(f)`, `filter(f)`, `words.join(sep)` (for `[string]`).
- Lists are reference-counted: `b = a` shares the same list; slices (`xs[a..b]`) produce a new copy.

## Maps (`{string: V}`)

```kode
empty: {string: int} = {}              // empty map requires type annotation
ages = {"asha": 30, "ravi": 25}
ages["meera"] = 28
ages.remove("ravi")
vals = ages.values()                   // [V] in insertion order
for k, v in ages {
    print(k, v)                        // insertion order
}
```

- **Keys are always `string`** (ADR 0014). Map values support `int?`, `float?`, and `bool?` optional scalars (ADR 0074); integer keys are not supported.
- `print(xs)` and `"${xs}"` format lists and maps cleanly (`[1, 2]`, `{"a": 1}`).

