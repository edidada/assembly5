# 王爽《汇编语言》（第 4 版）实验 15 第 1 题 —— GAS 方言
#
# 输出：A

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movw    $int9, %ax  # ax ← int9
        movw    %ax, 36                 # 9 * 4
        movw    %cs, 38  # [38] ← cs

        movb    $0x1e, key  # key ← 0x1e
        pushf  # 标志寄存器压栈
        pushw   %cs  # cs 压栈
        call    int9  # 调用 int9，返回地址压栈

        movb    $0x9e, key  # key ← 0x9e
        pushf  # 标志寄存器压栈
        pushw   %cs  # cs 压栈
        call    int9  # 调用 int9，返回地址压栈

        jmp     quit  # 跳到 quit（结束程序）

int9:  # 标号 int9：下面这段的入口
        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        movb    key, %al  # al ← key
        cmpb    $0x9e, %al  # 比较 al 与 0x9e，只影响标志位
        jne     no_show  # 不相等（ZF=0）则跳到 no_show
        movb    $65, %al  # al ← 65
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
no_show:  # 标号 no_show：下面这段的入口
        movb    $0x20, %al  # al ← 0x20
        outb    %al, $0x20  # 把 al 送到端口 0x20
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

quit:  # 标号 quit：下面这段的入口
        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
1:      jmp     1b  # 原地死循环，等待 QEMU 退出

key:    .byte   0  # 数据定义

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
