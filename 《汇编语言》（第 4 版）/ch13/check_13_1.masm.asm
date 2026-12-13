; 王爽《汇编语言》（第 4 版）实验 13 第 1 题 —— MASM 方言（jwasm -bin）
;
; 输出：welcome to masm!

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     word ptr ds:[1f0h], offset show
        mov     word ptr ds:[1f2h], cs

        int     7ch

        jmp     quit

show    proc
        push    ax
        push    si
        mov     si, offset msg
        call    puts
        call    newline
        pop     si
        pop     ax
        iret
show    endp

puts    proc
        lodsb
        test    al, al
        jz      puts_done
        out     0e9h, al
        jmp     puts
puts_done:
        ret
puts    endp

newline proc
        mov     al, 10
        out     0e9h, al
        ret
newline endp

quit    proc
        mov     al, 010h
        out     0f4h, al
hang:
        jmp     hang
quit    endp

msg     db      'welcome to masm!', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
