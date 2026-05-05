# Apellido-Post2-U7 — Unidad 7: Manejo de Pantalla y Teclado

**Asignatura:** Arquitectura de Computadores  
**Universidad:** Francisco de Paula Santander  
**Programa:** Ingeniería de Sistemas  
**Periodo:** 2026

---

## Objetivo

Implementar programas en ensamblador x86 que:

1. Lean el teclado mediante **INT 16h**, distinguiendo *scan codes* y caracteres ASCII.
2. Escriban directamente en el **segmento de video B800h** para controlar texto y color en pantalla sin pasar por interrupciones del BIOS (INT 10h).
3. Se ensamblen con **NASM** y se ejecuten en **DOSBox**.

---

## Requisitos

| Software | Versión mínima |
|----------|---------------|
| DOSBox   | 0.74          |
| NASM     | 2.14          |

---

## Estructura del repositorio

```
apellido-post2-u7/
├── post2a.asm   # Checkpoint 1 — Lectura de scan codes con INT 16h
├── post2b.asm   # Checkpoint 2 — Escritura directa de caracteres en B800h
├── post2c.asm   # Checkpoint 3 — Relleno de pantalla con REP STOSW
├── post2d.asm   # Checkpoint 4 — Mini editor: INT 16h + B800h
└── README.md    # Este archivo
```

---

## Conceptos clave

### Segmento de video B800h

En modo texto 80×25 la BIOS mapea la pantalla en el segmento **B800h**. Cada posición de la pantalla ocupa **2 bytes** consecutivos:

```
Byte N   → código ASCII del carácter
Byte N+1 → byte de atributo: [bits 7-4 = color fondo][bits 3-0 = color texto]
```

**Fórmula de offset:**

```
offset = (fila × 80 + columna) × 2
```

Ejemplo — fila 5, columna 10:

```
offset = (5 × 80 + 10) × 2 = 420
→ carácter en B800h:0420
→ atributo  en B800h:0421
```

### Byte de atributo — tabla de colores

| Valor | Color       | Valor | Color           |
|-------|-------------|-------|-----------------|
| 0h    | Negro       | 8h    | Gris oscuro     |
| 1h    | Azul        | 9h    | Azul claro      |
| 2h    | Verde       | Ah    | Verde claro     |
| 3h    | Cian        | Bh    | Cian claro      |
| 4h    | Rojo        | Ch    | Rojo claro      |
| 5h    | Magenta     | Dh    | Rosa            |
| 6h    | Marrón      | Eh    | Amarillo        |
| 7h    | Gris claro  | Fh    | Blanco brillante|

Ejemplo: `0Eh` = fondo negro (0) + texto amarillo (E).

### INT 16h — Servicios de teclado BIOS

| AH   | Función                         | Retorno                                |
|------|---------------------------------|----------------------------------------|
| 00h  | Leer tecla (esperar hasta pulsar) | AH = scan code, AL = ASCII (0 si extendida) |
| 01h  | Verificar si hay tecla disponible | ZF=1 si no hay; ZF=0 y AX=código si hay |
| 02h  | Leer flags del teclado           | AL = byte de estado (Shift, Ctrl, Alt…) |

### Scan codes de teclas especiales

| Tecla      | AH  | Tecla     | AH  |
|------------|-----|-----------|-----|
| Esc        | 01h | F1        | 3Bh |
| Enter      | 1Ch | F2        | 3Ch |
| Flecha ↑   | 48h | F10       | 44h |
| Flecha ↓   | 50h | Flecha ←  | 4Bh |
| Flecha →   | 4Dh | Insert    | 52h |
| Delete     | 53h | Home      | 47h |

---

## Programas

### post2a.asm — Lector de Scan Codes

**Objetivo:** Leer teclas en bucle mostrando el scan code y el código ASCII en hexadecimal. Termina al pulsar **Escape** (scan code `01h`).

**Arquitectura:**

```
INT 16h/00h → AH=scan code, AL=ASCII
    ↓
¿AH == 01h?  →  [Sí] → Terminar
    ↓ [No]
Mostrar scan code (2 hex) + ASCII (2 hex) vía INT 21h/02h
    ↓
Volver al inicio del bucle
```

**Ensamble y ejecución:**

```bash
nasm -f bin post2a.asm -o post2a.com
post2a.com
```

**Checkpoint:** Las teclas normales muestran scan code y su ASCII. Las teclas especiales (flechas, F1–F12) muestran `ASCII: 00`.

---

### post2b.asm — Escritura directa en B800h

**Objetivo:** Mostrar las letras **H, O, L, A** en filas 10–13, columna 35, cada una con un color diferente, sin usar INT 10h.

**Cálculo de offsets:**

