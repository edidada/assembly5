# 王爽《汇编语言》（第 4 版）检测点 12.1 —— GAS 方言
#
# 输出：divide error!

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movw    $div0, %ax  # ax ← div0
        movw    %ax, 0                  # 0 号中断向量
        movw    %cs, 2  # [2] ← cs

        movw    $1, %ax  # ax ← 1
        xorw    %bx, %bx  # bx 清零
        divw    %bx  # ax ÷ bx，商在 ax、余数在 dx

        jmp     quit  # 跳到 quit（结束程序）

div0:  # 标号 div0：下面这段的入口
        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        pushw   %si  # si 压栈
        movw    $msg, %si  # si ← msg（字符串首地址）
        call    puts  # 调用 puts，返回地址压栈
        call    newline  # 调用 newline，返回地址压栈
        movw    $1, %bx  # bx ← 1
        popw    %si  # si 出栈
        popw    %ax  # ax 出栈
        iret  # 中断返回：依次弹出 ip、cs、flags

puts:  # 标号 puts：下面这段的入口
        lodsb  # 取 ds:si 一个字节到 al，si 加 1
        testb   %al, %al  # 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  # 结果为零（ZF=1）则跳到 puts_done
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        jmp     puts  # 跳到 puts
puts_done:  # 标号 puts_done：下面这段的入口
        ret  # 返回调用者（弹出返回地址）

newline:  # 标号 newline：下面这段的入口
        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        ret  # 返回调用者（弹出返回地址）

quit:  # 标号 quit：下面这段的入口
        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
1:      jmp     1b  # 原地死循环，等待 QEMU 退出

msg:    .asciz  "divide error!"  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
