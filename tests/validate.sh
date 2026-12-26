#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KODE_BIN="${KODE:-kode}"

echo "==> Checking SKILL.md frontmatter and links"
python3 - "$ROOT" <<'PY'
import os, re, sys

root = sys.argv[1]
skill_path = os.path.join(root, "SKILL.md")
text = open(skill_path, "r", encoding="utf-8").read()
m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
assert m, "SKILL.md missing YAML frontmatter"
fm = m.group(1)
for key in ("name:", "description:", "license:", "metadata:"):
    assert key in fm, f"SKILL.md frontmatter missing {key}"
assert "name: kode-language-skill" in fm, "SKILL.md name must match kode-language-skill"

md_files = [
    os.path.join(root, "SKILL.md"),
    os.path.join(root, "README.md"),
    os.path.join(root, "CONTRIBUTING.md"),
] + sorted(
    os.path.join(root, "references", f)
    for f in os.listdir(os.path.join(root, "references"))
    if f.endswith(".md")
)

link_re = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
for path in md_files:
    body = open(path, "r", encoding="utf-8").read()
    for target in link_re.findall(body):
        if target.startswith("http://") or target.startswith("https://") or target.startswith("#"):
            continue
        target_path = target.split("#", 1)[0]
        resolved = os.path.normpath(os.path.join(os.path.dirname(path), target_path))
        assert os.path.exists(resolved), f"Broken link in {path}: {target}"

print(f"OK: validated {len(md_files)} markdown files and relative links")
PY

echo "==> Checking kode compiler: $($KODE_BIN --version)"
export KODE_LEAK_CHECK=1

for f in \
    "$ROOT/examples/basics.kode" \
    "$ROOT/examples/collections_sort.kode" \
    "$ROOT/examples/errors_optionals.kode" \
    "$ROOT/examples/concurrency.kode" \
    "$ROOT/examples/project_demo/src/main.kode"
do
    echo "  -> fmt/check/run: ${f#$ROOT/}"
    "$KODE_BIN" fmt --check "$f"
    out="$("$KODE_BIN" check "$f" --format=json)"
    if [ -n "$out" ]; then
        echo "Unexpected JSON diagnostics on $f: $out" >&2
        exit 1
    fi
    "$KODE_BIN" run "$f" >/dev/null
done

echo "  -> fmt --check: examples/project_demo/src/math_util.kode"
"$KODE_BIN" fmt --check "$ROOT/examples/project_demo/src/math_util.kode"

for f in \
    "$ROOT/examples/basics.kode" \
    "$ROOT/examples/collections_sort.kode" \
    "$ROOT/examples/errors_optionals.kode" \
    "$ROOT/examples/concurrency.kode" \
    "$ROOT/examples/project_demo/src/main.kode"
do
    echo "  -> test: ${f#$ROOT/}"
    "$KODE_BIN" test "$f" >/dev/null
done

tmp_bin="$(mktemp -t kode_skill_demo.XXXXXX)"
rm -f "$tmp_bin"
"$KODE_BIN" build --release "$ROOT/examples/project_demo/src/main.kode" -o "$tmp_bin" >/dev/null
"$tmp_bin" >/dev/null
rm -f "$tmp_bin"

echo "ALL CHECKS PASSED"
