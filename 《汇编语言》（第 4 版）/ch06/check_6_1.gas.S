# 王爽《汇编语言》（第 4 版）实验 6 —— GAS 方言
#
# 输出：copy-ok

        .code16
        .text
        .globl _start
_start:
        xorw    %ax, %ax
        movw    %ax, %ds

        movw    $0, %bx
        movw    $8, %cx
copy_loop:
        movw    src(%bx), %ax
        movw    %ax, dst(%bx)
        addw    $2, %bx
        loop    copy_loop

        movw    $src, %si
        movw    $dst, %di
        movw    $8, %cx
check_loop:
        movw    (%si), %ax
        cmpw    (%di), %ax
        jne     bad
        addw    $2, %si
        addw    $2, %di
        loop    check_loop
        movw    $msg_ok, %si
        jmp     print
bad:
        movw    $msg_bad, %si
print:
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

newline:
        movb    $10, %al
        outb    %al, $0xe9
        ret

quit:
        movb    $0x10, %al
        outb    %al, $0xf4
1:      jmp     1b

src:    .word   0x0123, 0x0456, 0x0789, 0x0abc, 0x0def, 0x0fed, 0x0cba, 0x0987
dst:    .zero   16
msg_ok: .asciz  "copy-ok"
msg_bad:.asciz  "copy-bad"

        .org    510
        .byte   0x55, 0xaa
