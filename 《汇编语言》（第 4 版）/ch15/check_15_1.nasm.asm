; 王爽《汇编语言》（第 4 版）实验 15 第 1 题：安装 int 9 中断例程 —— NASM 方言
;
; 扫描码放在内存变量里模拟键盘输入：只有断码 9Eh（松开 'A'）才显示 'A'。
; 输出：A

        bits 16  ; 16 位实模式代码
        org     0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     word [9*4], int9  ; word [9*4] ← int9
        mov     [9*4+2], cs  ; [9*4+2] ← cs

        mov     byte [key], 0x1e        ; 'A' 的通码 1Eh：不显示
        pushf  ; 标志寄存器压栈
        push    cs  ; cs 压栈
        call    int9  ; 调用 int9，返回地址压栈

        mov     byte [key], 0x9e        ; 'A' 的断码 9Eh：显示 A
        pushf  ; 标志寄存器压栈
        push    cs  ; cs 压栈
        call    int9  ; 调用 int9，返回地址压栈

        jmp     quit  ; 跳到 quit（结束程序）

int9:  ; 标号 int9：下面这段的入口
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        mov     al, [key]  ; al ← [key]
        cmp     al, 0x9e  ; 比较 al 与 0x9e，只影响标志位
        jne     .no  ; 不相等（ZF=0）则跳到 .no
        mov     al, 'A'  ; al ← 'A'
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        mov     al, 10  ; al ← 10
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
.no:  ; 标号 .no：下面这段的入口
        mov     al, 0x20  ; al ← 0x20
        out     0x20, al                ; 向 PIC 发 EOI，结束本次键盘中断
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

quit:  ; 标号 quit：下面这段的入口
        mov     al, 0x10  ; al 置退出码 0x10（isa-debug-exit 用）
        out     0xf4, al  ; 写 0xF4 让 QEMU 退出（退出码 33）
.hang:  ; 标号 .hang：下面这段的入口
        jmp     .hang  ; 跳到 .hang（原地死循环）

key:    db      0  ; 数据定义

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
