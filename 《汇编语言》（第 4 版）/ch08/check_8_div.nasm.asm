; 王爽《汇编语言》（第 4 版）第 8 章 div 指令 —— NASM 方言
;
; 计算 100001 / 100：被除数放在 dx:ax（0001:86A1h），除数 cx = 100。
; 输出：quot=03E8 rem=0001（商 1000，余 1）

        bits 16  ; 16 位实模式代码
        org 0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     dx, 1  ; dx ← 1
        mov     ax, 0x86a1  ; ax ← 0x86a1
        mov     cx, 100  ; cx ← 100
        div     cx  ; ax ÷ cx，商在 ax、余数在 dx

        push    dx  ; dx 压栈
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        mov     si, msg_q  ; si ← msg（字符串首地址）_q
        call    puts  ; 调用 puts，返回地址压栈
        pop     ax  ; ax 出栈
        call    puthex16  ; 调用 puthex16，返回地址压栈
        mov     si, msg_r  ; si ← msg（字符串首地址）_r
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

msg_q:  db      'quot=', 0  ; 字符串常量（以 0 结尾，puts 靠它停）
msg_r:  db      ' rem=', 0  ; 字符串常量（以 0 结尾，puts 靠它停）

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
