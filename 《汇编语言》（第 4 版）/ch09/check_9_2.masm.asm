; 王爽《汇编语言》（第 4 版）检测点 9.2 / 实验 9 —— MASM 方言（jwasm -bin）
;
; 输出：dx=0005

        .286  ; 允许 286 指令（如 shr al,4）

code    segment  ; 代码段开始
        org     7c00h  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）
        assume  cs:code, ds:code, es:code, ss:code  ; 声明各段分别对应 cs/ds/es/ss

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     bx, offset buf  ; bx ← offset buf
        mov     cx, 16  ; cx ← 16
scan_loop:  ; 标号 scan_loop：下面这段的入口
        cmp     byte ptr [bx], 0  ; 比较 byte ptr [bx] 与 0，只影响标志位
        je      found  ; 相等（ZF=1）则跳到 found
        inc     bx  ; bx ← bx + 1
        loop    scan_loop  ; cx 减 1，非 0 就跳到 scan_loop
        mov     dx, 0ffffh  ; dx ← 0ffffh
        jmp     print  ; 跳到 print
found:  ; 标号 found：下面这段的入口
        mov     dx, bx  ; dx ← bx
        sub     dx, offset buf  ; dx ← dx - offset buf
print:  ; 标号 print：下面这段的入口
        push    dx  ; dx 压栈
        mov     si, offset msg  ; si ← offset msg
        call    puts  ; 调用 puts，返回地址压栈
        pop     ax  ; ax 出栈
        call    puthex16  ; 调用 puthex16，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        jmp     quit  ; 跳到 quit（结束程序）

puts    proc  ; 子程序 puts 开始
        lodsb  ; 取 ds:si 一个字节到 al，si 加 1
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  ; 结果为零（ZF=1）则跳到 puts_done
        out     0e9h, al  ; 把 al 送到端口 0e9h
        jmp     puts  ; 跳到 puts
puts_done:  ; 标号 puts_done：下面这段的入口
        ret  ; 返回调用者（弹出返回地址）
puts    endp  ; 子程序 puts 结束

puthex16 proc  ; 子程序 puthex16 开始
        push    bx  ; bx 压栈
        mov     bx, ax  ; bx ← ax
        mov     al, bh  ; al ← bh
        call    puthex8  ; 调用 puthex8，返回地址压栈
        mov     al, bl  ; al ← bl
        call    puthex8  ; 调用 puthex8，返回地址压栈
        pop     bx  ; bx 出栈
        ret  ; 返回调用者（弹出返回地址）
puthex16 endp  ; 子程序 puthex16 结束

puthex8 proc  ; 子程序 puthex8 开始
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        shr     al, 4  ; al 逻辑右移 4 位
        call    putnib  ; 调用 putnib，返回地址压栈
        pop     ax  ; ax 出栈
        and     al, 0fh  ; al ← al & 0fh
        call    putnib  ; 调用 putnib，返回地址压栈
        ret  ; 返回调用者（弹出返回地址）
puthex8 endp  ; 子程序 puthex8 结束

putnib  proc  ; 子程序 putnib 开始
        and     al, 0fh  ; al ← al & 0fh
        add     al, '0'  ; al ← al + '0'
        cmp     al, '9'  ; 比较 al 与 '9'，只影响标志位
        jbe     putnib_out  ; 无符号小于等于（CF=1 或 ZF=1）则跳到 putnib_out
        add     al, 7  ; al ← al + 7
putnib_out:  ; 标号 putnib_out：下面这段的入口
        out     0e9h, al  ; 把 al 送到端口 0e9h
        ret  ; 返回调用者（弹出返回地址）
putnib  endp  ; 子程序 putnib 结束

newline proc  ; 子程序 newline 开始
        mov     al, 10  ; al ← 10
        out     0e9h, al  ; 把 al 送到端口 0e9h
        ret  ; 返回调用者（弹出返回地址）
newline endp  ; 子程序 newline 结束

quit    proc  ; 子程序 quit 开始
        mov     al, 010h  ; al ← 010h
        out     0f4h, al  ; 把 al 送到端口 0f4h
hang:  ; 标号 hang：下面这段的入口
        jmp     hang  ; 跳到 hang
quit    endp  ; 子程序 quit 结束

msg     db      'dx=', 0  ; 字符串常量（以 0 结尾）
buf     db      1, 2, 3, 4, 5, 0, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16  ; 字节数据

        db      510-($-start) dup (0)  ; 用 0 填充到第 510 字节
        db      055h, 0aah  ; 引导扇区有效标志 55AA

code    ends  ; 代码段结束
        end     start  ; 汇编到此结束，入口标号是 start
