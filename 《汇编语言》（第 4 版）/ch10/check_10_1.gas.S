# 王爽《汇编语言》（第 4 版）检测点 10.1 —— GAS 方言
#
# 输出：ax=0006

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        call    sub1  # 调用 sub1，返回地址压栈
back:  # 标号 back：下面这段的入口
        incw    %cx  # cx ← cx + 1
        incw    %cx  # cx ← cx + 1
        incw    %cx  # cx ← cx + 1
        movw    $3, %bx  # bx ← 3
base:  # 标号 base：下面这段的入口
        movw    $base, %bx  # bx ← base
        subw    %ax, %bx  # bx ← bx - ax

        pushw   %bx  # bx 压栈
        movw    $msg, %si  # si ← msg（字符串首地址）
        call    puts  # 调用 puts，返回地址压栈
        popw    %ax  # ax 出栈
        call    puthex16  # 调用 puthex16，返回地址压栈
        call    newline  # 调用 newline，返回地址压栈
        jmp     quit  # 跳到 quit（结束程序）

sub1:                                   # 取回 call 压入的返回地址 -> ax
        popw    %ax  # ax 出栈
        jmp     *%ax  # 跳到 *ax

puts:  # 标号 puts：下面这段的入口
        lodsb  # 取 ds:si 一个字节到 al，si 加 1
        testb   %al, %al  # 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  # 结果为零（ZF=1）则跳到 puts_done
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        jmp     puts  # 跳到 puts
puts_done:  # 标号 puts_done：下面这段的入口
        ret  # 返回调用者（弹出返回地址）

puthex16:  # 标号 puthex16：下面这段的入口
        pushw   %bx  # bx 压栈
        movw    %ax, %bx  # bx ← ax
        movb    %bh, %al  # al ← bh
        call    puthex8  # 调用 puthex8，返回地址压栈
        movb    %bl, %al  # al ← bl
        call    puthex8  # 调用 puthex8，返回地址压栈
        popw    %bx  # bx 出栈
        ret  # 返回调用者（弹出返回地址）

puthex8:  # 标号 puthex8：下面这段的入口
        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        shrb    $4, %al  # al 逻辑右移 4 位
        call    putnib  # 调用 putnib，返回地址压栈
        popw    %ax  # ax 出栈
        andb    $0x0f, %al  # al ← al & 0x0f
        call    putnib  # 调用 putnib，返回地址压栈
        ret  # 返回调用者（弹出返回地址）

putnib:  # 标号 putnib：下面这段的入口
        andb    $0x0f, %al  # al ← al & 0x0f
        addb    $48, %al  # al ← al + 48
        cmpb    $57, %al  # 比较 al 与 57，只影响标志位
        jbe     putnib_out  # 无符号小于等于（CF=1 或 ZF=1）则跳到 putnib_out
        addb    $7, %al  # al ← al + 7
putnib_out:  # 标号 putnib_out：下面这段的入口
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        ret  # 返回调用者（弹出返回地址）

newline:  # 标号 newline：下面这段的入口
        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        ret  # 返回调用者（弹出返回地址）

quit:  # 标号 quit：下面这段的入口
        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
1:      jmp     1b  # 原地死循环，等待 QEMU 退出

msg:    .asciz  "ax="  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
