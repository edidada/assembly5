# 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2 —— GAS 方言
#
# as --32 汇编，ld -Ttext 0x7c00 --oformat binary 生成 512 字节引导扇区。
# 逻辑与 check_5_2.nasm.asm 相同：往 0xb800:0000 写 "asm"，再读回来送 0xE9。
#
# 输出：asm

        .code16
        .text
        .globl _start
_start:
        movw    $0xb800, %ax
        movw    %ax, %ds
        movb    $97, %ds:0x00           # 'a'
        movb    $115, %ds:0x02          # 's'
        movb    $109, %ds:0x04          # 'm'

        xorw    %si, %si
        movw    $3, %cx
1:      movb    (%si), %al
        outb    %al, $0xe9
        addw    $2, %si
        loop    1b

        movb    $10, %al
        outb    %al, $0xe9

        movb    $0x10, %al
        outb    %al, $0xf4
2:      jmp     2b

        .org    510
        .byte   0x55, 0xaa
