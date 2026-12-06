; 02-linux-xor-crypt/macos/xorcrypt.asm
; macOS Intel x86-64 NASM (Mach-O, links libSystem via clang)

bits 64
default rel

extern _open
extern _read
extern _write
extern _close
extern _exit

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
    global _main

_main:
    push rbp
    mov rbp, rsp

    cmp rdi, 4
    jl .usage

    mov r12, [rsi + 8]          ; infile
    mov r13, [rsi + 16]         ; outfile
    mov r14, [rsi + 24]         ; key

    xor r15, r15
.klen:
    cmp byte [r14 + r15], 0
    je .klen_done
    inc r15
    jmp .klen
.klen_done:
    test r15, r15
    jz .usage

    mov rdi, r12
    xor esi, esi                ; O_RDONLY
    xor edx, edx
    call _open
    test eax, eax
    js .err
    mov r12d, eax               ; in_fd

    mov rdi, r13
    mov esi, 0x0601             ; macOS O_WRONLY(1) | O_CREAT(0x200) | O_TRUNC(0x400)
    mov edx, 0o644
    call _open
    test eax, eax
    js .err
    mov r13d, eax               ; out_fd

    xor rbx, rbx                ; key idx

.loop:
    mov edi, r12d
    lea rsi, [buf]
    mov edx, 4096
    call _read
    test rax, rax
    jle .done

    mov rcx, rax
    xor r10, r10
    lea r8, [buf]
.xor_byte:
    cmp r10, rcx
    jge .write_chunk
    mov al, [r8 + r10]
    xor al, [r14 + rbx]
    mov [r8 + r10], al
    inc r10
    inc rbx
    cmp rbx, r15
    jb .xor_byte
    xor rbx, rbx
    jmp .xor_byte

.write_chunk:
    mov edi, r13d
    lea rsi, [buf]
    mov rdx, rcx
    call _write
    jmp .loop

.done:
    mov edi, r12d
    call _close
    mov edi, r13d
    call _close

    mov edi, 1
    lea rsi, [ok_msg]
    mov edx, ok_len
    call _write
    xor edi, edi
    call _exit

.usage:
    mov edi, 2
    lea rsi, [usage_msg]
    mov edx, usage_len
    call _write
    mov edi, 1
    call _exit

.err:
    mov edi, 2
    lea rsi, [err_msg]
    mov edx, err_len
    call _write
    mov edi, 1
    call _exit
