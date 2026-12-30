# 04. Classes, Enums & Interfaces

## Classes

```kode
class User {
    name: string
    age: int = 0
    weak parent: User? = none

    fn greet() -> string => "hi ${name}"
}

u = User(name: "Asha", age: 30)        // named or positional arguments
print(u.greet())
```

- Classes are **reference-counted heap objects**: `v = u` aliases the same object.
- No `new` keyword and no `{ ... }` struct literals; construct with `ClassName(...)`.
- No class inheritance (`extends` does not exist). Use **interfaces** and **composition**.
- Fields may have default values (`age: int = 0`).
- Generic classes and generic methods are supported (ADR 0040): `class Box<T> { value: T }`.
- Mark parent/back-reference fields `weak` to prevent reference-counting leaks.

## Interfaces

```kode
interface Printable {
    fn format() -> string
}

class Point implements Printable {
    x: int
    y: int

    fn format() -> string => "(${x}, ${y})"
}

fn show(p: Printable) {
    print(p.format())
}
```

- A class declares conformance with `implements InterfaceName`.
- Generic interfaces are not supported yet.

## Enums & `match`

```kode
enum Result {
    Ok(value: int)
    Err(message: string)
}

r = Result.Ok(value: 42)

match r {
    Result.Ok(v) => print("ok:", v)
    Result.Err(msg) => print("err:", msg)
}
```

- Unit enum variants print as written (`Color.Green` in `print(c)` and `"${c}"`).
- Payload variants work with `match` and `is` (ADR 0039).
- `match` must be exhaustive across all variants or end with `_ => ...` (`E0224`).

