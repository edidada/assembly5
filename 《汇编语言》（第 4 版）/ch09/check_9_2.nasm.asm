; 王爽《汇编语言》（第 4 版）检测点 9.2 / 实验 9：按偏移找第一个 0 —— NASM 方言
;
; 16 字节缓冲区里第一个值为 0 的字节在偏移 5 处，用 loop + 比较把它找出来。
; 输出：dx=0005

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     bx, buf
        mov     cx, 16
.scan:
        cmp     byte [bx], 0
        je      .found
        inc     bx
        loop    .scan
        mov     dx, 0xffff
        jmp     .print
.found:
        mov     dx, bx
        sub     dx, buf
.print:
        push    dx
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

msg:    db      'dx=', 0
buf:    db      1, 2, 3, 4, 5, 0, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16

        times 510-($-$$) db 0
        db      0x55, 0xaa
