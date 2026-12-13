; 王爽《汇编语言》（第 4 版）检测点 10.1 —— MASM 方言（jwasm -bin）
;
; 输出：ax=0006

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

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
        mov     bx, offset base
        sub     bx, ax

        push    bx
        mov     si, offset msg
        call    puts
        pop     ax
        call    puthex16
        call    newline
        jmp     quit

sub1    proc
        pop     ax
        jmp     ax
sub1    endp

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

msg     db      'ax=', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
