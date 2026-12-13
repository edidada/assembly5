# 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 7.2 / 实验 7 —— GAS 方言
#
# 输出：pos=07 neg=06

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movb    $0, posc
        movb    $0, negc

        movw    $data1, %bx
        movw    $6, %cx
loop1:
        movb    (%bx), %al
        testb   %al, %al
        jns     pos1
        incb    negc
        jmp     next1
pos1:
        incb    posc
next1:
        incw    %bx
        loop    loop1

        movw    $data2, %bx
        movw    $7, %cx
loop2:
        movw    (%bx), %ax
        testw   %ax, %ax
        jns     pos2
        incb    negc
        jmp     next2
pos2:
        incb    posc
next2:
        addw    $2, %bx
        loop    loop2

        movw    $msg_pos, %si
        call    puts
        movb    posc, %al
        call    puthex8
        movw    $msg_neg, %si
        call    puts
        movb    negc, %al
        call    puthex8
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

posc:   .byte   0
negc:   .byte   0
msg_pos:.asciz  "pos="
msg_neg:.asciz  " neg="
data1:  .byte   0x05, 0x30, 0x80, 0xa0, 0xff, 0xf0
data2:  .word   0x0090, 0x00a0, 0x1235, 0x002f, 0x00c0, 0xfff0, 0xc5bc

        .org    510
        .byte   0x55, 0xaa
