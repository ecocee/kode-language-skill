#!/usr/bin/env python3
"""Verify a Kode file or package with fmt, JSON typecheck, test, and leak-check."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys


def run_cmd(cmd: list[str], env: dict[str, str] | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, text=True, capture_output=True, env=env)


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Kode files for AI agents.")
    parser.add_argument("target", help="Path to a .kode file or package folder")
    parser.add_argument("--kode", default=os.environ.get("KODE", "kode"), help="kode binary path")
    parser.add_argument("--run", action="store_true", help="Also execute the target with KODE_LEAK_CHECK=1")
    args = parser.parse_args()

    kode = args.kode
    env = dict(os.environ)
    env["KODE_LEAK_CHECK"] = "1"

    fmt_res = run_cmd([kode, "fmt", "--check", args.target], env=env)
    if fmt_res.returncode != 0:
        print(fmt_res.stdout or fmt_res.stderr, file=sys.stderr)
        print(f"hint: run `{kode} fmt {args.target}`", file=sys.stderr)
        return fmt_res.returncode

    if os.path.isfile(args.target):
        chk_res = run_cmd([kode, "check", args.target, "--format=json"], env=env)
        if chk_res.returncode != 0 or chk_res.stdout.strip():
            try:
                diags = json.loads(chk_res.stdout) if chk_res.stdout.strip() else []
                print(json.dumps(diags, indent=2), file=sys.stderr)
            except json.JSONDecodeError:
                print(chk_res.stdout or chk_res.stderr, file=sys.stderr)
            return chk_res.returncode or 1

    test_res = run_cmd([kode, "test", args.target], env=env)
    if test_res.returncode != 0:
        print(test_res.stdout, file=sys.stderr)
        print(test_res.stderr, file=sys.stderr)
        return test_res.returncode

    if args.run and os.path.isfile(args.target):
        run_res = run_cmd([kode, "run", args.target], env=env)
        if run_res.returncode != 0:
            print(run_res.stdout, file=sys.stderr)
            print(run_res.stderr, file=sys.stderr)
            return run_res.returncode
        if run_res.stdout:
            print(run_res.stdout, end="")

    print(f"ok: verified {args.target}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

