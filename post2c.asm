; =============================================================
; post2c.asm - Relleno de pantalla con REP STOSW en B800h
; Arquitectura de Computadores - Unidad 7, Post-Contenido 2
; Descripcion: Pinta toda la pantalla (80x25 = 2000 celdas) con
;              fondo azul usando la instruccion REP STOSW, luego
;              escribe el mensaje "HOLA DESDE B800h" centrado en
;              la fila 12 con texto blanco brillante sobre azul.
;
; REP STOSW:
;   - Almacena AX en ES:DI
;   - Incrementa DI en 2 (ya que trabajamos con WORDs)
;   - Decrementa CX en 1
;   - Repite mientras CX != 0
;
; Atributo 17h = 0001 0111b:
;   bits [7-4] = 0001 → fondo azul oscuro (color 1)
;   bits [3-0] = 0111 → texto gris claro / blanco (color 7)
;
; Ensamblar : nasm -f bin post2c.asm -o post2c.com
; Ejecutar  : post2c.com  (en DOSBox)
; =============================================================

ORG 100h

; ---- Constantes ---------------------------------------------
%define SEG_VIDEO   0B800h      ; segmento de video modo texto
%define TOTAL_CELDAS 2000       ; 80 columnas x 25 filas
%define ATTR_AZUL_BLANCO 17h   ; atributo: fondo azul, texto blanco
%define ATTR_BLANCO_BRILL 0Fh  ; atributo: fondo negro, texto blanco brillante
%define ESPACIO     20h         ; codigo ASCII del espacio

section .text
start:
    ; --- Apuntar ES al segmento de video ---
    mov ax, SEG_VIDEO
    mov es, ax

    ; =========================================================
    ; FASE 1: Rellenar TODA la pantalla con espacio azul
    ; AX = word a almacenar: AH = atributo, AL = caracter
    ;   AH = 17h (fondo azul, texto blanco)
    ;   AL = 20h (espacio ASCII → celda "vacia" con color de fondo)
    ; =========================================================
    mov ax, (ATTR_AZUL_BLANCO << 8) | ESPACIO   ; AX = 1720h
    xor di, di                  ; DI = 0 (inicio del segmento de video)
    mov cx, TOTAL_CELDAS        ; CX = 2000 repeticiones
    cld                         ; DF = 0: incrementar DI hacia adelante
    rep stosw                   ; repetir: [ES:DI] = AX, DI += 2, CX--

    ; =========================================================
    ; FASE 2: Escribir mensaje centrado en fila 12, columna 30
    ; offset = (12 * 80 + 30) * 2 = (960 + 30) * 2 = 1980
    ; El mensaje "HOLA DESDE B800h" tiene 16 caracteres
    ; Centrado: columna = (80 - 16) / 2 = 32 → ajustado a 30
    ; =========================================================
    mov di, 1980                ; DI = offset de inicio del mensaje
    mov si, titulo              ; SI apunta al mensaje en memoria

.bucle_mensaje:
    lodsb                       ; AL = [DS:SI], SI++
    or  al, al                  ; comprobar fin de cadena (byte 0)
    jz  .esperar_tecla          ; si AL=0, terminar el bucle

    ; Construir word: AH = atributo blanco brillante, AL = caracter
    mov ah, ATTR_BLANCO_BRILL  ; 0Fh: texto blanco brillante sobre negro/azul
    stosw                       ; [ES:DI] = AX, DI += 2

    jmp .bucle_mensaje

.esperar_tecla:
    ; Esperar que el usuario pulse cualquier tecla
    mov ah, 07h
    int 21h

    ; Terminar el programa
    mov ah, 4Ch
    xor al, al
    int 21h

; ---- Datos --------------------------------------------------
titulo db "HOLA DESDE B800h", 0   ; cadena terminada en null
