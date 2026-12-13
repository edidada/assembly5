; 王爽《汇编语言》（第 4 版）检测点 10.1：call/ret 与返回地址 —— NASM 方言
;
; call 把下一条指令的地址压栈；子程序用 pop 取回它，再与后面的 base 标号相减，
; 得到两标号之间的字节数 6（3 条 inc cx + 1 个 mov bx,3）。
; 输出：ax=0006

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        call    sub1
back:
        inc     cx
        inc     cx
        inc     cx
        mov     bx, 3
base:
        mov     bx, base
        sub     bx, ax

        push    bx
        mov     si, msg
        call    puts
        pop     ax
        call    puthex16
        call    newline
        jmp     quit

sub1:                                   ; 取回 call 压入的返回地址 -> ax
        pop     ax                      ; 栈顶就是返回地址，取走后用 jmp ax 回去
        jmp     ax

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
