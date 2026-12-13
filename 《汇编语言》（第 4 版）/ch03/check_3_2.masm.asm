; 王爽《汇编语言》（第 4 版）检测点 3.2 —— MASM 方言（jwasm -bin）
;
; 输出：reverse-ok

        .286  ; 允许 286 指令（如 shr al,4）

code    segment  ; 代码段开始
        org     7c00h  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）
        assume  cs:code, ds:code, es:code, ss:code  ; 声明各段分别对应 cs/ds/es/ss

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段
        mov     ss, ax  ; ss ← ax，栈段也用 0 段
        mov     sp, 7c00h  ; sp ← 7c00h，栈顶设在引导扇区开头

        mov     bx, 0  ; bx ← 0
        mov     cx, 8  ; cx ← 8
push_loop:  ; 标号 push_loop：下面这段的入口
        mov     ax, src[bx]  ; ax ← src[bx]
        push    ax  ; ax 压栈（先保存，打印会破坏 ax）
        add     bx, 2  ; bx ← bx + 2
        loop    push_loop  ; cx 减 1，非 0 就跳到 push_loop

        mov     si, 07bf0h  ; si ← 07bf0h
        mov     di, offset dst  ; di ← offset dst
        mov     cx, 8  ; cx ← 8
copy_loop:  ; 标号 copy_loop：下面这段的入口
        mov     ax, [si]  ; ax ← [si]
        mov     [di], ax  ; [di] ← ax
        add     si, 2  ; si ← si + 2
        add     di, 2  ; di ← di + 2
        loop    copy_loop  ; cx 减 1，非 0 就跳到 copy_loop

        mov     si, offset dst  ; si ← offset dst
        mov     di, offset src+14  ; di ← offset src+14
        mov     cx, 8  ; cx ← 8
check_loop:  ; 标号 check_loop：下面这段的入口
        mov     ax, [si]  ; ax ← [si]
        cmp     ax, [di]  ; 比较 ax 与 [di]，只影响标志位
        jne     bad  ; 不相等（ZF=0）则跳到 bad
        add     si, 2  ; si ← si + 2
        sub     di, 2  ; di ← di - 2
        loop    check_loop  ; cx 减 1，非 0 就跳到 check_loop
        mov     si, offset msg_ok  ; si ← offset msg_ok
        jmp     print  ; 跳到 print
bad:  ; 标号 bad：下面这段的入口
        mov     si, offset msg_bad  ; si ← offset msg_bad
print:  ; 标号 print：下面这段的入口
        call    puts  ; 调用 puts，返回地址压栈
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

src     dw      1, 2, 3, 4, 5, 6, 7, 8  ; 字节数据
dst     dw      8 dup (0)  ; 清零的缓冲区
msg_ok  db      'reverse-ok', 0  ; 字符串常量（以 0 结尾）
msg_bad db      'reverse-bad', 0  ; 字符串常量（以 0 结尾）

        db      510-($-start) dup (0)  ; 用 0 填充到第 510 字节
        db      055h, 0aah  ; 引导扇区有效标志 55AA

code    ends  ; 代码段结束
        end     start  ; 汇编到此结束，入口标号是 start
