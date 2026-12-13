# 王爽《汇编语言》（第 4 版）第 8 章 div 指令 —— GAS 方言
#
# 输出：quot=03E8 rem=0001

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $1, %dx
        movw    $0x86a1, %ax
        movw    $100, %cx
        divw    %cx

        pushw   %dx
        pushw   %ax
        movw    $msg_q, %si
        call    puts
        popw    %ax
        call    puthex16
        movw    $msg_r, %si
        call    puts
        popw    %ax
        call    puthex16
        call    newline
        jmp     quit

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

msg_q:  .asciz  "quot="
msg_r:  .asciz  " rem="

        .org    510
        .byte   0x55, 0xaa
