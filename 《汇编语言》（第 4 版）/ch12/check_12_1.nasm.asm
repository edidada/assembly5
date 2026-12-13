; 王爽《汇编语言》（第 4 版）检测点 12.1：0 号中断处理程序 —— NASM 方言
;
; 把 0 号中断向量指向本地的处理程序，再用 div bx（bx=0）触发除法错；
; 处理程序打印提示并把 bx 改成 1，iret 返回后除法得以继续。
; 输出：divide error!

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     word [0], div0          ; 0 号中断向量 = div0
        mov     [2], cs

        mov     ax, 1
        xor     bx, bx
        div     bx                      ; 除数为 0，触发 0 号中断

        jmp     quit                    ; 第一次被中断，返回时 bx 已是 1

div0:
        push    ax
        push    si
        mov     si, msg
        call    puts
        call    newline
        mov     bx, 1                   ; 修正除数，避免 iret 后再次出错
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

msg:    db      'divide error!', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
