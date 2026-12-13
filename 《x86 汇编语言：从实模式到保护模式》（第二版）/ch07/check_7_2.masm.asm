; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 7.2 / 实验 7 —— MASM 方言（jwasm -bin）
;
; 输出：pos=07 neg=06

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     byte ptr [posc], 0
        mov     byte ptr [negc], 0

        mov     bx, offset data1
        mov     cx, 6
loop1:
        mov     al, [bx]
        test    al, al
        jns     pos1
        inc     byte ptr [negc]
        jmp     next1
pos1:
        inc     byte ptr [posc]
next1:
        inc     bx
        loop    loop1

        mov     bx, offset data2
        mov     cx, 7
loop2:
        mov     ax, [bx]
        test    ax, ax
        jns     pos2
        inc     byte ptr [negc]
        jmp     next2
pos2:
        inc     byte ptr [posc]
next2:
        add     bx, 2
        loop    loop2

        mov     si, offset msg_pos
        call    puts
        mov     al, [posc]
        call    puthex8
        mov     si, offset msg_neg
        call    puts
        mov     al, [negc]
        call    puthex8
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

posc    db      0
negc    db      0
msg_pos db      'pos=', 0
msg_neg db      ' neg=', 0
data1   db      05h, 30h, 80h, 0a0h, 0ffh, 0f0h
data2   dw      90h, 0a0h, 1235h, 2fh, 0c0h, 0fff0h, 0c5bch

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
