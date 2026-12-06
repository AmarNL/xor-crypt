; 02-linux-xor-crypt/xorcrypt.asm
; Usage: ./xorcrypt <infile> <outfile> <key>
; Pure Linux x86-64 NASM (no libc, raw syscalls)

bits 64
default rel

section .data
    usage_msg db "Usage: xorcrypt <infile> <outfile> <key>", 10
    usage_len equ $ - usage_msg
    err_msg   db "Error: file open/create failed", 10
    err_len   equ $ - err_msg
    ok_msg    db "Done.", 10
    ok_len    equ $ - ok_msg

section .bss
    buf resb 4096

section .text
    global _start

_start:
    pop rcx                 ; argc
    cmp rcx, 4
    jl .usage

    pop rax                 ; argv[0]
    pop r12                 ; argv[1] = infile
    pop r13                 ; argv[2] = outfile
    pop r14                 ; argv[3] = key

    ; Compute key length in r15
    xor r15, r15
.klen:
    cmp byte [r14 + r15], 0
    je .klen_done
    inc r15
    jmp .klen
.klen_done:
    test r15, r15
    jz .usage

    ; Open infile: openat(-100, infile, O_RDONLY=0, 0)
    mov rax, 257
    mov rdi, -100
    mov rsi, r12
    xor rdx, rdx
    xor r10, r10
    syscall
    test rax, rax
    js .err
    mov r8, rax             ; r8 = in_fd

    ; Open outfile: openat(-100, outfile, O_WRONLY|O_CREAT|O_TRUNC = 0x241, 0644)
    mov rax, 257
    mov rdi, -100
    mov rsi, r13
    mov rdx, 0x241
    mov r10, 0o644
    syscall
    test rax, rax
    js .err
    mov r9, rax             ; r9 = out_fd

    xor rbx, rbx            ; rbx = key index

.loop:
    mov rax, 0              ; sys_read
    mov rdi, r8
    lea rsi, [buf]
    mov rdx, 4096
    syscall
    test rax, rax
    jle .done

    mov rcx, rax            ; bytes read
    xor r10, r10            ; buf index
.xor_byte:
    cmp r10, rcx
    jge .write_chunk
    mov al, [buf + r10]
    xor al, [r14 + rbx]
    mov [buf + r10], al
    inc r10
    inc rbx
    cmp rbx, r15
    jb .xor_byte
    xor rbx, rbx
    jmp .xor_byte

.write_chunk:
    mov rax, 1              ; sys_write
    mov rdi, r9
    lea rsi, [buf]
    mov rdx, rcx
    syscall
    jmp .loop

.done:
    mov rax, 3
    mov rdi, r8
    syscall
    mov rax, 3
    mov rdi, r9
    syscall

    mov rax, 1
    mov rdi, 1
    lea rsi, [ok_msg]
    mov rdx, ok_len
    syscall

    xor rdi, rdi
    jmp .exit

.usage:
    mov rax, 1
    mov rdi, 2
    lea rsi, [usage_msg]
    mov rdx, usage_len
    syscall
    mov rdi, 1
    jmp .exit

.err:
    mov rax, 1
    mov rdi, 2
    lea rsi, [err_msg]
    mov rdx, err_len
    syscall
    mov rdi, 1

.exit:
    mov rax, 60
    syscall
