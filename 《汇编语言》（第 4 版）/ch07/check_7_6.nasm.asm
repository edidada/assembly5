; 王爽《汇编语言》（第 4 版）实验 7 / 检测点 7.6：寻址方式综合 —— NASM 方言
;
; data 段里依次存放 16、22、382、1356 四个年份的收入，逐项累加。
; 输出：income=06F0（1776）

        bits 16
        org 0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     si, data
        mov     cx, 4
        xor     ax, ax
        xor     dx, dx
.sum:
        add     ax, [si]
        add     si, 2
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

data:   dw      16, 22, 382, 1356
msg:    db      'income=', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
