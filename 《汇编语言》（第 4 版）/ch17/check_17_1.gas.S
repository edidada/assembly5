# 王爽《汇编语言》（第 4 版）实验 17 —— GAS 方言
#
# 输出：55AA

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段
        movb    %dl, drv  # drv ← dl
        movw    %ax, %es  # es ← ax，附加段也指向 0 段

        movb    drv, %dl  # dl ← drv
        movw    $0x0201, %ax  # ax ← 0x0201
        movw    $0x8000, %bx  # bx ← 0x8000
        movw    $1, %cx  # cx ← 1
        xorb    %dh, %dh  # dh 清零
        int     $0x13  # 调用 0x13 号中断
        jc      read_fail  # 有进位/出错（CF=1）则跳到 read_fail

        movb    0x8000+510, %al  # al ← 0x8000+510
        call    puthex8  # 调用 puthex8，返回地址压栈
        movb    0x8000+511, %al  # al ← 0x8000+511
        call    puthex8  # 调用 puthex8，返回地址压栈
        call    newline  # 调用 newline，返回地址压栈
        jmp     quit  # 跳到 quit（结束程序）

read_fail:  # 标号 read_fail：下面这段的入口
        movw    $msg_err, %si  # si ← msg_err（错误信息首地址）
        call    puts  # 调用 puts，返回地址压栈
        call    newline  # 调用 newline，返回地址压栈
        jmp     quit  # 跳到 quit（结束程序）

puts:  # 标号 puts：下面这段的入口
        lodsb  # 取 ds:si 一个字节到 al，si 加 1
        testb   %al, %al  # 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  # 结果为零（ZF=1）则跳到 puts_done
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        jmp     puts  # 跳到 puts
puts_done:  # 标号 puts_done：下面这段的入口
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

drv:    .byte   0  # 数据定义
msg_err:.asciz  "read error"  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
