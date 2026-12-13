; 王爽《汇编语言》（第 4 版）实验 13 第 1 题：写一个 7ch 中断例程 —— NASM 方言
;
; 把 7ch 号中断向量指向本地例程，例程用 lodsb 把字符串逐字符送 0xE9。
; 输出：welcome to masm!

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     word [0x1f0], show      ; 7ch * 4 = 01f0h
        mov     [0x1f2], cs

        int     0x7c

        jmp     quit

show:
        push    ax
        push    si
        mov     si, msg
        call    puts
        call    newline
        pop     si
        pop     ax
        iret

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

msg:    db      'welcome to masm!', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
