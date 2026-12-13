; 王爽《汇编语言》（第 4 版）检测点 3.2 —— MASM 方言（jwasm -bin）
;
; 输出：reverse-ok

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax
        mov     ss, ax
        mov     sp, 7c00h

        mov     bx, 0
        mov     cx, 8
push_loop:
        mov     ax, src[bx]
        push    ax
        add     bx, 2
        loop    push_loop

        mov     si, 07bf0h
        mov     di, offset dst
        mov     cx, 8
copy_loop:
        mov     ax, [si]
        mov     [di], ax
        add     si, 2
        add     di, 2
        loop    copy_loop

        mov     si, offset dst
        mov     di, offset src+14
        mov     cx, 8
check_loop:
        mov     ax, [si]
        cmp     ax, [di]
        jne     bad
        add     si, 2
        sub     di, 2
        loop    check_loop
        mov     si, offset msg_ok
        jmp     print
bad:
        mov     si, offset msg_bad
print:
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

src     dw      1, 2, 3, 4, 5, 6, 7, 8
dst     dw      8 dup (0)
msg_ok  db      'reverse-ok', 0
msg_bad db      'reverse-bad', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
