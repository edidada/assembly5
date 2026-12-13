; 王爽《汇编语言》（第 4 版）检测点 3.2 —— NASM 方言
;
; 用 push/pop 把 8 个字逆序复制，再逐字比对结果。
; 输出：reverse-ok

        bits 16  ; 16 位实模式代码
        org 0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段
        mov     ss, ax  ; ss ← ax，栈段也用 0 段
        mov     sp, 0x7c00  ; sp ← 0x7c00，栈顶设在引导扇区开头

        mov     bx, 0  ; bx ← 0
        mov     cx, 8  ; cx ← 8
.push:  ; 标号 .push：下面这段的入口
        mov     ax, [src+bx]  ; ax ← [src+bx]
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        add     bx, 2  ; bx ← bx + 2
        loop    .push  ; cx 减 1，非 0 就跳到 .push

        mov     si, 0x7bf0              ; 8 个字压栈后落在 0x7bf0~0x7bff
        mov     di, dst  ; di ← dst
        mov     cx, 8  ; cx ← 8
.copy:  ; 标号 .copy：下面这段的入口
        mov     ax, [si]  ; ax ← [si]
        mov     [di], ax  ; [di] ← ax
        add     si, 2  ; si ← si + 2
        add     di, 2  ; di ← di + 2
        loop    .copy  ; cx 减 1，非 0 就跳到 .copy

        mov     si, dst  ; si ← dst
        mov     di, src+14  ; di ← src+14
        mov     cx, 8  ; cx ← 8
.check:  ; 标号 .check：下面这段的入口
        mov     ax, [si]  ; ax ← [si]
        cmp     ax, [di]  ; 比较 ax 与 [di]，只影响标志位
        jne     .bad  ; 不相等（ZF=0）则跳到 .bad
        add     si, 2  ; si ← si + 2
        sub     di, 2  ; di ← di - 2
        loop    .check  ; cx 减 1，非 0 就跳到 .check
        mov     si, msg_ok  ; si ← msg（字符串首地址）_ok
        jmp     .print  ; 跳到 .print
.bad:  ; 标号 .bad：下面这段的入口
        mov     si, msg_bad  ; si ← msg（字符串首地址）_bad
.print:  ; 标号 .print：下面这段的入口
        call    puts  ; 调用 puts，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        jmp     quit  ; 跳到 quit（结束程序）

puts:                                   ; ds:si -> 以 0 结尾的字符串
        lodsb  ; 取 ds:si 一个字节到 al，si 加 1
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  ; 结果为零（ZF=1）则跳到 puts_done
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        jmp     puts  ; 跳到 puts
puts_done:  ; 标号 puts_done：下面这段的入口
        ret  ; 返回调用者（弹出返回地址）

newline:  ; 标号 newline：下面这段的入口
        mov     al, 10  ; al ← 10
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        ret  ; 返回调用者（弹出返回地址）

quit:  ; 标号 quit：下面这段的入口
        mov     al, 0x10  ; al 置退出码 0x10（isa-debug-exit 用）
        out     0xf4, al  ; 写 0xF4 让 QEMU 退出（退出码 33）
.hang:  ; 标号 .hang：下面这段的入口
        jmp     .hang  ; 跳到 .hang（原地死循环）

src:    dw      1, 2, 3, 4, 5, 6, 7, 8  ; 数据定义
dst:    times 16 db 0  ; 清零的缓冲区
msg_ok: db      'reverse-ok', 0  ; 字符串常量（以 0 结尾，puts 靠它停）
msg_bad:db      'reverse-bad', 0  ; 字符串常量（以 0 结尾，puts 靠它停）

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