| Letra | Fila | Col | Cálculo              | Offset | Atributo | Color texto     |
|-------|------|-----|----------------------|--------|----------|-----------------|
| H     | 10   | 35  | (10×80+35)×2 = 1670  | 1670   | 0Fh      | Blanco brillante|
| O     | 11   | 35  | (11×80+35)×2 = 1830  | 1830   | 0Eh      | Amarillo        |
| L     | 12   | 35  | (12×80+35)×2 = 1990  | 1990   | 0Ah      | Verde claro     |
| A     | 13   | 35  | (13×80+35)×2 = 2150  | 2150   | 0Ch      | Rojo claro      |

**Arquitectura:**

```
MOV AX, 0B800h → MOV ES, AX   (apuntar ES al segmento de video)
    ↓
Para cada letra:
  MOV DI, <offset>
  MOV byte [ES:DI],   <ASCII>
  MOV byte [ES:DI+1], <atributo>
    ↓
INT 21h/07h (esperar tecla) → INT 21h/4Ch (terminar)
```

**Checkpoint:** Cuatro letras con cuatro colores distintos aparecen centradas en la pantalla sin parpadeo.

---

### post2c.asm — Relleno con REP STOSW

**Objetivo:** Pintar toda la pantalla con fondo azul (`17h`) mediante `REP STOSW`, luego mostrar el mensaje **"HOLA DESDE B800h"** centrado en la fila 12.

**Instrucción REP STOSW:**

```
mov ax, 1720h    ; AH = atributo (17h), AL = carácter (20h = espacio)
xor di, di       ; DI = 0 (inicio del segmento)
mov cx, 2000     ; 80 × 25 = 2000 celdas
cld              ; DF = 0: avanzar hacia adelante
rep stosw        ; [ES:DI] = AX, DI += 2, CX-- (hasta CX=0)
```

- **AH = 17h** = `0001 0111b` → fondo azul oscuro (1), texto blanco (7).
- **AL = 20h** = espacio ASCII → la celda queda "vacía" pero con el color de fondo.
- **2000 iteraciones** cubren las 80×25 celdas de la pantalla completa.

Después del relleno se escribe el mensaje carácter por carácter usando `LODSB` + `STOSW`:

```
offset mensaje = (12 × 80 + 30) × 2 = 1980
```

**Checkpoint:** La pantalla entera cambia a azul en un solo barrido sin parpadeo. El mensaje aparece en blanco brillante centrado.

---

### post2d.asm — Mini Editor

**Objetivo:** Editor interactivo de una línea que combina `INT 16h` (teclado) con escritura directa en `B800h`:

- Fondo verde oscuro (`2Fh`) en toda la pantalla.
- Barra de título en fila 0 con atributo rojo (`4Fh`).
- Texto del usuario en fila 12 con atributo blanco brillante (`0Fh`).
- **Cursor visual** (atributo invertido `70h`) que avanza automáticamente.
- **Backspace** borra el último carácter.
- **Enter** o **Escape** terminan el programa.

**Flujo principal:**

```
Inicializar pantalla (REP STOSW + barra de título)
    ↓
CL = 0  (columna actual)
    ↓
[Bucle]
  Dibujar cursor en posición CL
  INT 16h/00h → AH=scan, AL=ASCII
  Borrar cursor
    ↓
  ¿AL == 0Dh (Enter)?  → Terminar
  ¿AH == 01h (Esc)?    → Terminar
  ¿AL == 08h (Bksp)?   → Borrar carácter anterior, CL--
  ¿AL == 0?            → Tecla extendida, ignorar
  Si no:
    offset = (12×80 + CL) × 2
    [ES:offset]   = AL      (carácter)
    [ES:offset+1] = 0Fh    (atributo)
    CL++
    ¿CL == 80? → CL = 0 (wrap)
  Repetir bucle
```

**Checkpoint:** Cada carácter tipeado aparece inmediatamente en la fila 12 usando B800h, sin pasar por INT 10h.

---

## Cómo compilar y ejecutar en DOSBox

```bash
# Dentro de DOSBox (el directorio debe estar montado)
nasm -f bin post2a.asm -o post2a.com && post2a.com
nasm -f bin post2b.asm -o post2b.com && post2b.com
nasm -f bin post2c.asm -o post2c.com && post2c.com
nasm -f bin post2d.asm -o post2d.com && post2d.com
```

> **Nota:** Todos los programas son archivos `.com` (formato flat binary con `ORG 100h`), adecuados para el modo real x86 que emula DOSBox.

---

## Rúbrica de Evaluación

| Criterio                    | Peso |
|-----------------------------|------|
| Implementación              | 40%  |
| Funcionalidad               | 25%  |
| Documentación               | 20%  |
| Estilo y Convenciones       | 15%  |
