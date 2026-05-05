; =============================================================
; post2b.asm - Escritura directa en el segmento de video B800h
; Arquitectura de Computadores - Unidad 7, Post-Contenido 2
; Descripcion: Escribe las letras H, O, L, A en cuatro filas
;              consecutivas centradas en pantalla, cada una con
;              un color diferente, accediendo directamente a la
;              memoria de video sin usar INT 10h.
;
; Estructura de cada celda en B800h (2 bytes):
;   Byte 0: codigo ASCII del caracter
;   Byte 1: atributo  →  bits[7-4]=color fondo | bits[3-0]=color texto
;
; Colores de texto (nibble bajo del atributo):
;   00h=Negro  01h=Azul    02h=Verde   03h=Cian
;   04h=Rojo   05h=Magenta 06h=Marron  07h=Gris claro
;   08h=Gris   09h=Azul cl 0Ah=Verde cl 0Bh=Cian cl
;   0Ch=Rojo cl 0Dh=Rosa  0Eh=Amarillo 0Fh=Blanco brill.
;
; Formula de offset: offset = (fila * 80 + columna) * 2
;
; Ensamblar : nasm -f bin post2b.asm -o post2b.com
; Ejecutar  : post2b.com  (en DOSBox)
; =============================================================

ORG 100h

; ---- Constantes de video ------------------------------------
%define SEG_VIDEO   0B800h      ; segmento de memoria de video en modo texto
%define COLS        80          ; ancho de la pantalla en caracteres
%define COL_CENTRO  35          ; columna central aproximada

; ---- Macros para calcular offset de fila/columna ------------
; offset = (fila * 80 + columna) * 2
; Los valores ya estan precalculados en los comentarios.

section .text
start:
    ; --- Apuntar ES al segmento de video ---
    mov ax, SEG_VIDEO
    mov es, ax

    ; ==========================================================
    ; Letra "H" en fila 10, columna 35
    ; offset = (10 * 80 + 35) * 2 = (800 + 35) * 2 = 1670
    ; Atributo 0Fh = fondo negro (0) + texto blanco brillante (F)
    ; ==========================================================
    mov di, 1670
    mov byte [es:di],   'H'     ; codigo ASCII de 'H' = 48h
    mov byte [es:di+1], 0Fh    ; atributo: blanco brillante sobre negro

    ; ==========================================================
    ; Letra "O" en fila 11, columna 35
    ; offset = (11 * 80 + 35) * 2 = (880 + 35) * 2 = 1830
    ; Atributo 0Eh = fondo negro (0) + texto amarillo (E)
    ; ==========================================================
    mov di, 1830
    mov byte [es:di],   'O'     ; 4Fh
    mov byte [es:di+1], 0Eh    ; atributo: amarillo sobre negro

    ; ==========================================================
    ; Letra "L" en fila 12, columna 35
    ; offset = (12 * 80 + 35) * 2 = (960 + 35) * 2 = 1990
    ; Atributo 0Ah = fondo negro (0) + texto verde claro (A)
    ; ==========================================================
    mov di, 1990
    mov byte [es:di],   'L'     ; 4Ch
    mov byte [es:di+1], 0Ah    ; atributo: verde claro sobre negro

    ; ==========================================================
    ; Letra "A" en fila 13, columna 35
    ; offset = (13 * 80 + 35) * 2 = (1040 + 35) * 2 = 2150
    ; Atributo 0Ch = fondo negro (0) + texto rojo claro (C)
    ; ==========================================================
    mov di, 2150
    mov byte [es:di],   'A'     ; 41h
    mov byte [es:di+1], 0Ch    ; atributo: rojo claro sobre negro

    ; --- Esperar que el usuario pulse cualquier tecla ---
    ; INT 21h / AH=07h: leer caracter sin eco (no usa INT 16h)
    mov ah, 07h
    int 21h

    ; --- Terminar el programa ---
    mov ah, 4Ch
    xor al, al
    int 21h
