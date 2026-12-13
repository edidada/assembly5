# 王爽《汇编语言》（第 4 版）检测点 5.4 / 实验 5 —— GAS 方言
#
# 输出：sum=07E0

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $buf, %di
        movw    $64, %cx
        xorb    %al, %al
fill_loop:
        movb    %al, (%di)
        incb    %al
        incw    %di
        loop    fill_loop

        movw    $buf, %si
        movw    $64, %cx
        xorw    %ax, %ax
sum_loop:
        xorw    %dx, %dx
        movb    (%si), %dl
        addw    %dx, %ax
        incw    %si
        loop    sum_loop

        pushw   %ax
        movw    $msg, %si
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

msg:    .asciz  "sum="
buf:    .zero   64

        .org    510
        .byte   0x55, 0xaa
