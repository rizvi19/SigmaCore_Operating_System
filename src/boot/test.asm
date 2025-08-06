; from this address it will start
[org 0x7c00]

loop: 
    jmp loop

; $ means curr, $$ means origin....rest of the address are defined byte as 0
times 510 - ($ - $$) db 0

; magic number
dw 0xaa55