# 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 7.2 / 实验 7 —— GAS 方言
#
# 输出：pos=07 neg=06

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movb    $0, posc  # posc ← 0
        movb    $0, negc  # negc ← 0

        movw    $data1, %bx  # bx ← data1
        movw    $6, %cx  # cx ← 6
loop1:  # 标号 loop1：下面这段的入口
        movb    (%bx), %al  # al ← (bx)
        testb   %al, %al  # 测试 al 自身，为 0 则 ZF=1
        jns     pos1  # 结果非负（SF=0）则跳到 pos1
        incb    negc  # negc ← negc + 1
        jmp     next1  # 跳到 next1
pos1:  # 标号 pos1：下面这段的入口
        incb    posc  # posc ← posc + 1
next1:  # 标号 next1：下面这段的入口
        incw    %bx  # bx ← bx + 1
        loop    loop1  # cx 减 1，非 0 就跳到 loop1

        movw    $data2, %bx  # bx ← data2
        movw    $7, %cx  # cx ← 7
loop2:  # 标号 loop2：下面这段的入口
        movw    (%bx), %ax  # ax ← (bx)
        testw   %ax, %ax  # 测试 ax 自身，看符号位 SF
        jns     pos2  # 结果非负（SF=0）则跳到 pos2
        incb    negc  # negc ← negc + 1
        jmp     next2  # 跳到 next2
pos2:  # 标号 pos2：下面这段的入口
        incb    posc  # posc ← posc + 1
next2:  # 标号 next2：下面这段的入口
        addw    $2, %bx  # bx ← bx + 2
        loop    loop2  # cx 减 1，非 0 就跳到 loop2

        movw    $msg_pos, %si  # si ← msg（字符串首地址）_pos
        call    puts  # 调用 puts，返回地址压栈
        movb    posc, %al  # al ← posc
        call    puthex8  # 调用 puthex8，返回地址压栈
        movw    $msg_neg, %si  # si ← msg（字符串首地址）_neg
        call    puts  # 调用 puts，返回地址压栈
        movb    negc, %al  # al ← negc
        call    puthex8  # 调用 puthex8，返回地址压栈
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

posc:   .byte   0  # 数据定义
negc:   .byte   0  # 数据定义
msg_pos:.asciz  "pos="  # 字符串常量（以 0 结尾，puts 靠它停）
msg_neg:.asciz  " neg="  # 字符串常量（以 0 结尾，puts 靠它停）
data1:  .byte   0x05, 0x30, 0x80, 0xa0, 0xff, 0xf0  # 数据定义
data2:  .word   0x0090, 0x00a0, 0x1235, 0x002f, 0x00c0, 0xfff0, 0xc5bc  # 数据定义

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
