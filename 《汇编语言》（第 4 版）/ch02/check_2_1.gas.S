# 王爽《汇编语言》（第 4 版）检测点 2.1 —— GAS 方言（.code16 + AT&T）
#
# 输出：AX=6246

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $62627, %ax
        movb    $0x31, %ah
        movb    $0x23, %al
        addw    %ax, %ax
        movw    $0x826c, %bx
        movw    %ax, %cx
        movw    %bx, %ax
        addw    %bx, %ax
        movb    %bh, %al
        movb    %bl, %ah
        addb    %ah, %ah
        addb    $6, %al
        addb    %al, %al
        movw    %cx, %ax

        pushw   %ax
        movw    $msg, %si
        call    puts
        popw    %ax
        call    puthex16
        call    newline
        jmp     quit

puts:                                   # ds:si -> 以 0 结尾的字符串
        lodsb
        testb   %al, %al
        jz      puts_done
        outb    %al, $0xe9
        jmp     puts
puts_done:
        ret

puthex16:                               # ax
        pushw   %bx
        movw    %ax, %bx
        movb    %bh, %al
        call    puthex8
        movb    %bl, %al
        call    puthex8
        popw    %bx
        ret

puthex8:                                # al
        pushw   %ax
        shrb    $4, %al
        call    putnib
        popw    %ax
        andb    $0x0f, %al
        call    putnib
        ret

putnib:                                 # al = 0..15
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

msg:    .asciz  "AX="

        .org    510
        .byte   0x55, 0xaa
