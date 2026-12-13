; 王爽《汇编语言》（第 4 版）实验 6：用 loop 搬 8 个字并校验 —— NASM 方言
;
; 把 0123h、0456h、0789h、0abch、0defh、0fedh、0cbah、0987h 依次搬到 dst。
; 输出：copy-ok

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     bx, 0
        mov     cx, 8
.copy:
        mov     ax, [src+bx]
        mov     [dst+bx], ax
        add     bx, 2
        loop    .copy

        mov     si, src
        mov     di, dst
        mov     cx, 8
.check:
        mov     ax, [si]
        cmp     ax, [di]
        jne     .bad
        add     si, 2
        add     di, 2
        loop    .check
        mov     si, msg_ok
        jmp     .print
.bad:
        mov     si, msg_bad
.print:
        call    puts
        call    newline
        jmp     quit

puts:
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

src:    dw      0123h, 0456h, 0789h, 0abch, 0defh, 0fedh, 0cbah, 0987h
dst:    times 16 db 0
msg_ok: db      'copy-ok', 0
msg_bad:db      'copy-bad', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
