; 王爽《汇编语言》（第 4 版）实验 17：用 int 13h 读逻辑扇区 —— NASM 方言
;
; 用 AH=02h 把 0 磁道 1 扇区（也就是本引导扇区）读到 0x8000，
; 再把读回内容末尾两个字节打印出来，验证确实是 55AA。
; 输出：55AA

        bits 16  ; 16 位实模式代码
        org     0x7c00  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段
        mov     byte [drv], dl          ; BIOS 启动时 dl 是当前驱动器号
        mov     es, ax  ; es ← ax，附加段也指向 0 段

        mov     dl, [drv]  ; dl ← [drv]，取回驱动器号
        mov     ax, 0x0201              ; AH=02h 读扇区，AL=01h 读一个
        mov     bx, 0x8000              ; 读到 0x8000:0000，不占用本扇区
        mov     cx, 0x0001              ; CH=0 磁道，CL=1 扇区
        xor     dh, dh                  ; DH=0 磁头
        int     0x13  ; 调用 BIOS 磁盘中断（AH=02 读扇区）
        jc      .fail  ; 有进位/出错（CF=1）则跳到 .fail

        mov     al, [0x8000+510]  ; 读回内容第 510 字节，应为 55h
        call    puthex8  ; 调用 puthex8，返回地址压栈
        mov     al, [0x8000+511]  ; 读回内容第 511 字节，应为 AAh
        call    puthex8  ; 调用 puthex8，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        jmp     quit  ; 跳到 quit（结束程序）

.fail:  ; 标号 .fail：下面这段的入口
        mov     si, msg_err  ; si ← msg_err（错误信息首地址）
        call    puts  ; 调用 puts，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        jmp     quit  ; 跳到 quit（结束程序）

puts:  ; 标号 puts：下面这段的入口
        lodsb  ; 取 ds:si 一个字节到 al，si 加 1
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  ; 结果为零（ZF=1）则跳到 puts_done
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        jmp     puts  ; 跳到 puts
puts_done:  ; 标号 puts_done：下面这段的入口
        ret  ; 返回调用者（弹出返回地址）

puthex8:  ; 标号 puthex8：下面这段的入口
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        shr     al, 4  ; al 逻辑右移 4 位
        call    putnib  ; 调用 putnib，返回地址压栈
        pop     ax  ; ax 出栈
        and     al, 0x0f  ; al ← al & 0x0f
        call    putnib  ; 调用 putnib，返回地址压栈
        ret  ; 返回调用者（弹出返回地址）

putnib:  ; 标号 putnib：下面这段的入口
        and     al, 0x0f  ; al ← al & 0x0f
        add     al, '0'  ; al ← al + '0'
        cmp     al, '9'  ; 比较 al 与 '9'，只影响标志位
        jbe     putnib_out  ; 无符号小于等于（CF=1 或 ZF=1）则跳到 putnib_out
        add     al, 7  ; al ← al + 7
putnib_out:  ; 标号 putnib_out：下面这段的入口
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        ret  ; 返回调用者（弹出返回地址）

newline:  ; 标号 newline：下面这段的入口
        mov     al, 10  ; al ← 10
        out     0xe9, al  ; 把 al 送调试端口 0xE9（QEMU 记录成日志）
        ret  ; 返回调用者（弹出返回地址）

quit:  ; 标号 quit：下面这段的入口
        mov     al, 0x10  ; al 置退出码 0x10（isa-debug-exit 用）
        out     0xf4, al  ; 写 0xF4 让 QEMU 退出（退出码 33）
.hang:  ; 标号 .hang：下面这段的入口
        jmp     .hang  ; 跳到 .hang（原地死循环）

drv:    db      0  ; 当前驱动器号（BIOS 启动时放在 dl 里）
msg_err:db      'read error', 0  ; 字符串常量（以 0 结尾，puts 靠它停）

        times 510-($-$$) db 0  ; 用 0 填充到第 510 字节
        db      0x55, 0xaa  ; 引导扇区有效标志 55AA
