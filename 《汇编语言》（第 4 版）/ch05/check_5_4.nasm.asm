; 王爽《汇编语言》（第 4 版）检测点 5.4 / 实验 5（第 5 章 loop 与 [bx]）—— NASM 方言
;
; 用循环把 0~63 填进 64 字节缓冲区，再用循环求和（2016 = 07E0h）。
; 输出：sum=07E0

        bits 16  ; 16 位实模式代码
        org 0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     di, buf  ; di ← buf
        mov     cx, 64  ; cx ← 64
        xor     al, al  ; al 清零
.fill:  ; 标号 .fill：下面这段的入口
        mov     [di], al  ; [di] ← al
        inc     al  ; al ← al + 1
        inc     di  ; di ← di + 1
        loop    .fill  ; cx 减 1，非 0 就跳到 .fill

        mov     si, buf  ; si ← buf
        mov     cx, 64  ; cx ← 64
        xor     ax, ax  ; ax 清零
.sum:  ; 标号 .sum：下面这段的入口
        xor     dx, dx  ; dx 清零
        mov     dl, [si]  ; dl ← [si]
        add     ax, dx  ; ax ← ax + dx
        inc     si  ; si ← si + 1
        loop    .sum  ; cx 减 1，非 0 就跳到 .sum

        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        mov     si, msg  ; si ← msg（字符串首地址）
        call    puts  ; 调用 puts，返回地址压栈
        pop     ax  ; ax 出栈
        call    puthex16  ; 调用 puthex16，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        jmp     quit  ; 跳到 quit（结束程序）

puts:  ; 标号 puts：下面这段的入口
        lodsb  ; 取 ds:si 一个字节到 al，si 加 1
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  ; 结果为零（ZF=1）则跳到 puts_done
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        jmp     puts  ; 跳到 puts
puts_done:  ; 标号 puts_done：下面这段的入口
        ret  ; 返回调用者（弹出返回地址）

puthex16:  ; 标号 puthex16：下面这段的入口
        push    bx  ; bx 压栈
        mov     bx, ax  ; bx ← ax
        mov     al, bh  ; al ← bh
        call    puthex8  ; 调用 puthex8，返回地址压栈
        mov     al, bl  ; al ← bl
        call    puthex8  ; 调用 puthex8，返回地址压栈
        pop     bx  ; bx 出栈
        ret  ; 返回调用者（弹出返回地址）

puthex8:  ; 标号 puthex8：下面这段的入口
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        shr     al, 4  ; al 逻辑右移 4 位
        call    putnib  ; 调用 putnib，返回地址压栈
        pop     ax  ; ax 出栈
        and     al, 0x0f  ; al ← al & 0x0f
        call    putnib  ; 调用 putnib，返回地址压栈
        ret  ; 返回调用者（弹出返回地址）

putnib:  ; 标号 putnib：下面这段的入口
        and     al, 0x0f  ; al ← al & 0x0f
        add     al, '0'  ; al ← al + '0'
        cmp     al, '9'  ; 比较 al 与 '9'，只影响标志位
        jbe     putnib_out  ; 无符号小于等于（CF=1 或 ZF=1）则跳到 putnib_out
        add     al, 7  ; al ← al + 7
putnib_out:  ; 标号 putnib_out：下面这段的入口
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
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

msg:    db      'sum=', 0  ; 字符串常量（以 0 结尾，puts 靠它停）
buf:    times 64 db 0  ; 清零的缓冲区

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
