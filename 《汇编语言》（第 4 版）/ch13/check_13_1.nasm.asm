; 王爽《汇编语言》（第 4 版）实验 13 第 1 题：写一个 7ch 中断例程 —— NASM 方言
;
; 把 7ch 号中断向量指向本地例程，例程用 lodsb 把字符串逐字符送 0xE9。
; 输出：welcome to masm!

        bits 16  ; 16 位实模式代码
        org     0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     word [0x1f0], show      ; 7ch * 4 = 01f0h
        mov     [0x1f2], cs  ; [0x1f2] ← cs

        int     0x7c  ; 触发自己安装的 7ch 中断

        jmp     quit  ; 跳到 quit（结束程序）

show:  ; 标号 show：下面这段的入口
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        push    si  ; si 压栈
        mov     si, msg  ; si ← msg（字符串首地址）
        call    puts  ; 调用 puts，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        pop     si  ; si 出栈
        pop     ax  ; ax 出栈
        iret  ; 中断返回：依次弹出 ip、cs、flags

puts:  ; 标号 puts：下面这段的入口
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

msg:    db      'welcome to masm!', 0  ; 字符串常量（以 0 结尾，puts 靠它停）

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
