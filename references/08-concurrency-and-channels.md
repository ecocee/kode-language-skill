# 08. Concurrency & Channels

## Tasks (`spawn`, `await`, `Task<T>`)

```kode
fn work(n: int) -> int {
    total = 0
    for i in 0..n {
        total += i
    }
    return total
}

t = spawn work(1000)                   // returns Task<int>
print(await t)
```

- `spawn f(args)` starts a named function on its own OS thread and returns `Task<R>`.
- **Sendable parameters only (`E0230`):** `spawn` arguments may only be `int`, `float`, `bool`, `string`, or `Channel<T>`. Lists, maps, classes, and closures cannot cross into a task.
- `await t` blocks for the result (`E0231` if not a `Task<T>`). Errors thrown inside `f` propagate from `await t` and can be handled with `catch` / `try`.
- Unawaited `Task<T>` handles are joined and freed automatically when the handle goes out of scope.
- `KODE_TASK_STACK_MB` configures stack size per task (`1`–`1024` MiB, default `64`).

## Channels (`Channel<T>`, `send`, `recv`, `close`)

```kode
jobs: Channel<int> = channel()
done: Channel<string> = channel()

fn produce(out: Channel<int>, sig: Channel<string>) {
    for i in 0..5 {
        send(out, i * 2)
    }
    send(sig, "finished")
}

t = spawn produce(jobs, done)
sum = 0
for i in 0..5 {
    sum += recv(jobs)
}
print(recv(done), sum)
await t
close(jobs)
close(done)
```

- `channel()` requires a type annotation (`ch: Channel<int> = channel()`, `E0240`).
- **Sendable payloads only (`E0243`, ADR 0057):** `T` must be `int`, `float`, `bool`, `string`, or a `Channel` of those.
- **Passing structured data:** Serialize classes/lists/maps with `json.stringify(...)`, send the `string` over `Channel<string>`, and deserialize with `json.parse(...)` in the receiver.
- `send(ch, v)` queues without blocking; `recv(ch)` waits until a value arrives; `close(ch)` is idempotent.
- Sending on a closed channel, or receiving from an empty closed channel, raises a catchable error.
- Not yet: bounded channels (`channel(16)`), `shared` classes, or a task thread pool.

