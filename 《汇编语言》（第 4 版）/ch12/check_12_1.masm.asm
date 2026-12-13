; 王爽《汇编语言》（第 4 版）检测点 12.1 —— MASM 方言（jwasm -bin）
;
; 输出：divide error!

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     word ptr ds:[0], offset div0
        mov     word ptr ds:[2], cs

        mov     ax, 1
        xor     bx, bx
        div     bx

        jmp     quit

div0    proc
        push    ax
        push    si
        mov     si, offset msg
        call    puts
        call    newline
        mov     bx, 1
        pop     si
        pop     ax
        iret
div0    endp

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

msg     db      'divide error!', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
