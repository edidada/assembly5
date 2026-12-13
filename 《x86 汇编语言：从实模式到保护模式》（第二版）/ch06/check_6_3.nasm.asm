; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 6.3 —— NASM 方言
;
; 内存变量先置 2008h，异或 05h 得 200Dh，再加 0101h 得 210Eh。
; 输出：ax=210E

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     word [data], 0x2008
        xor     byte [data], 0x05
        add     word [data], 0x0101
        mov     ax, [data]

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

data:   dw      0
msg:    db      'ax=', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
