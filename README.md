# Coursework-Worksheet
## Task 1: Basic Assembly and C Driver Integration

### Task 1.1: Hardcoded Arithmetic (`task1.asm`)
**Implementation Details:**
The goal of this program was to add two integers stored in global memory and output the result using a C driver. It defines two integers (`15` and `6`) in the `.data` segment. Inside `asm_main`, it loads the first integer into the `eax` register, uses the `add` instruction to add the second integer, and outputs the sum (`21`) using the `print_int` macro.

**Core Logic Snippet:**
```nasm
mov eax, [integer1] ; load integer1 (15) into eax
add eax, [integer2] ; add integer2 (6) to eax
mov [result], eax   ; store sum in result
call print_int      ; print the sum (21) in eax

### Task 1.2: Dynamic I/O Assembly (`task1_2.asm`)
**Implementation Details:**
Unlike the first program, `task1_2.asm` introduces dynamic user interaction. It uses the `print_string` macro to prompt the user and `read_int` to take integers directly from the keyboard. The program calculates the sum of the two inputted values and prints a fully formatted result string.

**Core Logic Snippet:**
```nasm
mov eax, prompt1     ; load the prompt string pointer
call print_string    ; print "Enter a number: "
call read_int        ; read the user's integer from the keyboard
mov [input1], eax    ; store the input in memory

### Task 2.1: Welcome Loop and Input Validation
**Implementation Details:**
This program reads a user's name character-by-character and prompts for an integer between 51 and 99. It validates the input range using `cmp` alongside conditional jumps (`jle` for less-than-or-equal and `jge` for greater-than-or-equal). If the input is valid, the program loads the number into the `ecx` register and utilizes the `loop` instruction to repeatedly print the welcome message until the counter hits zero.

**Core Logic Snippet:**
```nasm
mov ecx, [count]       ; set loop counter in ecx
print_loop:
    mov eax, welcome_msg
    call print_string  ; print "Welcome, "
    mov eax, name
    call print_string  ; print the user's name
    call print_nl
   loop print_loop    ; decrement ecx and jump back if not zero

### Task 2.2: Array Initialization and Summation
**Implementation Details:**
This program demonstrates memory management and pointer arithmetic by initializing an array of 100 integers (values 1 through 100) and calculating their total sum. It uses the `ecx` register to manage the 100-iteration loops. To navigate the array, it uses memory pointers (`edi` for writing, `esi` for reading) and adds 4 bytes to the pointer during each iteration to correctly step through the 32-bit integers.

**Core Logic Snippet:**
```nasm
    mov ecx, 100       ; set loop counter to 100
    mov esi, array     ; point esi to the start of the array
    mov eax, 0         ; clear eax to hold the running sum
sum_loop:
    add eax, [esi]     ; add the current array element to the sum
    add esi, 4         ; move the pointer forward by 4 bytes (1 doubleword)
    loop sum_loop      ; decrement ecx and repeat until 0

 ### Task 2.3: Array Range Summation and Validation
**Implementation Details:**
This program initializes a 100-element integer array and prompts the user for a specific start and end range to sum. It validates the user input to ensure both values fall between 1 and 100, and that the start value does not exceed the end value, utilizing `cmp`, `jl`, and `jg` instructions. To sum the precise range, the program calculates the correct memory offset by subtracting 1 from the start index and multiplying by 4 (using a bitwise left shift, `shl eax, 2`) to advance the `esi` pointer directly to the target element.

**Core Logic Snippet:** 
```nasm
    ; Calculate memory offset: (start - 1) * 4 bytes per integer
    dec eax
    shl eax, 2            ; Multiply index by 4 (shift left by 2 bits)
    mov esi, array        ; Point ESI to base address of array
    add esi, eax          ; Shift ESI pointer to the exact starting element

    ; Loop to sum elements in the user's range
    mov eax, 0            ; Initialize sum accumulator to 0
sum_range_loop:
    add eax, [esi]        ; Add current array element value to sum in EAX
    add esi, 4            ; Point ESI to the next array element (+4 bytes)
    loop sum_range_loop   ; Loop for the calculated number of elements   

