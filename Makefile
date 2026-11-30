all: task1 task1_2 task2_welcome task2_array task2_range

src/driver.o: src/driver.c
	gcc -m32 -c src/driver.c -o src/driver.o

src/asm_io.o: src/asm_io.asm
	nasm -f elf src/asm_io.asm -o src/asm_io.o

task1: src/driver.o src/asm_io.o src/task1.asm
	nasm -f elf -I src/ src/task1.asm -o src/task1.o
	gcc -m32 src/driver.o src/task1.o src/asm_io.o -o src/task1

task1_2: src/driver.o src/asm_io.o src/task1_2.asm
	nasm -f elf -I src/ src/task1_2.asm -o src/task1_2.o
	gcc -m32 src/driver.o src/task1_2.o src/asm_io.o -o src/task1_2

task2_welcome: src/driver.o src/asm_io.o src/task2_welcome.asm
	nasm -f elf -I src/ src/task2_welcome.asm -o src/task2_welcome.o
	gcc -m32 src/driver.o src/task2_welcome.o src/asm_io.o -o src/task2_welcome

task2_array: src/driver.o src/asm_io.o src/task2_array.asm
	nasm -f elf -I src/ src/task2_array.asm -o src/task2_array.o
	gcc -m32 src/driver.o src/task2_array.o src/asm_io.o -o src/task2_array

task2_range: src/driver.o src/asm_io.o src/task2_range.asm
	nasm -f elf -I src/ src/task2_range.asm -o src/task2_range.o
	gcc -m32 src/driver.o src/task2_range.o src/asm_io.o -o src/task2_range

clean:
	rm -f src/*.o src/task1 src/task1_2 src/task2_welcome src/task2_array src/task2_range
