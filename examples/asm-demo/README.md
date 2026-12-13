# asm-demo：一个程序，三种汇编器

用 MASM、NASM、GAS 三种语法各写一遍同一个 x86-64 程序，共用一个 `CMakeLists.txt` 构建，`tests/` 里的测试逐字节比对三份输出。

程序做的事：

- 打印 `asm-demo: x86_64`
- 循环累加 `1 + 2 + ... + 100`（= 5050）并输出十进制结果
- 循环累乘 `10!`（= 3628800）并输出十进制结果
- 以状态码 0 退出

## 源码

| 源文件 | 汇编器 | 平台 | 要点 |
| --- | --- | --- | --- |
| `src/masm/demo.asm` | MASM（`ml64`） | Windows x86-64 | 走 `GetStdHandle` / `WriteFile` / `ExitProcess`，不带 CRT，入口 `main` |
| `src/nasm/demo.asm` | NASM（`nasm -f elf64`） | Linux x86-64 | `syscall` 直接调 `write` / `exit` |
| `src/gas/demo.S` | GAS（`gcc`/`as`，AT&T 语法） | Linux x86-64 | 同样用 `syscall`，写法为 AT&T 操作数顺序 |

三个版本共用同一套逻辑：一个 `write_out` 写字符串，一个 `put_u64` 用 `div` 反复取余把无符号数转成十进制。只有平台调用方式不同。

## 构建与测试

`CMakeLists.txt` 会探测本机有哪些汇编器，只构建可用的那些，其余静默跳过。

Linux（GAS + NASM）：

```shell
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
ctest --test-dir build --output-on-failure
```

Windows（Visual Studio 2022，x64，MASM）：

```shell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```

Linux 侧需要 `nasm` 与 GCC/Clang；Windows 侧需要 VS 的 `ml64`。测试脚本是 `tests/run_test.py`，会把 CRLF 归一化成 LF 再与 `tests/expected.txt` 比对，因此三份实现的 stdout 必须完全一致。

CI 在 `.github/workflows/asm-demo.yml`：`ubuntu-latest` 跑 GAS 与 NASM，`windows-latest` 跑 MASM。
