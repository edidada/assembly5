# 王爽《汇编语言》（第 4 版）检测点 3.2 —— GAS 方言
#
# 输出：reverse-ok

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段
        movw    %ax, %ss  # ss ← ax，栈段也用 0 段
        movw    $0x7c00, %sp  # sp ← 0x7c00，栈顶设在引导扇区开头

        movw    $0, %bx  # bx ← 0
        movw    $8, %cx  # cx ← 8
push_loop:  # 标号 push_loop：下面这段的入口
        movw    src(%bx), %ax  # ax ← src(bx)
        pushw   %ax  # ax 压栈（先保存，打印会破坏 ax）
        addw    $2, %bx  # bx ← bx + 2
        loop    push_loop  # cx 减 1，非 0 就跳到 push_loop

        movw    $0x7bf0, %si  # si ← 0x7bf0
        movw    $dst, %di  # di ← dst
        movw    $8, %cx  # cx ← 8
copy_loop:  # 标号 copy_loop：下面这段的入口
        movw    (%si), %ax  # ax ← (si)
        movw    %ax, (%di)  # (di) ← ax
        addw    $2, %si  # si ← si + 2
        addw    $2, %di  # di ← di + 2
        loop    copy_loop  # cx 减 1，非 0 就跳到 copy_loop

        movw    $dst, %si  # si ← dst
        movw    $src+14, %di  # di ← src+14
        movw    $8, %cx  # cx ← 8
check_loop:  # 标号 check_loop：下面这段的入口
        movw    (%si), %ax  # ax ← (si)
        cmpw    (%di), %ax  # 比较 ax 与 (di)，只影响标志位
        jne     bad  # 不相等（ZF=0）则跳到 bad
        addw    $2, %si  # si ← si + 2
        subw    $2, %di  # di ← di - 2
        loop    check_loop  # cx 减 1，非 0 就跳到 check_loop
        movw    $msg_ok, %si  # si ← msg（字符串首地址）_ok
        jmp     print  # 跳到 print
bad:  # 标号 bad：下面这段的入口
        movw    $msg_bad, %si  # si ← msg（字符串首地址）_bad
print:  # 标号 print：下面这段的入口
        call    puts  # 调用 puts，返回地址压栈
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

newline:  # 标号 newline：下面这段的入口
        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        ret  # 返回调用者（弹出返回地址）

quit:  # 标号 quit：下面这段的入口
        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
1:      jmp     1b  # 原地死循环，等待 QEMU 退出

src:    .word   1, 2, 3, 4, 5, 6, 7, 8  # 数据定义
dst:    .zero   16  # 清零的缓冲区
msg_ok: .asciz  "reverse-ok"  # 字符串常量（以 0 结尾，puts 靠它停）
msg_bad:.asciz  "reverse-bad"  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
