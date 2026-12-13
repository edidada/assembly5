; demo.asm -- MASM variant of the asm-demo program (Windows x86-64, ml64).
;
; Prints the same text as the NASM and GAS variants, computes
; 1 + 2 + ... + 100 and 10!, and exits with status 0.
;
; Built without the C runtime: the entry point is "main" (/ENTRY:main),
; output goes through WriteFile and the process ends with ExitProcess.

option casemap:none

STD_OUTPUT_HANDLE   equ -11

extern GetStdHandle:proc
extern WriteFile:proc
extern ExitProcess:proc

.data
banner      db "asm-demo: x86_64", 13, 10
            db "sum(1..100) = "
banner_len  equ $ - banner
mid         db 13, 10, "fact(10) = "
mid_len     equ $ - mid
eol         db 13, 10
eol_len     equ $ - eol

.data?
buf         db 32 dup (?)

.code

; write_out -- rcx = buffer, edx = length
write_out proc
        push    rbx
        push    rsi
        push    rdi
        sub     rsp, 30h                ; shadow space + 5th argument slot

        mov     rbx, rcx                ; buffer
        mov     esi, edx                ; length

        mov     ecx, STD_OUTPUT_HANDLE
        call    GetStdHandle
        mov     rcx, rax                ; hFile

        mov     rdx, rbx                ; lpBuffer
        mov     r8d, esi                ; nNumberOfBytesToWrite
        lea     r9, [rsp + 28h]         ; lpNumberOfBytesWritten
        mov     qword ptr [rsp + 20h], 0 ; lpOverlapped = NULL
        call    WriteFile

        add     rsp, 30h
        pop     rdi
        pop     rsi
        pop     rbx
        ret
write_out endp

; put_u64 -- rax = unsigned value
put_u64 proc
        push    rbx
        push    rdi
        sub     rsp, 28h

        lea     rbx, [buf + 31]
        mov     byte ptr [rbx], 0
        mov     rdi, 10
u64_digits:
        xor     edx, edx
        div     rdi                     ; rdx:rax / 10 -> rax = quotient, rdx = digit
        add     dl, '0'
        dec     rbx
        mov     byte ptr [rbx], dl
        test    rax, rax
        jnz     u64_digits

        lea     rdx, [buf + 31]
        sub     rdx, rbx                ; length = end - first digit
        mov     rcx, rbx
        call    write_out

        add     rsp, 28h
        pop     rdi
        pop     rbx
        ret
put_u64 endp

main proc
        and     rsp, -16
        sub     rsp, 32

        lea     rcx, [banner]
        mov     edx, banner_len
        call    write_out

        xor     eax, eax                ; sum = 0
        mov     ecx, 100
sum_loop:
        add     rax, rcx
        dec     ecx
        jnz     sum_loop
        call    put_u64

        lea     rcx, [mid]
        mov     edx, mid_len
        call    write_out

        mov     eax, 1                  ; fact = 1
        mov     ecx, 10
fact_loop:
        imul    rax, rcx
        dec     ecx
        jnz     fact_loop
        call    put_u64

        lea     rcx, [eol]
        mov     edx, eol_len
        call    write_out

        xor     ecx, ecx
        call    ExitProcess
main endp

end
