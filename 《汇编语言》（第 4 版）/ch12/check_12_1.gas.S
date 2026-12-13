# 王爽《汇编语言》（第 4 版）检测点 12.1 —— GAS 方言
#
# 输出：divide error!

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $div0, %ax
        movw    %ax, 0                  # 0 号中断向量
        movw    %cs, 2

        movw    $1, %ax
        xorw    %bx, %bx
        divw    %bx

        jmp     quit

div0:
        pushw   %ax
        pushw   %si
        movw    $msg, %si
        call    puts
        call    newline
        movw    $1, %bx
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

msg:    .asciz  "divide error!"

        .org    510
        .byte   0x55, 0xaa
