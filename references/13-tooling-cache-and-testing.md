# 13. Tooling, Incremental Cache & Property Testing (`0.3.18`–`0.3.19`)

## Incremental Compilation & Cache Management (`kode cache`)

`kode check`, `kode build`, `kode run`, and `kode test` maintain a content-addressed incremental cache:

```sh
kode cache status                   # show cache location, entry counts, and disk usage
kode cache prune --dry-run          # preview entries that would be removed
kode cache prune --max-gb 1         # prune oldest entries above 1 GiB
kode cache prune --max-gb 0         # clear all rebuildable cache entries
```

- Bypass caching for a single invocation with `--no-cache` or `KODE_INCREMENTAL_CACHE=off`.
- Measure per-stage compiler timing with `--self-profile`:

```sh
kode check app.kode --self-profile
kode build app.kode -o app --self-profile
```

## Code Inspection & Dead-Code Linting (`kode show`, `kode lint`)

```sh
kode show my_helper src/app.kode          # print definition and doc comments
kode show my_helper src/app.kode --callers # also list all call sites
kode lint src/app.kode                    # report unused private definitions
kode lint src/app.kode --dead --strict --format=json
```

## Testing Workflows (`kode test`, `std/prop`, `debug_assert`)

```sh
kode test tests/                    # run all `test "..." { ... }` blocks
kode test --list                    # list discovered test cases and call-graph reach
kode test --failed                  # rerun only failures from the last run
kode test --last                    # print the last test report without rerunning
kode test --slowest 5               # list the 5 slowest test cases
kode test --deterministic-tasks     # run tasks under a deterministic virtual clock
kode test --seed 42                 # run seeded property tests with seed 42
kode test --replay kt1_...          # replay a shrunk failure token from std/prop
```

### Property Testing (`std/prop`) and `debug_assert`

```kode
import "std/prop"

// Checked in dev/test builds; stripped completely under `--release`.
debug_assert(2 + 2 == 4, "arithmetic sanity")

// Deterministic seeded property check (throws and prints a shrunk `kt1_...` token on failure).
check(50, |t: Tape| t.pick(100) >= 0)
```

See [../examples/tooling_and_prop.kode](../examples/tooling_and_prop.kode) for a complete runnable example.

## Debugging & Leak Diagnostics (`--debug`, `KODE_LEAK_CHECK=1`)

```sh
kode build --debug app.kode -o app        # unoptimized build with DWARF line tables
kode run --debug app.kode                 # run with source-line backtraces (ld64 & ld64.lld on macOS)
KODE_LEAK_CHECK=1 kode run app.kode       # exit 3 on leaks + print strong-cycle `weak` hints
KODE_TASK_STACK_MB=16 kode run app.kode   # override task stack (1-1024 MiB, default 8)
```
