%include "asm_io.inc"

segment .data
    prompt_name db "Enter your name: ", 0
    prompt_num  db "Enter number of times (51-99): ", 0
    welcome_msg db "Welcome, ", 0
    err_small   db "Error: Number is too small (must be > 50).", 0
    err_large   db "Error: Number is too large (must be < 100).", 0

segment .bss
    name resb 100
    count resd 1

segment .text
    global asm_main
asm_main:
    enter 0,0
    pusha

    mov eax, prompt_name
    call print_string

    mov edi, name
read_name_loop:
    call read_char
    cmp al, 10          ; check for Enter key
    je done_reading_name
    mov [edi], al
    inc edi
    jmp read_name_loop
done_reading_name:
    mov byte [edi], 0   ; end the string

    mov eax, prompt_num
    call print_string
    call read_int
    mov [count], eax

    cmp eax, 50
    jle too_small
    cmp eax, 100
    jge too_large

    mov ecx, [count]
print_loop:
    mov eax, welcome_msg
    call print_string
    mov eax, name
    call print_string
    call print_nl
    loop print_loop
    jmp end_prog

too_small:
    mov eax, err_small
    call print_string
    call print_nl
    jmp end_prog

too_large:
    mov eax, err_large
    call print_string
    call print_nl

end_prog:
    popa
    mov eax, 0
    leave
    ret