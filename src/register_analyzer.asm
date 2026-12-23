%include "io64.inc"

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    numbers     dq 10, 20, 30, 40, 50

    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss

    direct_first    resq 1
    indirect_first  resq 1
    indexed_third   resq 1
    second_value    resq 1
    third_value     resq 1
    fifth_value     resq 1

    zero_result     resq 1
    borrow_result   resw 1
    overflow_result resb 1

    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global CMAIN

CMAIN:
    push rbp
    mov rbp, rsp
    push rbx

    mov rax, [rel value_a]
    mov rbx, [rel value_b]
    mov rcx, [rel value_c]
    mov al,  [rel byte_data]
    mov dx,  [rel word_data] 
    nop

    mov rax, 0x123456789ABCDEF0
    nop

    mov al, 0x55
    nop

    mov ax, 0x1122
    nop

    mov eax, 0xAABBCCDD
    nop

    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
    nop


    mov rax, [rel numbers]
    mov [rel direct_first], rax

    lea rbx, [rel numbers]
    mov rax, [rbx]
    mov [rel indirect_first], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [rel indexed_third], rax

    mov rax, [rbx + 8]
    mov [rel second_value], rax

    mov rax, [rbx + rcx*8]
    mov [rel third_value], rax

    mov rax, [rbx + rcx*8 + 16]
    mov [rel fifth_value], rax
    nop


    mov rax, 25
    sub rax, 25
    nop
    mov [rel zero_result], rax

    mov ax, 3
    sub ax, 5
    nop
    mov [rel borrow_result], ax

    mov al, 127
    add al, 1
    nop
    mov [rel overflow_result], al


    mov al, [rel bit_a]
    and al, [rel bit_b]
    mov [rel and_result], al

    mov al, [rel bit_a]
    or al, [rel bit_b]
    mov [rel or_result], al

    mov al, [rel bit_a]
    xor al, [rel bit_b]
    mov [rel xor_result], al

    mov al, [rel bit_a]
    not al
    mov [rel not_result], al
    nop

    pop rbx
    pop rbp
    xor eax, eax
    ret
