# UFCFWK-15-2 Operating Systems — Worksheet 1: An Echo of Assembler

## Repository Architecture & C-to-Assembly Interface
This repository contains 32-bit x86 NASM assembly programs linked with a C driver and custom I/O routines. Intermediate `.o` object files and compiled binaries are excluded via `.gitignore` so only clean source files and build scripts are tracked.

* **`src/driver.c`**: Acts as the C entry point (`main()`), declaring `int __attribute__((cdecl)) asm_main(void);` to call the assembly routine using the C calling convention (`cdecl`) and return its exit status.
* **`src/asm_io.asm` & `src/asm_io.inc`**: Provides reusable I/O subroutines (`read_int`, `print_int`, `print_string`, `read_char`, `print_nl`) that wrap standard C library functions (`scanf`, `printf`, `getchar`, `putchar`) for Linux ELF binaries while preserving registers (`pusha`/`popa`) and flags (`pushf`/`popf`).
* **`asm_main` Stack Frame Setup**: Every task exports `global asm_main` and follows standard `cdecl` prologue/epilogue conventions (`enter 0,0` and `pusha` on entry; `popa`, `mov eax, 0`, `leave`, and `ret` on exit) to return `0` cleanly to `driver.c`.

**C-to-Assembly Bridge (`src/driver.c`):**
```c
int __attribute__((cdecl)) asm_main(void);

int main() {
    int ret_status;
    ret_status = asm_main();
    return ret_status;
}
```

---

## Task 1: Basic Assembly and C Driver Integration

### Task 1.1: Global Memory Arithmetic (`src/task1.asm`)
**Implementation Details:**
This program adds two 32-bit integers stored in global memory and outputs the result. In `.data`, `integer1` (`15`) and `integer2` (`6`) are defined as doublewords (`dd`), while `result` is reserved in `.bss` (`resd 1`). Inside `asm_main`, `integer1` is loaded into `eax`, `integer2` is added to `eax`, the sum (`21`) is saved to `[result]`, and `print_int` followed by `print_nl` prints the output.

**Core Logic Snippet (`src/task1.asm`):**
```nasm
    mov eax, [integer1] ; load integer1 into eax
    add eax, [integer2] ; add integer2 to eax
    mov [result], eax   ; store sum in result
    call print_int      ; print the sum in eax
    call print_nl       ; print a new line
```

### Task 1.2: Interactive User Input & Addition (`src/task1_2.asm`)
**Implementation Details:**
This program extends Task 1.1 by prompting the user for two integers with `print_string` and `read_int`, storing them in `.bss` (`input1` and `input2`). After adding `[input1]` and `[input2]` in `eax`, the sum is moved into `ebx` (`mov ebx, eax`) to preserve it while `eax` is reused to pass message pointers (`outmsg1`, `outmsg2`, `outmsg3`) and values to `print_string` and `print_int`.

**Core Logic Snippet (`src/task1_2.asm`):**
```nasm
    mov eax, [input1]
    add eax, [input2]
    mov ebx, eax        ; preserve calculated sum in ebx

    mov eax, outmsg1    ; print "You entered "
    call print_string
    mov eax, [input1]
    call print_int
    mov eax, outmsg2    ; print " and "
    call print_string
    mov eax, [input2]
    call print_int
    mov eax, outmsg3    ; print ", the sum of these is "
    call print_string
    mov eax, ebx        ; restore sum into eax
    call print_int
    call print_nl
```

**Task 1 Execution Output (`./src/task1` & `./src/task1_2`):**
<img width="515" height="95" alt="image" src="https://github.com/user-attachments/assets/4d5c895f-619c-49fa-9359-bcfb0ebbec5e" />


---

## Task 2: Conditionals, Loops & Arrays

### Task 2.1: Welcome Loop and Input Validation (`src/task2_welcome.asm`)
**Implementation Details:**
This program reads the user's name character by character using `read_char` in `read_name_loop` until the Enter key (ASCII `10`) is detected, then appends a null terminator (`0`) to the `name` buffer. It then reads an integer count and validates that `50 < count < 100` (`51–99`) using `cmp` with conditional jumps (`jle too_small` and `jge too_large`). If valid, `ecx` is loaded with `[count]` and `loop print_loop` prints `Welcome, <name>` that many times.

**Core Logic Snippet (`src/task2_welcome.asm`):**
```nasm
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
```

