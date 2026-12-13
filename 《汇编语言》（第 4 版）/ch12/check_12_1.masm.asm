; 王爽《汇编语言》（第 4 版）检测点 12.1 —— MASM 方言（jwasm -bin）
;
; 输出：divide error!

        .286  ; 允许 286 指令（如 shr al,4）

code    segment  ; 代码段开始
        org     7c00h  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）
        assume  cs:code, ds:code, es:code, ss:code  ; 声明各段分别对应 cs/ds/es/ss

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     word ptr ds:[0], offset div0  ; word ptr ds:[0] ← offset div0
        mov     word ptr ds:[2], cs  ; word ptr ds:[2] ← cs

        mov     ax, 1  ; ax ← 1
        xor     bx, bx  ; bx 清零
        div     bx  ; ax ÷ bx，商在 ax、余数在 dx

        jmp     quit  ; 跳到 quit（结束程序）

div0    proc  ; 子程序 div0 开始
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        push    si  ; si 压栈
        mov     si, offset msg  ; si ← offset msg
        call    puts  ; 调用 puts，返回地址压栈
        call    newline  ; 调用 newline，返回地址压栈
        mov     bx, 1  ; bx ← 1
        pop     si  ; si 出栈
        pop     ax  ; ax 出栈
        iret  ; 中断返回：依次弹出 ip、cs、flags
div0    endp  ; 子程序 div0 结束

puts    proc  ; 子程序 puts 开始
        lodsb  ; 取 ds:si 一个字节到 al，si 加 1
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jz      puts_done  ; 结果为零（ZF=1）则跳到 puts_done
        out     0e9h, al  ; 把 al 送到端口 0e9h
        jmp     puts  ; 跳到 puts
puts_done:  ; 标号 puts_done：下面这段的入口
        ret  ; 返回调用者（弹出返回地址）
puts    endp  ; 子程序 puts 结束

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

msg     db      'divide error!', 0  ; 字符串常量（以 0 结尾）

        db      510-($-start) dup (0)  ; 用 0 填充到第 510 字节
        db      055h, 0aah  ; 引导扇区有效标志 55AA

code    ends  ; 代码段结束
        end     start  ; 汇编到此结束，入口标号是 start
