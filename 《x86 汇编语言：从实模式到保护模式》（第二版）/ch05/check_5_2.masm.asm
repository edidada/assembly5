; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2 —— MASM 方言
;
; 用 jwasm -bin 汇编成 512 字节引导扇区。逻辑与 check_5_2.nasm.asm 相同：
; 往 0xb800:0000 写 "asm"，再读回来送 0xE9 调试端口。
;
; 输出：asm

        .286

code    segment
        org     7c00h
        assume  cs:code, ds:code, es:code, ss:code

start:
        mov     ax, 0b800h
        mov     ds, ax
        mov     byte ptr ds:[0], 61h
        mov     byte ptr ds:[2], 73h
        mov     byte ptr ds:[4], 6dh

        xor     si, si
        mov     cx, 3
read:
        mov     al, [si]
        out     0e9h, al
        add     si, 2
        loop    read

        mov     al, 10
        out     0e9h, al

        mov     al, 010h
        out     0f4h, al
hang:
        jmp     hang

        db      510-($-start) dup (0)
        db      055h, 0aah

code    ends
        end     start
