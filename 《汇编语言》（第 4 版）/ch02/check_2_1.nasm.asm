; 王爽《汇编语言》（第 4 版）检测点 2.1 —— NASM 方言
;
; 依次执行检测点 2.1 的 14 条指令，把最后的 AX 送到 0xE9 调试端口。
; 输出：AX=6246

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     ax, 62627
        mov     ah, 31h
        mov     al, 23h
        add     ax, ax
        mov     bx, 826ch
        mov     cx, ax
        mov     ax, bx
        add     ax, bx
        mov     al, bh
        mov     ah, bl
        add     ah, ah
        add     al, 6
        add     al, al
        mov     ax, cx

        push    ax

        mov     si, msg
        call    puts
        pop     ax
        call    puthex16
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

puthex16:                               ; ax
        push    bx
        mov     bx, ax
        mov     al, bh
        call    puthex8
        mov     al, bl
        call    puthex8
        pop     bx
        ret

puthex8:                                ; al
        push    ax
        shr     al, 4
        call    putnib
        pop     ax
        and     al, 0x0f
        call    putnib
        ret

putnib:                                 ; al = 0..15
        and     al, 0x0f
        add     al, '0'
        cmp     al, '9'
        jbe     putnib_out
        add     al, 7
putnib_out:
        out     0xe9, al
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

msg:    db      'AX=', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
