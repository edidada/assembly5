#!/usr/bin/env python3
"""Run one asm-demo binary and compare its output with tests/expected.txt.

usage: run_test.py <binary> <expected-file>

Windows output uses CRLF, so both sides are normalised to LF before comparing;
that way the three assembler variants must produce byte-identical text.
"""

from __future__ import annotations

import pathlib
import subprocess
import sys


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("usage: run_test.py <binary> <expected-file>", file=sys.stderr)
        return 2

    binary = pathlib.Path(argv[1])
    expected = pathlib.Path(argv[2]).read_bytes().replace(b"\r\n", b"\n")

    proc = subprocess.run([str(binary)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    actual = proc.stdout.replace(b"\r\n", b"\n")

    ok = True
    if proc.returncode != 0:
        print(f"{binary.name}: exit status {proc.returncode} (expected 0)")
        ok = False
    if actual != expected:
        print(f"{binary.name}: output mismatch")
        print(f"  expected: {expected!r}")
        print(f"  actual  : {actual!r}")
        ok = False

    print(f"{binary.name}: {'ok' if ok else 'FAILED'}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
