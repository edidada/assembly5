# 王爽《汇编语言》（第 4 版）检测点 5.4 / 实验 5 —— GAS 方言
#
# 输出：sum=07E0

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movw    $buf, %di  # di ← buf
        movw    $64, %cx  # cx ← 64
        xorb    %al, %al  # al 清零
fill_loop:  # 标号 fill_loop：下面这段的入口
        movb    %al, (%di)  # (di) ← al
        incb    %al  # al ← al + 1
        incw    %di  # di ← di + 1
        loop    fill_loop  # cx 减 1，非 0 就跳到 fill_loop

        movw    $buf, %si  # si ← buf
        movw    $64, %cx  # cx ← 64
        xorw    %ax, %ax  # ax 清零
sum_loop:  # 标号 sum_loop：下面这段的入口
        xorw    %dx, %dx  # dx 清零
        movb    (%si), %dl  # dl ← (si)
        addw    %dx, %ax  # ax ← ax + dx
        incw    %si  # si ← si + 1
        loop    sum_loop  # cx 减 1，非 0 就跳到 sum_loop

        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        movw    $msg, %si  # si ← msg（字符串首地址）
        call    puts  # 调用 puts，返回地址压栈
        popw    %ax  # ax 出栈
        call    puthex16  # 调用 puthex16，返回地址压栈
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

msg:    .asciz  "sum="  # 字符串常量（以 0 结尾，puts 靠它停）
buf:    .zero   64  # 清零的缓冲区

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
