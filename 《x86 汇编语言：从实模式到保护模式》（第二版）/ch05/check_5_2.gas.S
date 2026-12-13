# 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2 —— GAS 方言
#
# as --32 汇编，ld -Ttext 0x7c00 --oformat binary 生成 512 字节引导扇区。
# 逻辑与 check_5_2.nasm.asm 相同：往 0xb800:0000 写 "asm"，再读回来送 0xE9。
#
# 输出：asm

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        movw    $0xb800, %ax  # ax ← 0xb800
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段
        movb    $97, %ds:0x00           # 'a'
        movb    $115, %ds:0x02          # 's'
        movb    $109, %ds:0x04          # 'm'

        xorw    %si, %si  # si 清零
        movw    $3, %cx  # cx ← 3
1:      movb    (%si), %al  # 从显存读回一个字符到 al
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        addw    $2, %si  # si ← si + 2
        loop    1b  # cx 减 1，非 0 就跳到 1b

        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）

        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
2:      jmp     2b  # 原地死循环，等待 QEMU 退出

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
