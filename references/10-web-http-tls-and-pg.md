# 10. Web Server, HTTP Client, TLS & PostgreSQL

## HTTP Server (`serve`, `serve_tls`, `Router`, `Request`, `Response`)

```kode
fn get_user(req: Request) -> Response {
    id = req.params["id"].to_int()
    user = json_obj()
    user["id"] = json_int(id)
    user["name"] = json_string("Asha")
    return Response.json(json_map(user))
}

fn create_user(req: Request) -> Response {
    doc = req.json()
    if not doc.has("name") {
        throw Error(message: "missing name", code: 400)
    }
    return Response(status: 201, body: doc.encode(), content_type: "application/json")
}

routes = Router()
routes.get("/users/:id", get_user)
routes.post("/users", create_user)
serve(8080, routes)
```

- `Router` methods: `get`, `post`, `put`, `patch`, `delete` taking `(path, handler_fn)`.
- Path patterns: `:name` (single segment), `*name` (rest of path), available in `req.params`.
- `Request` fields/methods: `method`, `path`, `params`, `query`, `headers` (lowercased keys), `body`, `req.json()` (raises catchable error on invalid JSON).
- `Response`: `Response.json(val)`, `Response.text(s)`, `Response(status: ..., body: ..., content_type: ...)`, `response(status, body, content_type)`.
- Uncaught `Error` with `code` in `400..=599` responds with that HTTP status; others return `500`. Unknown paths return `404`; wrong method returns `405`.
- Plain-function server also works: `serve(8080, fn(method, path, body) -> string)`.
- **TLS (`serve_tls`):** `serve_tls(8443, "server.der", "server-key.der", routes)` — certificates and private keys must be **DER** (not PEM).
- **Capacity limits (ADR 0037):** Max 1,024 active connections/process, 8 KiB request line, 32 KiB headers, 100 headers, 8 MiB body, 10,000 requests/keep-alive, 5 s TLS handshake timeout. Linux plaintext uses `epoll` (`KODE_HTTP_WORKERS`, default `max(4, cores)`); macOS/Windows/TLS use thread-per-connection.

## HTTP Client (`http_get`, `http_post`, `http_request`)

```kode
r = http_get("http://localhost:8080/health")
print(r.status, r.headers["content-type"], r.body)

r2 = http_post("http://localhost:8080/users", "{\"name\":\"Asha\"}", "application/json")
r3 = http_request("DELETE", "http://localhost:8080/users/1", {}, "")
```

- `HttpResponse`: `status: int`, `body: string`, `headers: {string: string}` (lowercased keys).
- Supports `https://` via `webpki` roots; `Connection: close`, 30 s timeout, 64 MiB body limit.
- Not yet: automatic redirects, custom CAs, client certificates.

## PostgreSQL (`pg`)

```kode
url = env("DATABASE_URL") ?? ""
if url.is_empty() {
    throw Error(message: "DATABASE_URL is required")
}
db = pg.connect(url)
res = pg.query(db, "select id, name from users where id > $1", [json.int(0)])
for row in res["rows"].as_list() {
    print(row["id"].as_int(), row["name"].as_string())
}
pg.close(db)
```

- Connection handle is an `int`. Always supply credentials via `DATABASE_URL` (never hardcode credentials in source).
- Prefer parameterized `pg.query(db, sql, params)` (`$1..$N`: `json.null()`, bool, int, float, string); `pg.exec(db, sql)` is for static SQL statements.
- Result JSON has `command`, `columns`, `rows`, and `affected`. Errors include SQLSTATE (e.g., `42P01`).
- Plain TCP only (`?sslmode=disable` required); no MD5 auth, no `COPY`, no `LISTEN`/`NOTIFY`.

