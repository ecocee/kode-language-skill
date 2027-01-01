# 09. Standard Library & Built-in Modules

## Embedded Kode-Source Modules (`std/*`, ADR 0056)

Embedded directly in the compiler (no external files needed; relative `./std/...` is separate):

| Module | Functions |
|---|---|
| `std/math` | `clamp`, `clamp_int`, `lerp`, `sign`, `is_even`, `is_odd`, `gcd`, `lcm`, `average` |
| `std/strings` | `pad_left`, `pad_right`, `capitalize`, `is_blank`, `truncate`, `join`, `split_lines` (ASCII byte-oriented helpers) |
| `std/collections` | `sum`, `min_of`, `max_of`, `reversed`, `unique`, `count_of`, `flatten` (for `[int]`) |
| `std/fs` | `read_text`, `write_text`, `append`, `exists`, `list_dir`, `read_lines`, `write_lines`, `basename`, `dirname`, `extension` |
| `std/process` | `run`, `run_in`, `succeeded`, `failed`, `output` |
| `std/prop` | `Tape`, `new_tape`, `replay_tape`, `decode_token`, `check` (seeded property testing, shrinking, `kt1_...` replay tokens) |
| `std/test` | `assert_true`, `assert_false`, `assert_eq_int`, `assert_eq_float`, `assert_eq_str`, `assert_ne_int`, `assert_ne_str`, `assert_contains`, `assert_starts_with`, `assert_ends_with`, `fail` |

```kode
import "std/math"
import "std/strings" as text
print(clamp(5.0, 0.0, 3.0), text.pad_left("7", 3, "0"))
```

## Native Built-in Namespaces

Resolved statically by the compiler (shadowed if you declare a local with the same name):

- **`math`:** `sqrt`, `abs`, `floor`, `ceil`, `round`, `pow`, `min`, `max` (two floats), `sin`, `cos`, `tan`, `log`, `exp`, constants `pi` and `e`.
- **`time`:** `time.now_ms()` (steady clock ms, differences only), `time.sleep(ms)` (also free `now_ms()`, `sleep(ms)`).
- **`fs` / free file functions:**
  - `read_file(path)` / `fs.read(path)` -> `string` (throws on failure)
  - `write_file(path, text)` / `fs.write(path, text)` (throws on failure)
  - `read_dir(path)` / `fs.read_dir(path)` -> sorted `[string]` of full entry paths (one level, non-recursive)
  - `is_file(path)`, `is_dir(path)` -> `bool` (does not follow symlinks; missing/symlink returns `false`)
- **`json`:**
  - Parse/build: `json_parse(text)` / `json.parse(text)`, `json.stringify(v)`, `json_obj()`, `json_null()`, `json_bool(b)`, `json_int(i)`, `json_float(f)`, `json_string(s)`, `json_list([Json])`, `json_map({string: Json})` (also `json.null()`, `json.int(...)`, `json.string(...)`, etc.)
  - `Json` value: `kind: JsonKind` (`Null`, `Bool`, `Int`, `Float`, `Str`, `List`, `Map`), `is_null()`, `as_bool()`, `as_int()`, `as_float()`, `as_string()`, `as_list()`, `as_map()`, `len()`, `has(key)`, `encode()`, `j["key"]`, `j[i]`. Nesting limit: 256 levels.

## Program Environment & Subprocesses

- `args()` -> `[string]` (arguments passed after `--` in `kode run app.kode -- a b`; invalid UTF-8 becomes U+FFFD).
- `env(name)` -> `string?`
- `exit(code)`
- `exec(program, args, cwd)` -> `ProcessResult { code: int, stdout: string, stderr: string }`:
  - Runs without a shell (`args: [string]`), empty `cwd` inherits current directory; only pass trusted binary names and arguments.
  - Throws if the process cannot start; non-zero exit status is returned in `r.code`.

