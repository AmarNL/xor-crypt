; 02-linux-xor-crypt/windows/xorcrypt.asm
; Usage: xorcrypt.exe <infile> <outfile> <key>
; Pure Windows x64 NASM (no libc, Win32 APIs only)

bits 64
default rel

extern GetCommandLineA
extern GetStdHandle
extern CreateFileA
extern ReadFile
extern WriteFile
extern CloseHandle
extern ExitProcess

section .data
    usage_msg db "Usage: xorcrypt.exe <infile> <outfile> <key>", 13, 10
    usage_len equ $ - usage_msg
    err_msg   db "Error: file open/create failed", 13, 10
    err_len   equ $ - err_msg
    ok_msg    db "Done.", 13, 10
    ok_len    equ $ - ok_msg

section .bss
    buf      resb 4096
    inpath   resb 260
    outpath  resb 260
    keybuf   resb 260
    bytesrw  resd 1
    hstdout  resq 1
    hstderr  resq 1

section .text
    global main

next_arg:
    xor rax, rax
.skip_ws:
    mov dl, [rsi]
    test dl, dl
    jz .done
    cmp dl, ' '
    je .adv_ws
    cmp dl, 9
    je .adv_ws
    jmp .check_quote
.adv_ws:
    inc rsi
    jmp .skip_ws
.check_quote:
    cmp dl, '"'
    jne .unquoted
    inc rsi
.q_loop:
    mov dl, [rsi]
    test dl, dl
    jz .done
    cmp dl, '"'
    je .q_end
    cmp rax, 259
    jge .q_skip
    mov [rdi + rax], dl
    inc rax
.q_skip:
    inc rsi
    jmp .q_loop
.q_end:
    inc rsi
    jmp .done
.unquoted:
    mov dl, [rsi]
    test dl, dl
    jz .done
    cmp dl, ' '
    je .done
    cmp dl, 9
    je .done
    cmp rax, 259
    jge .u_skip
    mov [rdi + rax], dl
    inc rax
.u_skip:
    inc rsi
    jmp .unquoted
.done:
    mov byte [rdi + rax], 0
    ret

main:
    sub rsp, 56

    mov ecx, -11
    call GetStdHandle
    mov [hstdout], rax

    mov ecx, -12
    call GetStdHandle
    mov [hstderr], rax

    call GetCommandLineA
    mov rsi, rax
    lea rdi, [inpath]
    call next_arg               ; skip argv[0]
    lea rdi, [inpath]
    call next_arg               ; argv[1] = infile
    test rax, rax
    jz .usage
    lea rdi, [outpath]
    call next_arg               ; argv[2] = outfile
    test rax, rax
    jz .usage
    lea rdi, [keybuf]
    call next_arg               ; argv[3] = key
    test rax, rax
    jz .usage
    mov r15, rax                ; r15 = key length

    ; Open infile (OPEN_EXISTING = 3)
    lea rcx, [inpath]
    mov edx, 0x80000000         ; GENERIC_READ
    mov r8d, 1                  ; FILE_SHARE_READ
    xor r9d, r9d
    mov qword [rsp + 32], 3
    mov qword [rsp + 40], 0x80
    mov qword [rsp + 48], 0
    call CreateFileA
    cmp rax, -1
    je .err
    mov r12, rax                ; r12 = hIn

    ; Create outfile (CREATE_ALWAYS = 2)
    lea rcx, [outpath]
    mov edx, 0x40000000         ; GENERIC_WRITE
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rsp + 32], 2
    mov qword [rsp + 40], 0x80
    mov qword [rsp + 48], 0
    call CreateFileA
    cmp rax, -1
    je .err
    mov r13, rax                ; r13 = hOut

    xor rbx, rbx                ; rbx = key index

.loop:
    mov rcx, r12
    lea rdx, [buf]
    mov r8d, 4096
    lea r9, [bytesrw]
    mov qword [rsp + 32], 0
    call ReadFile
    test eax, eax
    jz .done
    mov r14d, [bytesrw]
    test r14d, r14d
    jz .done

    xor r10, r10
    lea r8, [buf]
    lea r11, [keybuf]
.xor_byte:
    cmp r10, r14
    jge .write_chunk
    mov al, [r8 + r10]
    xor al, [r11 + rbx]
    mov [r8 + r10], al
    inc r10
    inc rbx
    cmp rbx, r15
    jb .xor_byte
    xor rbx, rbx
    jmp .xor_byte

.write_chunk:
    mov rcx, r13
    lea rdx, [buf]
    mov r8d, r14d
    lea r9, [bytesrw]
    mov qword [rsp + 32], 0
    call WriteFile
    jmp .loop

.done:
    mov rcx, r12
    call CloseHandle
    mov rcx, r13
    call CloseHandle

    mov rcx, [hstdout]
    lea rdx, [ok_msg]
    mov r8d, ok_len
    lea r9, [bytesrw]
    mov qword [rsp + 32], 0
    call WriteFile

    xor ecx, ecx
    call ExitProcess

.usage:
    mov rcx, [hstderr]
    lea rdx, [usage_msg]
    mov r8d, usage_len
    lea r9, [bytesrw]
    mov qword [rsp + 32], 0
    call WriteFile
    mov ecx, 1
    call ExitProcess

.err:
    mov rcx, [hstderr]
    lea rdx, [err_msg]
    mov r8d, err_len
    lea r9, [bytesrw]
    mov qword [rsp + 32], 0
    call WriteFile
    mov ecx, 1
    call ExitProcess
