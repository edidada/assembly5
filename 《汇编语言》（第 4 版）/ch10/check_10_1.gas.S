# 王爽《汇编语言》（第 4 版）检测点 10.1 —— GAS 方言
#
# 输出：ax=0006

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        call    sub1
back:
        incw    %ax
        incw    %ax
        incw    %ax
        movw    $3, %bx
base:
        movw    $base, %bx
        subw    %ax, %bx

        pushw   %bx
        movw    $msg, %si
        call    puts
        popw    %ax
        call    puthex16
        call    newline
        jmp     quit

sub1:                                   # 取回 call 压入的返回地址 -> ax
        popw    %ax
        jmp     *%ax

puts:
        lodsb
        testb   %al, %al
        jz      puts_done
        outb    %al, $0xe9
        jmp     puts
puts_done:
        ret

puthex16:
        pushw   %bx
        movw    %ax, %bx
        movb    %bh, %al
        call    puthex8
        movb    %bl, %al
        call    puthex8
        popw    %bx
        ret

puthex8:
        pushw   %ax
        shrb    $4, %al
        call    putnib
        popw    %ax
        andb    $0x0f, %al
        call    putnib
        ret

putnib:
        andb    $0x0f, %al
        addb    $48, %al
        cmpb    $57, %al
        jbe     putnib_out
        addb    $7, %al
putnib_out:
        outb    %al, $0xe9
        ret

newline:
        movb    $10, %al
        outb    %al, $0xe9
        ret

quit:
        movb    $0x10, %al
        outb    %al, $0xf4
1:      jmp     1b

msg:    .asciz  "ax="

        .org    510
        .byte   0x55, 0xaa
