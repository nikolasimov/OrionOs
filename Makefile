ASM = nasm
CC = i686-linux-gnu-gcc
LD = i686-linux-gnu-ld
OBJCOPY = i686-linux-gnu-objcopy
CFLAGS = -ffreestanding -nostdlib -m32 -fno-pic -fno-stack-protector -Wall -Iinclude

.PHONY: all run clean size

all: orion.bin

boot.bin: src/boot.asm
	$(ASM) -f bin src/boot.asm -o boot.bin

kernel.o: src/kernel.c include/text.h include/keyboard.h include/string.h
	$(CC) $(CFLAGS) -c src/kernel.c -o kernel.o

text.o: src/text.c include/text.h
	$(CC) $(CFLAGS) -c src/text.c -o text.o

keyboard.o: src/keyboard.c include/keyboard.h
	$(CC) $(CFLAGS) -c src/keyboard.c -o keyboard.o

string.o: src/string.c include/string.h
	$(CC) $(CFLAGS) -c src/string.c -o string.o

kernel.elf: kernel.o text.o keyboard.o string.o src/linker.ld
	$(LD) -T src/linker.ld -o kernel.elf kernel.o text.o keyboard.o string.o

kernel.bin: kernel.elf
	$(OBJCOPY) -O binary kernel.elf kernel.bin

orion.bin: boot.bin kernel.bin
	cat boot.bin kernel.bin > orion.bin

run: orion.bin
	qemu-system-x86_64 -drive format=raw,file=orion.bin

clean:
	rm -f *.bin *.o *.elf

size: kernel.elf kernel.bin
	@echo "Section sizes (kernel.elf):"
	@i686-linux-gnu-size kernel.elf
	@echo ""
	@echo "Raw binary size (kernel.bin):"
	@stat -c "kernel.bin: %s bytes" kernel.bin