**Execution Output (Valid Loop Run):**
<img width="350" height="223" alt="image" src="https://github.com/user-attachments/assets/c91c5141-6b73-4fc9-9630-c7d3c909c22f" />


### Task 2.2: Array Initialisation and Summation (`src/task2_array.asm`)
**Implementation Details:**
This program reserves a 100-element integer array (`array resd 100`) in `.bss` and processes it across two 100-iteration loops controlled by `ecx`. First, `init_loop` populates the array with values `1` through `100` using `edi` as a write pointer (`add edi, 4`). Next, `sum_loop` iterates through the array using `esi` as a read pointer, accumulating the total (`5050`) in `eax` and backing it up in `ebx` before printing `outmsg` and the result.

**Core Logic Snippet (`src/task2_array.asm`):**
```nasm
    ; Initialize array with numbers 1 to 100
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
```

**Execution Output (`./src/task2_array`):**
<img width="537" height="57" alt="image" src="https://github.com/user-attachments/assets/62983d23-3636-4333-a739-a832ca8569c2" />


### Task 2.3: Array Range Summation and Validation (`src/task2_range.asm`)
**Implementation Details:**
This program initializes the 100-element array (`1–100`) and prompts the user for `start_val` and `end_val`. It validates `1 <= start <= end <= 100` using `cmp`, `jl`, and `jg`, jumping to `invalid_range` if any check fails. For valid bounds, it computes the element count (`end - start + 1`) in `ecx`, calculates the starting byte offset `(start - 1) * 4` via `dec eax` and a bitwise left shift (`shl eax, 2`), advances `esi` to that element, and sums the sub-range in `sum_range_loop`.

**Core Logic Snippet (`src/task2_range.asm`):**
```nasm
    ; Formula: Number of elements (ECX) = end - start + 1
    mov ecx, ebx
    sub ecx, eax
    inc ecx

    ; Calculate memory offset: (start - 1) * 4 bytes per integer
    dec eax
    shl eax, 2            ; Multiply index by 4 (shift left by 2 bits)
    mov esi, array        ; Point ESI to base address of array
    add esi, eax          ; Shift ESI pointer to the exact starting element

    mov eax, 0            ; Initialize sum accumulator to 0
sum_range_loop:
    add eax, [esi]        ; Add current array element value to sum in EAX
    add esi, 4            ; Point ESI to the next array element (+4 bytes)
    loop sum_range_loop   ; Loop for the calculated number of elements
```

**Execution Output (Input Validation & Range Sum):**

<img width="702" height="72" alt="image" src="https://github.com/user-attachments/assets/d33db2ae-59c2-41f8-9110-ee2f87fae67f" />
<img width="651" height="78" alt="image" src="https://github.com/user-attachments/assets/d43aa26c-e696-4ba1-bf29-cb9eab37abf0" />
<img width="692" height="79" alt="image" src="https://github.com/user-attachments/assets/5def4dc4-3902-425c-80da-cdaca8ae18f3" />



---

## Task 3: Build Automation (`Makefile`)
**Implementation Details:**
To automate compilation and linking across all five programs, a root `Makefile` was created with a default `all` target. It compiles `src/driver.c` into a 32-bit object file (`gcc -m32 -c`), assembles `src/asm_io.asm` and each task's `.asm` file into ELF object files (`nasm -f elf -I src/`), and links them into 32-bit executables. It also defines a `clean` phony target to remove generated `.o` files and binaries.

**Core Logic Snippet (`Makefile`):**
```makefile
all: task1 task1_2 task2_welcome task2_array task2_range

src/driver.o: src/driver.c
	gcc -m32 -c src/driver.c -o src/driver.o

src/asm_io.o: src/asm_io.asm
	nasm -f elf src/asm_io.asm -o src/asm_io.o

task1: src/driver.o src/asm_io.o src/task1.asm
	nasm -f elf -I src/ src/task1.asm -o src/task1.o
	gcc -m32 src/driver.o src/task1.o src/asm_io.o -o src/task1

clean:
	rm -f src/*.o src/task1 src/task1_2 src/task2_welcome src/task2_array src/task2_range
```

**Build Output (`make clean && make`):**
<img width="766" height="206" alt="image" src="https://github.com/user-attachments/assets/14b35d60-e26c-4082-80ee-5eb75076bb73" />
