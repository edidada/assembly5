# 王爽《汇编语言》（第 4 版）实验 15 第 1 题 —— GAS 方言
#
# 输出：A

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $int9, %ax
        movw    %ax, 36                 # 9 * 4
        movw    %cs, 38

        movb    $0x1e, key
        pushf
        pushw   %cs
        call    int9

        movb    $0x9e, key
        pushf
        pushw   %cs
        call    int9

        jmp     quit

int9:
        pushw   %ax
        movb    key, %al
        cmpb    $0x9e, %al
        jne     no_show
        movb    $65, %al
        outb    %al, $0xe9
        movb    $10, %al
        outb    %al, $0xe9
no_show:
        movb    $0x20, %al
        outb    %al, $0x20
        popw    %ax
        iret

puts:
        lodsb
        testb   %al, %al
        jz      puts_done
        outb    %al, $0xe9
        jmp     puts
puts_done:
        ret

quit:
        movb    $0x10, %al
        outb    %al, $0xf4
1:      jmp     1b

key:    .byte   0

        .org    510
        .byte   0x55, 0xaa
