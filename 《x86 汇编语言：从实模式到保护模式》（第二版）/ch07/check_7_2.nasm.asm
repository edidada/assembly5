; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 7.2 / 实验 7 —— NASM 方言
;
; data1 六个字节里正数 2 个、负数 4 个；data2 七个字里正数 5 个、负数 2 个。
; 输出：pos=07 neg=06

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax

        mov     byte [posc], 0
        mov     byte [negc], 0

        mov     bx, data1
        mov     cx, 6
.loop1:
        mov     al, [bx]
        test    al, al
        jns     .pos1
        inc     byte [negc]
        jmp     .next1
.pos1:
        inc     byte [posc]
.next1:
        inc     bx
        loop    .loop1

        mov     bx, data2
        mov     cx, 7
.loop2:
        mov     ax, [bx]
        test    ax, ax
        jns     .pos2
        inc     byte [negc]
        jmp     .next2
.pos2:
        inc     byte [posc]
.next2:
        add     bx, 2
        loop    .loop2

        mov     si, msg_pos
        call    puts
        mov     al, [posc]
        call    puthex8
        mov     si, msg_neg
        call    puts
        mov     al, [negc]
        call    puthex8
        call    newline
        jmp     quit

puts:
        lodsb
        test    al, al
        jz      puts_done
        out     0xe9, al
        jmp     puts
puts_done:
        ret

puthex8:
        push    ax
        shr     al, 4
        call    putnib
        pop     ax
        and     al, 0x0f
        call    putnib
        ret

putnib:
        and     al, 0x0f
        add     al, '0'
        cmp     al, '9'
        jbe     putnib_out
        add     al, 7
putnib_out:
        out     0xe9, al
        ret

newline:
        mov     al, 10
        out     0xe9, al
        ret

quit:
        mov     al, 0x10
        out     0xf4, al
.hang:
        jmp     .hang

posc:   db      0
negc:   db      0
msg_pos:db      'pos=', 0
msg_neg:db      ' neg=', 0
data1:  db      05h, 30h, 80h, 0a0h, 0ffh, 0f0h
data2:  dw      90h, 0a0h, 1235h, 2fh, 0c0h, 0fff0h, 0c5bch

        times 510-($-$$) db 0
        db      0x55, 0xaa
