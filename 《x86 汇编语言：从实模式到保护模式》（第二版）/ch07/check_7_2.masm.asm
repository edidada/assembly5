; 李忠《x86 汇编语言：从实模式到保护模式》（第二版）检测点 7.2 / 实验 7 —— MASM 方言（jwasm -bin）
;
; 输出：pos=07 neg=06

        .286  ; 允许 286 指令（如 shr al,4）

code    segment  ; 代码段开始
        org     7c00h  ; 按 0000:7C00 编址（BIOS 把引导扇区装到这里）
        assume  cs:code, ds:code, es:code, ss:code  ; 声明各段分别对应 cs/ds/es/ss

start:  ; 标号 start：下面这段的入口
        xor     ax, ax  ; ax 清零
        mov     ds, ax  ; ds ← ax，让 ds 指向 0 段

        mov     byte ptr [posc], 0  ; byte ptr [posc] ← 0
        mov     byte ptr [negc], 0  ; byte ptr [negc] ← 0

        mov     bx, offset data1  ; bx ← offset data1
        mov     cx, 6  ; cx ← 6
loop1:  ; 标号 loop1：下面这段的入口
        mov     al, [bx]  ; al ← [bx]
        test    al, al  ; 测试 al 自身，为 0 则 ZF=1
        jns     pos1  ; 结果非负（SF=0）则跳到 pos1
        inc     byte ptr [negc]  ; byte ptr [negc] ← byte ptr [negc] + 1
        jmp     next1  ; 跳到 next1
pos1:  ; 标号 pos1：下面这段的入口
        inc     byte ptr [posc]  ; byte ptr [posc] ← byte ptr [posc] + 1
next1:  ; 标号 next1：下面这段的入口
        inc     bx  ; bx ← bx + 1
        loop    loop1  ; cx 减 1，非 0 就跳到 loop1

        mov     bx, offset data2  ; bx ← offset data2
        mov     cx, 7  ; cx ← 7
loop2:  ; 标号 loop2：下面这段的入口
        mov     ax, [bx]  ; ax ← [bx]
        test    ax, ax  ; 测试 ax 自身，看符号位 SF
        jns     pos2  ; 结果非负（SF=0）则跳到 pos2
        inc     byte ptr [negc]  ; byte ptr [negc] ← byte ptr [negc] + 1
        jmp     next2  ; 跳到 next2
pos2:  ; 标号 pos2：下面这段的入口
        inc     byte ptr [posc]  ; byte ptr [posc] ← byte ptr [posc] + 1
next2:  ; 标号 next2：下面这段的入口
        add     bx, 2  ; bx ← bx + 2
        loop    loop2  ; cx 减 1，非 0 就跳到 loop2

        mov     si, offset msg_pos  ; si ← offset msg_pos
        call    puts  ; 调用 puts，返回地址压栈
        mov     al, [posc]  ; al ← [posc]
        call    puthex8  ; 调用 puthex8，返回地址压栈
        mov     si, offset msg_neg  ; si ← offset msg_neg
        call    puts  ; 调用 puts，返回地址压栈
        mov     al, [negc]  ; al ← [negc]
        call    puthex8  ; 调用 puthex8，返回地址压栈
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

posc    db      0  ; 字节数据
negc    db      0  ; 字节数据
msg_pos db      'pos=', 0  ; 字符串常量（以 0 结尾）
msg_neg db      ' neg=', 0  ; 字符串常量（以 0 结尾）
data1   db      05h, 30h, 80h, 0a0h, 0ffh, 0f0h  ; 字节数据
data2   dw      90h, 0a0h, 1235h, 2fh, 0c0h, 0fff0h, 0c5bch  ; 字节数据

        db      510-($-start) dup (0)  ; 用 0 填充到第 510 字节
        db      055h, 0aah  ; 引导扇区有效标志 55AA

code    ends  ; 代码段结束
        end     start  ; 汇编到此结束，入口标号是 start
