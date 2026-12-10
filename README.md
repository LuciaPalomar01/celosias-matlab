# Análisis matricial de una celosía en arco (lineal y no lineal) en MATLAB 🏗️

Programa en **MATLAB** que calcula los desplazamientos y las tensiones de una **celosía plana en forma de arco** por el **método matricial de rigidez**:

- **Práctica 1: análisis lineal.** Ensambla la matriz de rigidez de la estructura, aplica los apoyos y las cargas, resuelve los desplazamientos y calcula la tensión de cada barra.
- **Práctica 2: análisis no lineal geométrico.** Resuelve el mismo problema teniendo en cuenta la geometría deformada, con **Newton-Raphson** y la **matriz de rigidez tangente**.

En los dos casos dibuja la estructura original y la deformada, coloreando cada barra según su tensión.

| | |
|---|---|
| **Asignatura** | Simulación de Materiales y Estructuras (1er cuatrimestre) |
| **Curso académico** | 2023-2024 |
| **Titulación** | Grado en Ingeniería Informática y Tecnologías Virtuales, Universidad Loyola |
| **Autora** | Lucía Palomar Sánchez |
| **Fechas** | Práctica 1: noviembre de 2023 · Práctica 2: enero de 2024 · Correcciones: diciembre de 2026 |
| **Tecnologías** | MATLAB (compatible con GNU Octave) |

---

| Análisis lineal | Análisis no lineal |
|---|---|
| ![Deformada lineal](docs/img/deformada-lineal.png) | ![Deformada no lineal](docs/img/deformada-no-lineal.png) |

*En negro discontinuo, la estructura original. En color, la deformada (muy exagerada) con cada barra coloreada según su tensión.*

## La estructura

- **Geometría:** arco de radio 8 m cortado a 4,5 m de altura. Tiene 9 nodos en la base y 7 en el arco (16 nodos y 29 barras), y los genera `SacarNodos.m`.
- **Apoyos:** articulaciones fijas en los dos extremos de la base (nodos 1 y 9).
- **Material:** acero, E = 210 GPa.
- **Secciones:** 55 cm² en el contorno y 60 cm² en las diagonales.
- **Cargas:** 1 kN vertical en el nodo 6 y 1 kN inclinado 30° en el nodo 2.

## Cómo funciona

**Análisis lineal** (`structure_solver.m`):

1. Para cada barra calcula la longitud, el ángulo, la matriz de rigidez local `k = EA/L·[…]` y la matriz de giro `T`, y ensambla `K = Tᵀ k T` en la matriz de la estructura `S`.
2. Separa los grados de libertad libres (p) de los restringidos por los apoyos (d) y resuelve `Dp = Spp \ (Pp − Spd·Dd)`. Después obtiene las reacciones `Pd`.
3. Calcula el axil de cada barra pasando sus desplazamientos a ejes locales, y lo divide entre el área para obtener la tensión.

**Análisis no lineal** (`NoLineal.m`), partiendo de la solución lineal:

1. Con la geometría deformada calcula, para cada barra, la longitud actual, los cosenos directores y el axil `Q`.
2. Ensambla el vector de fuerzas internas `f(d)` y la matriz de rigidez tangente `St`. Cada barra aporta `Kt = (EA/L)·TᵀT + Q·g`.
3. Resuelve `St·Δd = P − f(d)` y actualiza los desplazamientos, hasta que el incremento relativo es menor que la tolerancia.

`practica1.m` y `practica2.m` contienen los datos del problema, llaman a estas funciones, muestran el nodo con mayor desplazamiento y la barra con mayor tensión, y dibujan el resultado con `Funcion_plot.m`.

## Resultados

| | Análisis lineal | Análisis no lineal |
|---|---|---|
| Mayor desplazamiento | nodo 6: 8,733·10⁻⁶ m | nodo 6: 8,733·10⁻⁶ m |
| Mayor tensión de tracción | barra 24: 103,9 kPa | barra 24: 103,9 kPa |
| Iteraciones | — | 2 |

Con cargas de 1 kN sobre barras de acero los desplazamientos son de micras, así que los dos análisis coinciden (diferencia relativa de 3·10⁻⁶). Es lo esperado: la no linealidad geométrica solo se nota con desplazamientos grandes.

## Verificación

Probado con **GNU Octave 11** (diciembre de 2026):

- **Lineal:** los desplazamientos y las tensiones coinciden con una solución independiente escrita en Python/NumPy, con un error relativo de 2·10⁻¹⁵.
- **No lineal:** se probó también con una celosía de dos barras rebajada que tiene solución exacta. Con la carga que la hace bajar 10 cm, el análisis no lineal recupera exactamente esos 10 cm en 7 iteraciones, mientras que el lineal se queda en 5,7 cm.

## Correcciones respecto a la entrega original

El historial conserva las versiones entregadas tal cual y, en commits aparte, estas correcciones:

**Análisis lineal**
- **Módulo de Young:** estaba escrito `materiales = [2,1e11]` en lugar de `2.1e11`, así que las barras tenían E = 2 Pa y salían desplazamientos de casi 3.000 km.
- **Ángulo de cada barra:** se calculaba con `acosd`, que siempre da un valor entre 0° y 180° y no distingue las barras que suben de las que bajan. Ahora se usa `atan2d`.
- **Cálculo de tensiones:** se reutilizaban las coordenadas de la última barra, los desplazamientos del nodo final iban en orden (uy, ux) y se dividía entre el índice del área en lugar del área.
- **Apoyos:** la comprobación del apoyo en y miraba la columna de x.
- **Dibujo:** la deformada se escala automáticamente.

**Análisis no lineal**
- La versión entregada estaba sin terminar y no llegaba a ejecutarse. Se completó el bucle de Newton-Raphson conservando la estructura y la función `Kt` originales.

## Cómo ejecutarlo

En MATLAB o GNU Octave:

```matlab
cd practica2
practica2
```

o `practica1` desde su carpeta para ver solo el análisis lineal.

## Estructura del repositorio

```
practica1/   análisis lineal
practica2/   análisis lineal + no lineal (versión completa)
  ├── practica2.m          datos del problema y programa principal
  ├── SacarNodos.m         geometría del arco
  ├── structure_solver.m   análisis lineal (rigidez directa)
  ├── NoLineal.m           análisis no lineal (Newton-Raphson) y matriz tangente Kt
  └── Funcion_plot.m       dibujo de la estructura y la deformada
docs/img/                  figuras generadas por el programa
```

---

*Prácticas de la asignatura Simulación de Materiales y Estructuras, Grado en Ingeniería Informática y Tecnologías Virtuales (Universidad Loyola).*
