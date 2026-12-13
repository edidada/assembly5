; 王爽《汇编语言》（第 4 版）实验 14：用 shl 做十以内乘法 —— NASM 方言
;
; 5 * 10 = 5*8 + 5*2：ax 左移 3 位得 40，bx 左移 1 位得 10，相加。
; 输出：ax=0032

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     ax, 5
        mov     bx, ax

        mov     cl, 3
        shl     ax, cl                  ; 5 * 8 = 40
        mov     cl, 1
        shl     bx, cl                  ; 5 * 2 = 10
        add     ax, bx                  ; 50 = 0032h

        push    ax
        mov     si, msg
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

msg:    db      'ax=', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
