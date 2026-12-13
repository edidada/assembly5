; 王爽《汇编语言》（第 4 版）实验 6 —— MASM 方言（jwasm -bin）
;
; 输出：copy-ok

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        xor     ax, ax
        mov     ds, ax

        mov     bx, 0
        mov     cx, 8
copy_loop:
        mov     ax, src[bx]
        mov     dst[bx], ax
        add     bx, 2
        loop    copy_loop

        mov     si, offset src
        mov     di, offset dst
        mov     cx, 8
check_loop:
        mov     ax, [si]
        cmp     ax, [di]
        jne     bad
        add     si, 2
        add     di, 2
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

src     dw      0123h, 0456h, 0789h, 0abch, 0defh, 0fedh, 0cbah, 0987h
dst     dw      8 dup (0)
msg_ok  db      'copy-ok', 0
msg_bad db      'copy-bad', 0

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
