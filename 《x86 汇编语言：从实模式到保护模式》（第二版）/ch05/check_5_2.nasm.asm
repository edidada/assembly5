; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2
;
; 原题：把下面三条 mov 写进主引导扇区，启动虚拟机，观察屏幕上显示的内容。
; 这里保留写显存的部分，另外把 0xb800:0000 起的字符读回来送到 QEMU 的
; 0xE9 调试端口，方便在无显示器的 CI 里验证屏幕上确实是 "asm"。
;
; 输出：asm

        bits 16
        org 0x7c00

start:
        mov     ax, 0xb800
        mov     ds, ax
        mov     byte [0x00], 'a'
        mov     byte [0x02], 's'
        mov     byte [0x04], 'm'

; 读回显存里的三个字符
        xor     si, si
        mov     cx, 3
.read:
        mov     al, [si]
        out     0xe9, al
        add     si, 2
        loop    .read

        mov     al, 10
        out     0xe9, al

; 结束：向 0xf4 写 0x10，让 QEMU 以状态码 33 退出
        mov     al, 0x10
        out     0xf4, al
.hang:
        jmp     .hang

        times 510-($-$$) db 0
        db      0x55, 0xaa
