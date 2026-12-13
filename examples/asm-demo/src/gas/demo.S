# demo.S -- GAS variant of the asm-demo program (Linux x86-64, AT&T syntax).
#
# Prints the same text as the MASM and NASM variants, computes
# 1 + 2 + ... + 100 and 10!, and exits with status 0.

        .section .rodata
banner:
        .ascii "asm-demo: x86_64\nsum(1..100) = "
        .equ banner_len, . - banner
mid:
        .ascii "\nfact(10) = "
        .equ mid_len, . - mid
eol:
        .byte 10
        .equ eol_len, 1

        .section .bss
        .lcomm buf, 32

        .text
        .globl main
        .type main, @function
main:
        lea     banner(%rip), %rsi
        mov     $banner_len, %rdx
        call    write_out

        xor     %eax, %eax              # sum = 0
        mov     $100, %ecx
.Lsum_loop:
        add     %rcx, %rax
        dec     %ecx
        jnz     .Lsum_loop
        call    put_u64

        lea     mid(%rip), %rsi
        mov     $mid_len, %rdx
        call    write_out

        mov     $1, %eax                # fact = 1
        mov     $10, %ecx
.Lfact_loop:
        imul    %rcx, %rax
        dec     %ecx
        jnz     .Lfact_loop
        call    put_u64

        lea     eol(%rip), %rsi
        mov     $eol_len, %rdx
        call    write_out

        xor     %edi, %edi              # exit(0)
        mov     $60, %eax
        syscall
        .size main, . - main

# rsi = buffer, rdx = length
        .type write_out, @function
write_out:
        mov     $1, %eax                # write(1, rsi, rdx)
        mov     $1, %edi
        syscall
        ret
        .size write_out, . - write_out

# rax = unsigned value
        .type put_u64, @function
put_u64:
        lea     buf+31(%rip), %rdi
        movb    $0, (%rdi)
        mov     $10, %r8
.Ldigits:
        xor     %edx, %edx
        div     %r8                     # rdx:rax / 10 -> rax = quotient, rdx = digit
        add     $48, %dl
        dec     %rdi
        mov     %dl, (%rdi)
        test    %rax, %rax
        jnz     .Ldigits
        lea     buf+31(%rip), %rdx
        sub     %rdi, %rdx              # length = end - first digit
        mov     %rdi, %rsi
        jmp     write_out
        .size put_u64, . - put_u64

        .section .note.GNU-stack,"",@progbits
