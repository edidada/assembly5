; 王爽《汇编语言》（第 4 版）检测点 5.4 / 实验 5（第 5 章 loop 与 [bx]）—— NASM 方言
;
; 用循环把 0~63 填进 64 字节缓冲区，再用循环求和（2016 = 07E0h）。
; 输出：sum=07E0

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     di, buf
        mov     cx, 64
        xor     al, al
.fill:
        mov     [di], al
        inc     al
        inc     di
        loop    .fill

        mov     si, buf
        mov     cx, 64
        xor     ax, ax
.sum:
        xor     dx, dx
        mov     dl, [si]
        add     ax, dx
        inc     si
        loop    .sum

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

msg:    db      'sum=', 0
buf:    times 64 db 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
