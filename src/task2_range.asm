
; File: task2_range.asm 
; So it initialise an array with numbers 1 to 100 and prompts the user for a start and end range, validate the input and sums that specific range of elements

%include "asm_io.inc"       ;include standard I/O macros for printing/reading[cite: 48,50]

segment .data
    prompt_start db "Enter start of range (1-100): ", 0
    prompt_end   db "Enter end of range (1-100): ", 0
    outmsg       db "The sum of the specified range is: ", 0
    err_msg      db "Error: Invalid range! Must be 1 <= start <= end <= 100.", 0

segment .bss                    ; BSS segment for unreserved/uninitialised memory[cite: 39]
   array     resd 100          ; Reserve space for 100 4-byte integers (doublewords)
    start_val resd 1            ; Reserve space for user's start choice
    end_val   resd 1            ; Reserve space for user's end choice

segment .text                   ; Text segment where code instructions live[cite: 39, 41]
    global asm_main             ; Make asm_main visible to the C driver[cite: 41, 65]

asm_main:
    enter 0,0                   ; Set up stack frame for function call[cite: 43]
    pusha                       ; Save all general-purpose registers[cite: 43]

    ; --- Step 1: Initialize array with numbers 1 to 100 ---
    mov ecx, 100                ; Set loop counter (ECX) to 100 iterations[cite: 26, 38]
    mov edi, array              ; Point EDI register to the start of our array
    mov eax, 1                  ; Start value at 1
init_loop:
    mov [edi], eax              ; Store the current value of EAX into the array element
    add edi, 4                  ; Move memory pointer forward by 4 bytes (size of dword)
    inc eax                     ; Increment number (1, 2, 3...)
    loop init_loop              ; Repeat 100 times (automatically decrements ECX)

    ; --- Step 2: Get start and end range from the user ---
    mov eax, prompt_start       ; Load prompt string address into EAX[cite: 53]
    call print_string           ; Print the prompt string to screen[cite: 49, 53]
    call read_int               ; Read user integer into EAX[cite: 53]
    mov [start_val], eax        ; Save user's input into start_val memory

    mov eax, prompt_end         ; Load second prompt string address[cite: 53]
    call print_string           ; Print the prompt string to screen[cite: 49, 53]
    call read_int               ; Read user integer into EAX[cite: 53]
    mov [end_val], eax          ; Save user's input into end_val memory

    ; --- Step 3: Validate the range: 1 <= start <= end <= 100 ---
    mov eax, [start_val]        ; Get start value
    cmp eax, 1                  ; Compare start with 1[cite: 27]
    jl invalid_range            ; If start < 1, jump to error handling[cite: 27, 31]
    cmp eax, 100                ; Compare start with 100[cite: 27]
    jg invalid_range            ; If start > 100, jump to error handling[cite: 27, 31]

    mov ebx, [end_val]          ; Get end value
    cmp ebx, 1                  ; Compare end with 1[cite: 27]
    jl invalid_range            ; If end < 1, jump to error handling[cite: 27, 31]
    cmp ebx, 100                ; Compare end with 100[cite: 27]
    jg invalid_range            ; If end > 100, jump to error handling[cite: 27, 31]

    cmp eax, ebx                ; Compare start and end (sets CPU flags)[cite: 27]
    jg invalid_range            ; If start > end, jump to error handling[cite: 27, 31]

    ; --- Step 4: Calculate total elements and sum the range ---
    ; Formula: Number of elements (ECX) = end - start + 1
    mov ecx, ebx
    sub ecx, eax
    inc ecx

    ; Calculate memory offset: (start - 1) * 4 bytes per integer
    dec eax
    shl eax, 2                  ; Multiply index by 4 (shift left by 2 bits)
    mov esi, array              ; Point ESI to base address of array
    add esi, eax                ; Shift ESI pointer to the exact starting element

    ; Loop to sum elements in the user's range
    mov eax, 0                  ; Initialize sum accumulator to 0
sum_range_loop:
    add eax, [esi]              ; Add current array element value to sum in EAX
    add esi, 4                  ; Point ESI to the next array element (+4 bytes)
    loop sum_range_loop         ; Loop for the calculated number of elements

    ; --- Step 5: Output the result ---
    mov ebx, eax                ; Temporarily backup sum into EBX
    mov eax, outmsg             ; Load output message string[cite: 53]
    call print_string           ; Print message to screen[cite: 49, 53]
    mov eax, ebx                ; Restore sum into EAX
    call print_int              ; Print the calculated integer sum[cite: 49]
    call print_nl               ; Print a newline character[cite: 49, 53]
    jmp end_prog                ; Jump past error handler to finish[cite: 31]

invalid_range:
    ; Error handler if input check fails
    mov eax, err_msg            ; Load error message string[cite: 53]
    call print_string           ; Print error message[cite: 49, 53]
    call print_nl               ; Print newline[cite: 49, 53]

end_prog:
    popa                        ; Restore all general-purpose registers[cite: 43]
    mov eax, 0                  ; Set return exit status to 0[cite: 43]
    leave                       ; Clean up stack frame[cite: 43]
    ret                         ; Return control back to the C driver[cite: 43, 65]
