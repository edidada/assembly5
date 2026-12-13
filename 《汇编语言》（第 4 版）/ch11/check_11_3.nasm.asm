; 王爽《汇编语言》（第 4 版）检测点 11.3：pushf/pop 观察标志寄存器 —— NASM 方言
;
; 清空标志位后做 fff0h + 0010h = 10000h，标志位为 CF=1 PF=1 ZF=1 AF=1 SF=1，
; 取低字节与 11000101b 相与、高字节与 00001000b 相与。
; 输出：ax=0045

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        push    ax
        popf                            ; 先把标志位清干净，结果才可复现

        mov     ax, 0xfff0
        add     ax, 0x0010
        pushf
        pop     ax
        and     al, 0xc5
        and     ah, 0x08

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
