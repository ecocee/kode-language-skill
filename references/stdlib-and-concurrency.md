# Standard Library, Concurrency & C FFI

## Console & Text Building

- `print(...)`, `stderr(...)` — space-separated values followed by a newline.
- `StringBuilder()` — growable buffer (`sb.push(s)`, `sb.build()`). Use in loops instead of `+` to avoid quadratic copying.
- `bytes(n)` — zero-initialized byte buffer (`b.size()`, `b.get(i)`, `b.set(i, v)` for `0..=255`). Not printable.

## Strings

- `len(s)` counts Unicode characters; `s.size()` counts bytes.
- `s.byte_at(i)`, `s.slice(a, b)` (raises error if not on a char boundary), `s.char_at(i)`
- `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)`, `s.find(t)` (`-1` if missing), `s.count(sub)`
- `s.upper()`, `s.lower()`, `s.trim()`, `s.replace(a, b)`, `s.repeat(n)`
- `s.split(sep)`, `s.lines()` (strips trailing `\r`), `s.is_empty()`
- `s.to_int()`, `s.to_float()`, `chr(n)` (raises on invalid input or surrogate)

## Lists `[T]` & Maps `{string: V}`

```kode
xs = [3, 1, 2]
xs.add(4)
xs.sort()                               // [int], [float], [string], [bool]
xs.sort(|a: int, b: int| b - a)         // custom comparator (< 0 puts a first, stable, any [T])
part = xs[1..3]                         // clamped copy
doubled = xs.map(|x: int| x * 2)
evens = xs.filter(|x: int| x % 2 == 0)

m = {"a": 1, "b": 2}
m["c"] = 3
for k, v in m { print(k, v) }           // insertion order
```

- Lists: `len(xs)` / `xs.len()`, `add`, `pop`, `clear`, `reverse`, `contains`, `index_of` (`-1` when missing), `insert(i, v)`, `remove_at(i)`, `first()`, `last()`, `words.join(sep)`.
- Maps: `string` keys only; `m.remove(key)`, `m.values()`, `len(m)`.

## Files, Process, Time & Environment

- `read_file(path)` / `fs.read(path)`, `write_file(path, text)` / `fs.write(path, text)`
- `read_dir(path)` / `fs.read_dir(path)` — sorted `[string]` of entries (one level; non-recursive)
- `is_file(path)`, `is_dir(path)` — `bool` (false for symlinks and missing paths)
- `args()` — CLI args after `--` (`kode run app.kode -- a b`)
- `env(name)` -> `string?`, `exit(code)`
- `sleep(ms)` / `time.sleep(ms)`, `now_ms()` / `time.now_ms()`
- `exec(program, args, cwd)` — runs without a shell, returns `ProcessResult { code, stdout, stderr }` (empty `cwd` inherits cwd; non-zero exit is returned in `code`).

## Built-in Namespaces

- `json`: `parse`, `stringify`, `object`, `null`, `bool`, `int`, `float`, `string`, `list`, `map`
- `http`: `get`, `post`, `request` (HTTP server `serve`/`serve_tls` caps at 1,024 active connections; `KODE_HTTP_WORKERS` sets worker count)
- `fs`: `read`, `write`, `read_dir`
- `time`: `now_ms`, `sleep`
- `math`: `sqrt`, `abs`, `floor`, `ceil`, `round`, `pow`, `min`, `max`, `sin`, `cos`, `tan`, `log`, `exp`, `pi`, `e`
- `pg`: PostgreSQL wire client (`pg.query`, etc.)

Note: Namespace names are resolved statically; a local variable with the same name shadows the namespace.

## Concurrency (`spawn`, `await`, `Channel<T>`)

```kode
fn worker(ch: Channel<int>, n: int) -> int {
    send(ch, n * 2)
    return n
}

ch: Channel<int> = channel()
t = spawn worker(ch, 21)
print(recv(ch))
print(await t)
close(ch)
```

- `spawn f(args)` runs `f` on its own OS thread and returns `Task<R>`.
- **Sendable constraint (`E0230`, `E0243`):** Only `int`, `float`, `bool`, `string`, and `Channel<T>` (where `T` is sendable) may be passed to `spawn` or sent over `Channel<T>`. Lists, maps, classes, and closures cannot cross task boundaries — encode as JSON text (`json.stringify` / `json.parse`) if needed.
- `await t` returns `R` and propagates errors thrown inside the task (`try`/`catch` works around `await`). Unawaited tasks are joined and freed when the `Task<R>` handle drops.
- `channel()` creates an unbounded channel; type annotation is required (`ch: Channel<int> = channel()`, `E0240`).
- `send(ch, v)` queues without blocking; `recv(ch)` blocks until available; `close(ch)` is idempotent. Sending on a closed channel or receiving from a closed empty channel raises a catchable error.
- `KODE_TASK_STACK_MB` sets per-task stack size (1–1024 MiB, default 64).

## C FFI (`extern fn`)

```kode
extern fn llabs(x: int) -> int
print(llabs(-42))
```

- Supports `int`, `float`, `bool`, and unit (`->` omitted); strings, pointers, optionals, collections, and callbacks are rejected (`E0427`).
- Names starting with `kode_` or colliding with existing declarations are `E0428`.
- Link C libraries with `--link-lib <name>` and `--link-search <dir>` on `kode run` and `kode build`.
