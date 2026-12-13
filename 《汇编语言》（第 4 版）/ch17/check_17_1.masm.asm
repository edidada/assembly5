; 王爽《汇编语言》（第 4 版）实验 17 —— MASM 方言（jwasm -bin）
;
; 输出：55AA

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax
        mov     byte ptr [drv], dl
        mov     es, ax

        mov     dl, [drv]
        mov     ax, 0201h
        mov     bx, offset buf
        mov     cx, 1
        xor     dh, dh
        int     13h
        jc      read_fail

        mov     al, byte ptr [buf+510]
        call    puthex8
        mov     al, byte ptr [buf+511]
        call    puthex8
        call    newline
        jmp     quit

read_fail:
        mov     si, offset msg_err
        call    puts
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

drv     db      0
msg_err db      'read error', 0
buf     db      512 dup (0)

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
