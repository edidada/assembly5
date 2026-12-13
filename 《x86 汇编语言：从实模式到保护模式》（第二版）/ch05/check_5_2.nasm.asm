; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2
;
; 原题：把下面三条 mov 写进主引导扇区，启动虚拟机，观察屏幕上显示的内容。
; 这里保留写显存的部分，另外把 0xb800:0000 起的字符读回来送到 QEMU 的
; 0xE9 调试端口，方便在无显示器的 CI 里验证屏幕上确实是 "asm"。
;
; 输出：asm

        bits 16  ; 16 位实模式代码
        org 0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        mov     ax, 0xb800  ; ax ← 0xb800
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段
        mov     byte [0x00], 'a'  ; byte [0x00] ← 'a'
        mov     byte [0x02], 's'  ; byte [0x02] ← 's'
        mov     byte [0x04], 'm'  ; byte [0x04] ← 'm'

; 读回显存里的三个字符
        xor     si, si  ; si 清零
        mov     cx, 3  ; cx ← 3
.read:  ; 标号 .read：下面这段的入口
        mov     al, [si]  ; al ← [si]
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        add     si, 2  ; si ← si + 2
        loop    .read  ; cx 减 1，非 0 就跳到 .read

        mov     al, 10  ; al ← 10
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）

; 结束：向 0xf4 写 0x10，让 QEMU 以状态码 33 退出
        mov     al, 0x10  ; al 置退出码 0x10（isa-debug-exit 用）
        out     0xf4, al  ; 写 0xF4 让 QEMU 退出（退出码 33）
.hang:  ; 标号 .hang：下面这段的入口
        jmp     .hang  ; 跳到 .hang（原地死循环）

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
