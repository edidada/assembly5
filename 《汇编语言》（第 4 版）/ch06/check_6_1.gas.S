# 王爽《汇编语言》（第 4 版）实验 6 —— GAS 方言
#
# 输出：copy-ok

        .code16  # 16 位实模式代码
        .text  # 进入代码段
        .globl _start  # 导出入口符号 _start
_start:  # 标号 _start：下面这段的入口
        xorw    %ax, %ax  # ax 清零
        movw    %ax, %ds  # ds ← ax，让 ds 指向 0 段

        movw    $0, %bx  # bx ← 0
        movw    $8, %cx  # cx ← 8
copy_loop:  # 标号 copy_loop：下面这段的入口
        movw    src(%bx), %ax  # ax ← src(bx)
        movw    %ax, dst(%bx)  # dst(bx) ← ax
        addw    $2, %bx  # bx ← bx + 2
        loop    copy_loop  # cx 减 1，非 0 就跳到 copy_loop

        movw    $src, %si  # si ← src
        movw    $dst, %di  # di ← dst
        movw    $8, %cx  # cx ← 8
check_loop:  # 标号 check_loop：下面这段的入口
        movw    (%si), %ax  # ax ← (si)
        cmpw    (%di), %ax  # 比较 ax 与 (di)，只影响标志位
        jne     bad  # 不相等（ZF=0）则跳到 bad
        addw    $2, %si  # si ← si + 2
        addw    $2, %di  # di ← di + 2
        loop    check_loop  # cx 减 1，非 0 就跳到 check_loop
        movw    $msg_ok, %si  # si ← msg（字符串首地址）_ok
        jmp     print  # 跳到 print
bad:  # 标号 bad：下面这段的入口
        movw    $msg_bad, %si  # si ← msg（字符串首地址）_bad
print:  # 标号 print：下面这段的入口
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

newline:  # 标号 newline：下面这段的入口
        movb    $10, %al  # al ← 10
        outb    %al, $0xe9  # 把 al 送调试端口 0xE9（QEMU 记成日志）
        ret  # 返回调用者（弹出返回地址）

quit:  # 标号 quit：下面这段的入口
        movb    $0x10, %al  # al ← 0x10（isa-debug-exit 的退出码，写 0xF4 后 QEMU 退出）
        outb    %al, $0xf4  # 写 0xF4 让 QEMU 退出（退出码 33）
1:      jmp     1b  # 原地死循环，等待 QEMU 退出

src:    .word   0x0123, 0x0456, 0x0789, 0x0abc, 0x0def, 0x0fed, 0x0cba, 0x0987  # 数据定义
dst:    .zero   16  # 清零的缓冲区
msg_ok: .asciz  "copy-ok"  # 字符串常量（以 0 结尾，puts 靠它停）
msg_bad:.asciz  "copy-bad"  # 字符串常量（以 0 结尾，puts 靠它停）

        .org    510  # 数据之后补到第 510 字节
        .byte   0x55, 0xaa  # 引导扇区有效标志 55AA
