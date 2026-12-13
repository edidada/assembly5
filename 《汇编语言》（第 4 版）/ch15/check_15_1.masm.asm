; 王爽《汇编语言》（第 4 版）实验 15 第 1 题 —— MASM 方言（jwasm -bin）
;
; 输出：A

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     word ptr ds:[9*4], offset int9
        mov     word ptr ds:[9*4+2], cs

        mov     byte ptr [key], 1eh
        pushf
        push    cs
        call    int9

        mov     byte ptr [key], 9eh
        pushf
        push    cs
        call    int9

        jmp     quit

int9    proc
        push    ax
        mov     al, [key]
        cmp     al, 9eh
        jne     no_show
        mov     al, 'A'
        out     0e9h, al
        mov     al, 10
        out     0e9h, al
no_show:
        mov     al, 020h
        out     020h, al
        pop     ax
        iret
int9    endp

puts    proc
        lodsb
        test    al, al
        jz      puts_done
        out     0e9h, al
        jmp     puts
puts_done:
        ret
puts    endp

quit    proc
        mov     al, 010h
        out     0f4h, al
hang:
        jmp     hang
quit    endp

key     db      0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
