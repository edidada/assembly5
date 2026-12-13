# 王爽《汇编语言》（第 4 版）检测点 2.1 —— GAS 方言（.code16 + AT&T）
#
# 输出：AX=6246

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movw    $62627, %ax  # ax ← 62627
        movb    $0x31, %ah  # ah ← 0x31
        movb    $0x23, %al  # al ← 0x23
        addw    %ax, %ax  # ax ← ax + ax
        movw    $0x826c, %bx  # bx ← 0x826c
        movw    %ax, %cx  # cx ← ax
        movw    %bx, %ax  # ax ← bx
        addw    %bx, %ax  # ax ← ax + bx
        movb    %bh, %al  # al ← bh
        movb    %bl, %ah  # ah ← bl
        addb    %ah, %ah  # ah ← ah + ah
        addb    $6, %al  # al ← al + 6
        addb    %al, %al  # al ← al + al
        movw    %cx, %ax  # ax ← cx

        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        movw    $msg, %si  # si ← msg（字符串首地址）
        call    puts  # 调用 puts，返回地址压栈
        popw    %ax  # ax 出栈
        call    puthex16  # 调用 puthex16，返回地址压栈
        call    newline  # 调用 newline，返回地址压栈
        jmp     quit  # 跳到 quit（结束程序）

puts:                                   # ds:si -> 以 0 结尾的字符串
        lodsb  # 取 ds:si 一个字节到 al，si 加 1
        testb   %al, %al  # 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  # 结果为零（ZF=1）则跳到 puts_done
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        jmp     puts  # 跳到 puts
puts_done:  # 标号 puts_done：下面这段的入口
        ret  # 返回调用者（弹出返回地址）

puthex16:                               # ax
        pushw   %bx  # bx 压栈
        movw    %ax, %bx  # bx ← ax
        movb    %bh, %al  # al ← bh
        call    puthex8  # 调用 puthex8，返回地址压栈
        movb    %bl, %al  # al ← bl
        call    puthex8  # 调用 puthex8，返回地址压栈
        popw    %bx  # bx 出栈
        ret  # 返回调用者（弹出返回地址）

puthex8:                                # al
        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        shrb    $4, %al  # al 逻辑右移 4 位
        call    putnib  # 调用 putnib，返回地址压栈
        popw    %ax  # ax 出栈
        andb    $0x0f, %al  # al ← al & 0x0f
        call    putnib  # 调用 putnib，返回地址压栈
        ret  # 返回调用者（弹出返回地址）

putnib:                                 # al = 0..15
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

msg:    .asciz  "AX="  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
