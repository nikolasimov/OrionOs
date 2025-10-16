; ==================================================
; Orion OS Bootloader
; - 16-bit real mode
; - Prints a message
; - Loads kernel from disk to 0x8000
; - Switches to 32-bit protected mode
; ==================================================

BITS 16            ; 16-bit real mode
ORG 0x7C00         ; BIOS loads bootloader here

;jump over data definitions
jmp start
msg db "Orion Bootloader", 0   ; initial message
err_msg db "Disk error!", 0     ; error message
BOOT_DRIVE db 0                  ; boot drive register

; resume execution here
start:
; -------------------------------
; Save boot drive number
; -------------------------------
mov [BOOT_DRIVE], dl  ; Save boot drive passed by BIOS in DL

; -------------------------------
; Set up stack
; -------------------------------
xor ax, ax         ; AX = 0
mov ss, ax         ; Stack segment = 0
mov sp, 0x7C00     ; Stack pointer = 0x7C00

; -------------------------------
; Print initial message
; -------------------------------
mov si, msg        ; Pointer to string

print_char:
    lodsb          ; Load byte at [SI] into AL, increment SI
    or al, al      ; Check for null terminator
    jz load_kernel ; If zero, jump to kernel loading
    mov ah, 0x0E   ; BIOS teletype function
    int 0x10       ; Call BIOS video interrupt
    jmp print_char

; -------------------------------
; Load kernel from disk
; -------------------------------
load_kernel:
    mov bx, 0x8000 ; Address to load kernel
    mov ah, 0x02   ; BIOS read sectors function
    mov al, 5      ; Number of sectors to read (kernel is 2140 bytes, ~5 sectors)
    mov ch, 0      ; Cylinder
    mov cl, 2      ; Starting sector (sector 2, after bootloader)
    mov dh, 0      ; Head
    mov dl, [BOOT_DRIVE] ; Boot drive (from BIOS)
    int 0x13       ; BIOS disk read
    jc disk_error  ; Jump if carry flag is set (error)

; -------------------------------
; Switch to protected mode
; -------------------------------
    cli                ; Disable interrupts
    lgdt [gdt_descriptor] ; Load GDT

    mov eax, cr0       ; Get CR0
    or eax, 1          ; Set PE (Protection Enable) bit
    mov cr0, eax       ; Enter protected mode

    jmp 0x08:init_pm   ; Far jump to flush pipeline

; -------------------------------
; Disk error handler
; -------------------------------
disk_error:
    mov si, err_msg
print_err:
    lodsb
    or al, al
    jz halt
    mov ah, 0x0E
    int 0x10
    jmp print_err

halt:
    jmp $          ; Infinite loop

; -------------------------------
; GDT (Global Descriptor Table)
; -------------------------------
gdt_start:
    ; Null descriptor
    dq 0x0

    ; Code segment descriptor
    dw 0xFFFF      ; Limit (bits 0-15)
    dw 0x0         ; Base (bits 0-15)
    db 0x0         ; Base (bits 16-23)
    db 10011010b   ; Access byte
    db 11001111b   ; Flags + Limit (bits 16-19)
    db 0x0         ; Base (bits 24-31)

    ; Data segment descriptor
    dw 0xFFFF      ; Limit (bits 0-15)
    dw 0x0         ; Base (bits 0-15)
    db 0x0         ; Base (bits 16-23)
    db 10010010b   ; Access byte
    db 11001111b   ; Flags + Limit (bits 16-19)
    db 0x0         ; Base (bits 24-31)

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1 ; Size
    dd gdt_start               ; Offset

; -------------------------------
; 32-bit Protected Mode
; -------------------------------
BITS 32
init_pm:
    ; Set up segment registers
    mov eax, 0x10  ; Data segment selector
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov esp, 0x90000 ; Set up stack

    call 0x8000    ; Jump to kernel

    jmp $          ; Should never reach here

; -------------------------------
; Boot sector padding and signature
; -------------------------------
times 510 - ($ - $$) db 0
dw 0xAA55          ; Boot signature (required by BIOS)
