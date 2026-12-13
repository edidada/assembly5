# 王爽《汇编语言》（第 4 版）检测点 3.2 —— GAS 方言
#
# 输出：reverse-ok

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds
        movw    %ax, %ss
        movw    $0x7c00, %sp

        movw    $0, %bx
        movw    $8, %cx
push_loop:
        movw    src(%bx), %ax
        pushw   %ax
        addw    $2, %bx
        loop    push_loop

        movw    $0x7bf0, %si
        movw    $dst, %di
        movw    $8, %cx
copy_loop:
        movw    (%si), %ax
        movw    %ax, (%di)
        addw    $2, %si
        addw    $2, %di
        loop    copy_loop

        movw    $dst, %si
        movw    $src+14, %di
        movw    $8, %cx
check_loop:
        movw    (%si), %ax
        cmpw    (%di), %ax
        jne     bad
        addw    $2, %si
        subw    $2, %di
        loop    check_loop
        movw    $msg_ok, %si
        jmp     print
bad:
        movw    $msg_bad, %si
print:
        call    puts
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

newline:
        movb    $10, %al
        outb    %al, $0xe9
        ret

quit:
        movb    $0x10, %al
        outb    %al, $0xf4
1:      jmp     1b

src:    .word   1, 2, 3, 4, 5, 6, 7, 8
dst:    .zero   16
msg_ok: .asciz  "reverse-ok"
msg_bad:.asciz  "reverse-bad"

        .org    510
        .byte   0x55, 0xaa
