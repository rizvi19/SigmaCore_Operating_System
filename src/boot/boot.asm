[org 0x7c00]
[bits 16]

jmp start

; =================================================================
; Global Descriptor Table (GDT)
; =================================================================
gdt_start:
    ; GDT Entry 0: Null Descriptor (mandatory)
    dd 0, 0

    ; GDT Entry 1: Code Segment Descriptor
    dw 0xffff, 0
    db 0
    db 0x9a
    db 0xcf, 0

    ; GDT Entry 2: Data Segment Descriptor
    dw 0xffff, 0
    db 0
    db 0x92
    db 0xcf, 0
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; --- CORRECTED GDT SELECTORS ---
CODE_SEG equ 0x08 ; Selector for the Code Segment (offset 8)
DATA_SEG equ 0x10 ; Selector for the Data Segment (offset 16)

; =================================================================
; Main bootloader logic starts here
; =================================================================
start:
    cli
    lgdt [gdt_descriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    ; Far jump using the CORRECT selector value
    jmp CODE_SEG:protected_mode

; =================================================================
; 32-BIT PROTECTED MODE CODE
; =================================================================
[bits 32]
protected_mode:
    ; Set up segment registers with the CORRECT data selector
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov ebp, 0x90000
    mov esp, ebp

    mov edi, 0xb8000
    mov esi, welcome_msg
    call print_string_32

    jmp $

; -- 32-bit function to print a string --
print_string_32:
    mov ah, 0x0f
.loop:
    lodsb
    cmp al, 0
    je .done
    mov [edi], ax
    add edi, 2
    jmp .loop
.done:
    ret

welcome_msg: db 'Switched to 32-bit Protected Mode!', 0

times 510 - ($ - $$) db 0
dw 0xaa55