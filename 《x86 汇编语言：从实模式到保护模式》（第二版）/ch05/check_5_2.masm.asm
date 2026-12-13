; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 5.2 —— MASM 方言
;
; 用 jwasm -bin 汇编成 512 字节引导扇区。逻辑与 check_5_2.nasm.asm 相同：
; 往 0xb800:0000 写 "asm"，再读回来送 0xE9 调试端口。
;
; 输出：asm

        .286  ; 允许 286 指令（如 shr al,4）

code    segment  ; 代码段开始
        org     7c00h  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）
        assume  cs:code, ds:code, es:code, ss:code  ; 声明各段分别对应 cs/ds/es/ss

start:  ; 标号 start：下面这段的入口
        mov     ax, 0b800h  ; ax ← 0b800h
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段
        mov     byte ptr ds:[0], 61h  ; byte ptr ds:[0] ← 61h
        mov     byte ptr ds:[2], 73h  ; byte ptr ds:[2] ← 73h
        mov     byte ptr ds:[4], 6dh  ; byte ptr ds:[4] ← 6dh

        xor     si, si  ; si 清零
        mov     cx, 3  ; cx ← 3
read:  ; 标号 read：下面这段的入口
        mov     al, [si]  ; al ← [si]
        out     0e9h, al  ; 把 al 送到端口 0e9h
        add     si, 2  ; si ← si + 2
        loop    read  ; cx 减 1，非 0 就跳到 read

        mov     al, 10  ; al ← 10
        out     0e9h, al  ; 把 al 送到端口 0e9h

        mov     al, 010h  ; al ← 010h
        out     0f4h, al  ; 把 al 送到端口 0f4h
hang:  ; 标号 hang：下面这段的入口
        jmp     hang  ; 跳到 hang

        db      510-($-start) dup (0)  ; 用 0 填充到第 510 字节
        db      055h, 0aah  ; 引导扇区有效标志 55AA

code    ends  ; 代码段结束
        end     start  ; 汇编到此结束，入口标号是 start
