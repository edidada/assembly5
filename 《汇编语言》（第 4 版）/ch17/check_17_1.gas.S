# 王爽《汇编语言》（第 4 版）实验 17 —— GAS 方言
#
# 输出：55AA

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds
        movb    %dl, drv
        movw    %ax, %es

        movb    drv, %dl
        movw    $0x0201, %ax
        movw    $buf, %bx
        movw    $1, %cx
        xorb    %dh, %dh
        int     $0x13
        jc      read_fail

        movb    buf+510, %al
        call    puthex8
        movb    buf+511, %al
        call    puthex8
        call    newline
        jmp     quit

read_fail:
        movw    $msg_err, %si
        call    puts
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

drv:    .byte   0
msg_err:.asciz  "read error"
buf:    .zero   512

        .org    510
        .byte   0x55, 0xaa
