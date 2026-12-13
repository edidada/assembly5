; 王爽《汇编语言》（第 4 版）第 8 章 div 指令 —— MASM 方言（jwasm -bin）
;
; 输出：quot=03E8 rem=0001

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     dx, 1
        mov     ax, 86a1h
        mov     cx, 100
        div     cx

        push    dx
        push    ax
        mov     si, offset msg_q
        call    puts
        pop     ax
        call    puthex16
        mov     si, offset msg_r
        call    puts
        pop     ax
        call    puthex16
        call    newline
        jmp     quit

puts    proc
        lodsb
        test    al, al
        jz      puts_done
        out     0e9h, al
        jmp     puts
puts_done:
        ret
puts    endp

puthex16 proc
        push    bx
        mov     bx, ax
        mov     al, bh
        call    puthex8
        mov     al, bl
        call    puthex8
        pop     bx
        ret
puthex16 endp

puthex8 proc
        push    ax
        shr     al, 4
        call    putnib
        pop     ax
        and     al, 0fh
        call    putnib
        ret
puthex8 endp

putnib  proc
        and     al, 0fh
        add     al, '0'
        cmp     al, '9'
        jbe     putnib_out
        add     al, 7
putnib_out:
        out     0e9h, al
        ret
putnib  endp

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

msg_q   db      'quot=', 0
msg_r   db      ' rem=', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
