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
    res_direct      resq 1
    res_indirect    resq 1
    res_based_idx   resq 1
    res_elem1       resq 1
    res_elem2       resq 1
    res_elem4       resq 1
    
    res_and     resb 1
    res_or      resb 1
    res_xor     resb 1
    res_not     resb 1

section .text
    global main

main:
    mov rbp, rsp
    
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]
    
    mov rax, 0x123456789ABCDEF0
    mov al,  0x55
    mov ax,  0x1122
    mov eax, 0xAABBCCDD
    
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234
    
    mov rax, [numbers]
    mov [res_direct], rax
    
    lea rbx, [numbers]
    mov rax, [rbx]
    mov [res_indirect], rax
    
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [res_based_idx], rax
    mov rax, [rbx + 8]     
    mov [res_elem1], rax
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]  
    mov [res_elem2], rax
    mov rax, [rbx + 32]            
    mov [res_elem4], rax
    
    mov rax, 25
    sub rax, 25
    mov ax, 3
    sub ax, 5
    mov al, 127
    add al, 1
    
    mov al, [bit_a]
    and al, [bit_b]
    mov [res_and], al
    
    mov al, [bit_a]
    or  al, [bit_b]
    mov [res_or], al
    
    mov al, [bit_a]
    xor al, [bit_b]
    mov [res_xor], al

    mov al, [bit_a]
    not al
    mov [res_not], al

    xor eax, eax
    ret