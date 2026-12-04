%include "asm_io.inc"

segment .data
    outmsg db "The sum of the array (1 to 100) is: ", 0

segment .bss
    array resd 100

segment .text
    global asm_main
asm_main:
    enter 0,0
    pusha

    ; Initialise array with numbers 1 to 100
    mov ecx, 100
    mov edi, array
    mov eax, 1
init_loop:
    mov [edi], eax
    add edi, 4
    inc eax
    loop init_loop

    ; Sum the array
    mov ecx, 100
    mov esi, array
    mov eax, 0
sum_loop:
    add eax, [esi]
    add esi, 4
    loop sum_loop

    mov ebx, eax        ; save sum in ebx

    mov eax, outmsg
    call print_string
    mov eax, ebx
    call print_int
    call print_nl

    popa
    mov eax, 0
    leave
    ret
