all: task1 task1_2 task2_welcome task2_array task2_range

task1:
	nasm -f elf src/task1.asm -o src/task1.o
	gcc -m32 src/driver.o src/task1.o src/asm_io.o -o src/task1

task1_2:
	nasm -f elf src/task1_2.asm -o src/task1_2.o
	gcc -m32 src/driver.o src/task1_2.o src/asm_io.o -o src/task1_2

task2_welcome:
	nasm -f elf src/task2_welcome.asm -o src/task2_welcome.o
	gcc -m32 src/driver.o src/task2_welcome.o src/asm_io.o -o src/task2_welcome

task2_array:
	nasm -f elf src/task2_array.asm -o src/task2_array.o
	gcc -m32 src/driver.o src/task2_array.o src/asm_io.o -o src/task2_array

task2_range:
	nasm -f elf src/task2_range.asm -o src/task2_range.o
	gcc -m32 src/driver.o src/task2_range.o src/asm_io.o -o src/task2_range  
	