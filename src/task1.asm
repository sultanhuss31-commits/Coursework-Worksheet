%include "asm_io.inc"

segment .data
    integer1 dd 15      ; first integer (15)
    integer2 dd 6       ; second integer (6)

segment .bss
    result resd 1       ; space to store result

segment .text
    global asm_main
asm_main:
    enter 0,0
    pusha

    mov eax, [integer1] ; load integer1 into eax
    add eax, [integer2] ; add integer2 to eax
    mov [result], eax   ; store sum in result
    call print_int      ; print the sum in eax
    call print_nl       ; print a new line

    popa
    mov eax, 0
    leave
    ret