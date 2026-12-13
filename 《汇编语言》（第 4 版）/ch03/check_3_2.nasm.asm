; 王爽《汇编语言》（第 4 版）检测点 3.2 —— NASM 方言
;
; 用 push/pop 把 8 个字逆序复制，再逐字比对结果。
; 输出：reverse-ok

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax
        mov     ss, ax
        mov     sp, 0x7c00

        mov     bx, 0
        mov     cx, 8
.push:
        mov     ax, [src+bx]
        push    ax
        add     bx, 2
        loop    .push

        mov     si, 0x7bf0              ; 8 个字压栈后落在 0x7bf0~0x7bff
        mov     di, dst
        mov     cx, 8
.copy:
        mov     ax, [si]
        mov     [di], ax
        add     si, 2
        add     di, 2
        loop    .copy

        mov     si, dst
        mov     di, src+14
        mov     cx, 8
.check:
        mov     ax, [si]
        cmp     ax, [di]
        jne     .bad
        add     si, 2
        sub     di, 2
        loop    .check
        mov     si, msg_ok
        jmp     .print
.bad:
        mov     si, msg_bad
.print:
        call    puts
        call    newline
        jmp     quit

puts:                                   ; ds:si -> 以 0 结尾的字符串
        lodsb
        test    al, al
        jz      puts_done
        out     0xe9, al
        jmp     puts
puts_done:
        ret

newline:
        mov     al, 10
        out     0xe9, al
        ret

quit:
        mov     al, 0x10
        out     0xf4, al
.hang:
        jmp     .hang

src:    dw      1, 2, 3, 4, 5, 6, 7, 8
dst:    times 16 db 0
msg_ok: db      'reverse-ok', 0
msg_bad:db      'reverse-bad', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
