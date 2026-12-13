# 王爽《汇编语言》（第 4 版）检测点 9.2 / 实验 9 —— GAS 方言
#
# 输出：dx=0005

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $buf, %bx
        movw    $16, %cx
scan_loop:
        cmpb    $0, (%bx)
        je      found
        incw    %bx
        loop    scan_loop
        movw    $0xffff, %dx
        jmp     print
found:
        movw    %bx, %dx
        subw    $buf, %dx
print:
        pushw   %dx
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

msg:    .asciz  "dx="
buf:    .byte   1, 2, 3, 4, 5, 0, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16

        .org    510
        .byte   0x55, 0xaa
