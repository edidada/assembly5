#!/usr/bin/env python3
"""在 QEMU 里以软盘启动一个 512 字节引导程序，比对 0xE9 调试端口的输出。

约定：
  - 程序把结果写到 I/O 端口 0xE9（QEMU 的 debugcon）；
  - 程序结束前向端口 0xF4 写 0x10（isa-debug-exit），QEMU 退出码为 (0x10 << 1) | 1 = 33。

用法：run_boot.py <img> <expected>
"""

from __future__ import annotations

import os
import pathlib
import subprocess
import sys
import tempfile

EXIT_OK = 33


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("usage: run_boot.py <img> <expected>", file=sys.stderr)
        return 2

    img = pathlib.Path(argv[1])
    expected = pathlib.Path(argv[2]).read_bytes().replace(b"\r\n", b"\n")
    qemu = os.environ.get("QEMU", "qemu-system-i386")

    with tempfile.TemporaryDirectory() as tmp:
        log = pathlib.Path(tmp) / "boot.log"
        cmd = [
            qemu,
            "-drive", f"file={img},format=raw,if=floppy",
            "-display", "none",
            "-debugcon", f"file={log}",
            "-device", "isa-debug-exit,iobase=0xf4,iosize=4",
            "-no-reboot",
            "-m", "16",
        ]
        try:
            proc = subprocess.run(cmd, stdout=subprocess.DEVNULL,
                                  stderr=subprocess.PIPE, timeout=60)
        except subprocess.TimeoutExpired:
            print(f"{img.name}: QEMU 超时（程序没有向 0xF4 发退出码）")
            return 1

        out = log.read_bytes() if log.exists() else b""

    ok = proc.returncode == EXIT_OK and out == expected
    if not ok:
        print(f"{img.name}: exit={proc.returncode} out={out!r} want={expected!r}")
        if proc.stderr:
            print(proc.stderr.decode("utf-8", "replace")[:500])
        return 1

    print(f"{img.name}: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
