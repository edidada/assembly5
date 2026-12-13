; 王爽《汇编语言》（第 4 版）实验 15 第 1 题：安装 int 9 中断例程 —— NASM 方言
;
; 扫描码放在内存变量里模拟键盘输入：只有断码 9Eh（松开 'A'）才显示 'A'。
; 输出：A

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     word [9*4], int9
        mov     [9*4+2], cs

        mov     byte [key], 0x1e        ; 'A' 的通码 1Eh：不显示
        pushf
        push    cs
        call    int9

        mov     byte [key], 0x9e        ; 'A' 的断码 9Eh：显示 A
        pushf
        push    cs
        call    int9

        jmp     quit

int9:
        push    ax
        mov     al, [key]
        cmp     al, 0x9e
        jne     .no
        mov     al, 'A'
        out     0xe9, al
        mov     al, 10
        out     0xe9, al
.no:
        mov     al, 0x20
        out     0x20, al                ; 向 PIC 发 EOI，结束本次键盘中断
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

quit:
        mov     al, 0x10
        out     0xf4, al
.hang:
        jmp     .hang

key:    db      0

        times 510-($-$$) db 0
        db      0x55, 0xaa
