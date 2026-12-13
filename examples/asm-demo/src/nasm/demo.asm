; demo.asm -- NASM variant of the asm-demo program (Linux x86-64).
;
; Prints the same text as the MASM and GAS variants, computes
; 1 + 2 + ... + 100 and 10!, and exits with status 0.

        bits 64
        default rel

        section .rodata
banner:      db "asm-demo: x86_64", 10, "sum(1..100) = "
banner_len   equ $ - banner
mid:         db 10, "fact(10) = "
mid_len      equ $ - mid
eol:         db 10
eol_len      equ 1

        section .bss
buf:         resb 32

        section .text
        global main

main:
        lea     rsi, [banner]
        mov     rdx, banner_len
        call    write_out

        xor     eax, eax                ; sum = 0
        mov     ecx, 100
.sum_loop:
        add     rax, rcx
        dec     ecx
        jnz     .sum_loop
        call    put_u64

        lea     rsi, [mid]
        mov     rdx, mid_len
        call    write_out

        mov     eax, 1                  ; fact = 1
        mov     ecx, 10
.fact_loop:
        imul    rax, rcx
        dec     ecx
        jnz     .fact_loop
        call    put_u64

        lea     rsi, [eol]
        mov     rdx, eol_len
        call    write_out

        xor     edi, edi                ; exit(0)
        mov     eax, 60
        syscall

; rsi = buffer, rdx = length
write_out:
        mov     eax, 1                  ; write(1, rsi, rdx)
        mov     edi, 1
        syscall
        ret

; rax = unsigned value
put_u64:
        lea     rdi, [buf + 31]
        mov     byte [rdi], 0
        mov     r8, 10
.digits:
        xor     edx, edx
        div     r8                      ; rdx:rax / 10 -> rax = quotient, rdx = digit
        add     dl, '0'
        dec     rdi
        mov     [rdi], dl
        test    rax, rax
        jnz     .digits
        lea     rdx, [buf + 31]
        sub     rdx, rdi                ; length = end - first digit
        mov     rsi, rdi
        jmp     write_out

        section .note.GNU-stack noalloc noexec nowrite progbits
