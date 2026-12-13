# 王爽《汇编语言》（第 4 版）实验 13 第 1 题 —— GAS 方言
#
# 输出：welcome to masm!

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $show, %ax
        movw    %ax, 0x1f0              # 7ch * 4 = 01f0h
        movw    %cs, 0x1f2

        int     $0x7c

        jmp     quit

show:
        pushw   %ax
        pushw   %si
        movw    $msg, %si
        call    puts
        call    newline
        popw    %si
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

newline:
        movb    $10, %al
        outb    %al, $0xe9
        ret

quit:
        movb    $0x10, %al
        outb    %al, $0xf4
1:      jmp     1b

msg:    .asciz  "welcome to masm!"

        .org    510
        .byte   0x55, 0xaa
