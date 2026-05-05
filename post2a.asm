; =============================================================
; post2a.asm - Lectura de teclado con INT 16h
; Arquitectura de Computadores - Unidad 7, Post-Contenido 2
; Descripcion: Lee teclas en bucle y muestra el scan code
;              y codigo ASCII en hexadecimal hasta pulsar ESC.
; Ensamblar : nasm -f bin post2a.asm -o post2a.com
; Ejecutar  : post2a.com  (en DOSBox)
; =============================================================

ORG 100h                        ; programa .COM: codigo inicia en offset 100h

; ---- Seccion de datos ----------------------------------------
section .data
    prompt  db "=== Lector de Scan Codes (ESC para salir) ===", 0Dh, 0Ah, "$"
    msgScan db "  Scan Code (hex): $"
    msgAscii db "   ASCII (hex): $"
    crlf    db 0Dh, 0Ah, "$"

; ---- Seccion de codigo ---------------------------------------
section .text
start:
    ; Mostrar mensaje inicial
    mov ah, 09h
    mov dx, prompt
    int 21h

.leer:
    ; INT 16h / AH=00h : esperar hasta que el usuario pulse una tecla
    ; Retorna: AH = scan code, AL = codigo ASCII (0 si tecla extendida)
    mov ah, 00h
    int 16h

    ; Guardar resultados antes de usarlos
    mov bl, ah                  ; BL = scan code
    mov bh, al                  ; BH = codigo ASCII

    ; --- Verificar si se pulso Escape (scan code = 01h) ---
    cmp bl, 01h
    je  .fin

    ; --- Mostrar etiqueta "Scan Code (hex): " ---
    mov ah, 09h
    mov dx, msgScan
    int 21h

    ; Imprimir scan code como 2 digitos hexadecimales
    mov al, bl
    call impHex

    ; --- Mostrar etiqueta "ASCII (hex): " ---
    mov ah, 09h
    mov dx, msgAscii
    int 21h

    ; Imprimir codigo ASCII como 2 digitos hexadecimales
    mov al, bh
    call impHex

    ; Nueva linea
    mov ah, 09h
    mov dx, crlf
    int 21h

    jmp .leer                   ; continuar leyendo teclas

.fin:
    ; Terminar el programa limpiamente con INT 21h / AH=4Ch
    mov ah, 4Ch
    xor al, al
    int 21h

; =============================================================
; Subrutina: impHex
;   Entrada : AL = byte a imprimir en hexadecimal (2 digitos)
;   Modifica: AX, DL
; =============================================================
impHex:
    push ax                     ; preservar AX

    ; --- Nibble alto (bits 7-4) ---
    mov ah, al                  ; guardar copia
    shr al, 4                   ; desplazar nibble alto a los bits 3-0
    call nibbleToChar           ; convertir a caracter ASCII hex
    mov dl, al
    mov ah, 02h                 ; INT 21h/02h: imprimir caracter en DL
    int 21h

    ; --- Nibble bajo (bits 3-0) ---
    pop ax                      ; recuperar byte original
    and al, 0Fh                 ; aislar nibble bajo
    call nibbleToChar
    mov dl, al
    mov ah, 02h
    int 21h

    ret

; =============================================================
; Subrutina: nibbleToChar
;   Entrada : AL = valor 0-15
;   Salida  : AL = caracter ASCII ('0'-'9' o 'A'-'F')
; =============================================================
nibbleToChar:
    cmp al, 9
    jle .digit
    add al, 37h                 ; A(65) = 10 + 55 = 65 → 'A'
    ret
.digit:
    add al, 30h                 ; '0' = 48 = 0x30
    ret
