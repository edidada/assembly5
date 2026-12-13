; 王爽《汇编语言》（第 4 版）实验 17：用 int 13h 读逻辑扇区 —— NASM 方言
;
; 用 AH=02h 把 0 磁道 1 扇区（也就是本引导扇区）读到 0x8000，
; 再把读回内容末尾两个字节打印出来，验证确实是 55AA。
; 输出：55AA

        bits 16
        org     0x7c00

start:
        xor     ax, ax
        mov     ds, ax
        mov     byte [drv], dl          ; BIOS 启动时 dl 是当前驱动器号
        mov     es, ax

        mov     dl, [drv]
        mov     ax, 0x0201              ; AH=02h 读扇区，AL=01h 读一个
        mov     bx, 0x8000              ; 读到 0x8000:0000，不占用本扇区
        mov     cx, 0x0001              ; CH=0 磁道，CL=1 扇区
        xor     dh, dh                  ; DH=0 磁头
        int     0x13
        jc      .fail

        mov     al, [0x8000+510]
        call    puthex8
        mov     al, [0x8000+511]
        call    puthex8
        call    newline
        jmp     quit

.fail:
        mov     si, msg_err
        call    puts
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

drv:    db      0
msg_err:db      'read error', 0

        times 510-($-$$) db 0
        db      0x55, 0xaa
