; 王爽《汇编语言》（第 4 版）第 8 章 div 指令 —— NASM 方言
;
; 计算 100001 / 100：被除数放在 dx:ax（0001:86A1h），除数 cx = 100。
; 输出：quot=03E8 rem=0001（商 1000，余 1）

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     dx, 1
        mov     ax, 0x86a1
        mov     cx, 100
        div     cx

        push    dx
        push    ax
        mov     si, msg_q
        call    puts
        pop     ax
        call    puthex16
        mov     si, msg_r
        call    puts
        pop     ax
        call    puthex16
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

puthex16:
        push    bx
        mov     bx, ax
        mov     al, bh
        call    puthex8
        mov     al, bl
        call    puthex8
        pop     bx
        ret

puthex8:
        push    ax
        shr     al, 4
        call    putnib
        pop     ax
        and     al, 0x0f
        call    putnib
        ret

putnib:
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

msg_q:  db      'quot=', 0
msg_r:  db      ' rem=', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
