; =============================================================
; post2d.asm - Mini editor de una linea: INT 16h + B800h
; Arquitectura de Computadores - Unidad 7, Post-Contenido 2
; Descripcion: Editor de texto de una sola linea que:
;   1. Pinta la pantalla con fondo verde oscuro (REP STOSW).
;   2. Dibuja una barra de titulo en la fila 0.
;   3. Lee teclas con INT 16h / AH=00h.
;   4. Escribe cada caracter directamente en B800h (fila 12).
;   5. Ignora teclas extendidas (AL=0).
;   6. Soporta Backspace para borrar el ultimo caracter.
;   7. Termina al pulsar Enter (scan 1Ch / ASCII 0Dh).
;
; Calculo de offset: offset = (fila * 80 + columna) * 2
;
; Ensamblar : nasm -f bin post2d.asm -o post2d.com
; Ejecutar  : post2d.com  (en DOSBox)
; =============================================================

ORG 100h

; ---- Constantes ---------------------------------------------
%define SEG_VIDEO        0B800h
%define TOTAL_CELDAS     2000       ; 80 x 25
%define FILA_EDITOR      12         ; fila donde se escribe el texto
%define COL_INI          0          ; columna inicial del editor
%define MAX_COL          80         ; maximo de columnas
%define ATTR_FONDO       2Fh        ; fondo verde oscuro (2), texto blanco (F)
%define ATTR_TITULO      4Fh        ; fondo rojo (4), texto blanco brillante (F)
%define ATTR_EDITOR      0Fh        ; fondo negro (0), texto blanco brillante (F)
%define ATTR_CURSOR      70h        ; fondo gris (7), texto negro (0) - cursor
%define ASCII_ENTER      0Dh        ; codigo ASCII de Enter
%define ASCII_BACKSPACE  08h        ; codigo ASCII de Backspace
%define SCAN_ESC         01h        ; scan code de Escape

section .text
start:
    ; --- 1. Apuntar ES al segmento de video ---
    mov ax, SEG_VIDEO
    mov es, ax

    ; --- 2. Limpiar pantalla con fondo verde oscuro ---
    mov ax, (ATTR_FONDO << 8) | ' '  ; AX = 2F20h
    xor di, di
    mov cx, TOTAL_CELDAS
    cld
    rep stosw

    ; --- 3. Dibujar barra de titulo en fila 0 ---
    ; offset fila 0 = 0
    xor di, di
    mov si, titulo
.titulo_loop:
    lodsb
    or al, al
    jz .titulo_fin
    mov ah, ATTR_TITULO
    stosw
    jmp .titulo_loop
.titulo_fin:

    ; --- 4. Dibujar etiqueta en fila 11 (encima del editor) ---
    ; offset fila 11, col 0 = (11*80)*2 = 1760
    mov di, 1760
    mov si, etiqueta
.etiq_loop:
    lodsb
    or al, al
    jz .etiq_fin
    mov ah, ATTR_FONDO
    stosw
    jmp .etiq_loop
.etiq_fin:

    ; --- 5. Inicializar columna actual en CL ---
    mov cl, COL_INI             ; CL = columna actual (0..79)

    ; =========================================================
    ; Bucle principal de lectura de teclado
    ; =========================================================
.leer:
    ; Dibujar cursor en la posicion actual
    call dibujaCursor

    ; Leer tecla con INT 16h
    ; AH = 00h: esperar hasta pulsar
    ; Retorna: AH = scan code, AL = codigo ASCII
    mov ah, 00h
    int 16h

    ; Guardar scan code y ASCII
    mov bl, ah                  ; BL = scan code
    mov bh, al                  ; BH = codigo ASCII

    ; --- Borrar cursor antes de procesar ---
    call borraCursor

    ; --- Verificar Enter (terminar) ---
    cmp bh, ASCII_ENTER
    je .fin

    ; --- Verificar Escape (terminar tambien) ---
    cmp bl, SCAN_ESC
    je .fin

    ; --- Verificar Backspace ---
    cmp bh, ASCII_BACKSPACE
    je .backspace

    ; --- Ignorar teclas extendidas (AL = 0) ---
    or bh, bh
    jz .leer                    ; tecla extendida: ignorar y releer

    ; --- Caracter normal: escribirlo en B800h ---
    ; Calcular offset = (FILA_EDITOR * 80 + columna) * 2
    movzx ax, cl                ; AX = columna actual (extension a 16 bits)
    mov dx, FILA_EDITOR * 80    ; DX = fila * 80
    add ax, dx                  ; AX = fila*80 + columna
    shl ax, 1                   ; AX = offset en bytes (x2)
    mov di, ax

    ; Escribir caracter y atributo
    mov byte [es:di],   bh      ; byte de caracter
    mov byte [es:di+1], ATTR_EDITOR  ; byte de atributo

    ; Avanzar columna
    inc cl
    cmp cl, MAX_COL
    jl  .leer
    mov cl, COL_INI             ; wrap al inicio si llega al borde
    jmp .leer

.backspace:
    ; Retroceder columna si no estamos al inicio
    cmp cl, COL_INI
    jle .leer                   ; ya en columna 0, ignorar
    dec cl

    ; Borrar el caracter en la posicion anterior (poner espacio)
    movzx ax, cl
    mov dx, FILA_EDITOR * 80
    add ax, dx
    shl ax, 1
    mov di, ax
    mov byte [es:di],   ' '
    mov byte [es:di+1], ATTR_EDITOR
    jmp .leer

.fin:
    ; Terminar el programa
    mov ah, 4Ch
    xor al, al
    int 21h

; =============================================================
; Subrutina: dibujaCursor
;   Pinta la celda en la columna actual (CL) de FILA_EDITOR
;   con atributo de cursor (fondo gris, texto negro).
; =============================================================
dibujaCursor:
    movzx ax, cl
    mov dx, FILA_EDITOR * 80
    add ax, dx
    shl ax, 1
    mov di, ax
    mov byte [es:di+1], ATTR_CURSOR
    ret

; =============================================================
; Subrutina: borraCursor
;   Restaura el atributo normal del editor en la posicion CL.
; =============================================================
borraCursor:
    movzx ax, cl
    mov dx, FILA_EDITOR * 80
    add ax, dx
    shl ax, 1
    mov di, ax
    mov byte [es:di+1], ATTR_EDITOR
    ret

; ---- Datos --------------------------------------------------
titulo   db " MINI EDITOR - Unidad 7 Post-Contenido 2 | Enter=Salir | ESC=Salir | Backspace=Borrar", 0
etiqueta db " Escribe aqui (fila 12):", 0
