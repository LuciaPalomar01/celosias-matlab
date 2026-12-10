# Análisis matricial de una celosía en arco en MATLAB

Programa desarrollado en MATLAB que calcula los desplazamientos y las tensiones de una celosía plana en forma de arco mediante el método matricial de rigidez. El proyecto se divide en dos prácticas: en la primera se realiza el análisis lineal, ensamblando la matriz de rigidez de la estructura, aplicando los apoyos y las cargas y obteniendo los desplazamientos y la tensión de cada barra; en la segunda se resuelve el mismo problema mediante un análisis no lineal geométrico, que tiene en cuenta la geometría deformada y se basa en el método de Newton-Raphson con la matriz de rigidez tangente. En ambos casos, el programa representa la estructura original y la deformada, coloreando cada barra según su tensión.

| | |
|---|---|
| **Asignatura** | Simulación de Materiales y Estructuras |
| **Titulación** | Grado en Ingeniería Informática y Tecnologías Virtuales, Universidad Loyola |
| **Autor** | Lucía Palomar Sánchez |
| **Año** | 2023 - 2024 |
| **Tecnologías** | MATLAB (compatible con GNU Octave) |

---

| Análisis lineal | Análisis no lineal |
|---|---|
| ![Deformada lineal](docs/img/deformada-lineal.png) | ![Deformada no lineal](docs/img/deformada-no-lineal.png) |

*En negro discontinuo se muestra la estructura original y en color la deformada (muy exagerada), con cada barra coloreada según su tensión.*

## La estructura

La celosía tiene forma de arco de 8 m de radio cortado a 4,5 m de altura, con 9 nodos en la base y 7 en el arco, lo que da un total de 16 nodos y 29 barras. La geometría se genera con `SacarNodos.m`. La estructura está apoyada mediante articulaciones fijas en los dos extremos de la base (nodos 1 y 9) y es de acero (E = 210 GPa), con secciones de 55 cm² en el contorno y de 60 cm² en las diagonales. Sobre ella actúan una carga vertical de 1 kN en el nodo 6 y una carga de 1 kN inclinada 30° en el nodo 2.

## Funcionamiento

En el análisis lineal (`structure_solver.m`) se calcula, para cada barra, su longitud, su ángulo, la matriz de rigidez local `k = EA/L·[…]` y la matriz de giro `T`, y se ensambla `K = Tᵀ k T` en la matriz de la estructura `S`. A continuación se separan los grados de libertad libres (p) de los restringidos por los apoyos (d), se resuelve `Dp = Spp \ (Pp − Spd·Dd)` y se obtienen las reacciones `Pd`. Por último, el axil de cada barra se calcula pasando sus desplazamientos a ejes locales, y se divide entre el área para obtener la tensión.

El análisis no lineal (`NoLineal.m`) parte de la solución lineal. En cada iteración se calcula, con la geometría deformada, la longitud actual de cada barra, sus cosenos directores y su axil `Q`. Con ellos se ensamblan el vector de fuerzas internas `f(d)` y la matriz de rigidez tangente `St`, a la que cada barra aporta `Kt = (EA/L)·TᵀT + Q·g`. Después se resuelve `St·Δd = P − f(d)` y se actualizan los desplazamientos, repitiendo el proceso hasta que el incremento relativo es menor que la tolerancia.

Los scripts `practica1.m` y `practica2.m` contienen los datos del problema, llaman a estas funciones, muestran el nodo con mayor desplazamiento y la barra con mayor tensión y dibujan el resultado con `Funcion_plot.m`.

## Resultados

| | Análisis lineal | Análisis no lineal |
|---|---|---|
| Mayor desplazamiento | nodo 6: 8,733·10⁻⁶ m | nodo 6: 8,733·10⁻⁶ m |
| Mayor tensión de tracción | barra 24: 103,9 kPa | barra 24: 103,9 kPa |
| Iteraciones | — | 2 |

Con cargas de 1 kN sobre barras de acero, los desplazamientos son del orden de micras, por lo que ambos análisis coinciden (diferencia relativa de 3·10⁻⁶). Este resultado es el esperado, ya que la no linealidad geométrica solo se aprecia cuando los desplazamientos son grandes.

## Verificación

El programa se ha probado con GNU Octave 11. En el análisis lineal, los desplazamientos y las tensiones coinciden con los de una solución independiente escrita en Python con NumPy, con un error relativo de 2·10⁻¹⁵. Para validar el análisis no lineal se ha utilizado además una celosía de dos barras rebajada con solución exacta: con la carga que provoca un descenso de 10 cm, el análisis no lineal recupera exactamente ese valor en 7 iteraciones, mientras que el lineal se queda en 5,7 cm.

## Correcciones respecto a la entrega original

El historial conserva las versiones entregadas tal cual y, en commits posteriores (2026), las correcciones necesarias para que el programa funcione correctamente.

En el análisis lineal, el módulo de Young estaba escrito como `materiales = [2,1e11]` en lugar de `2.1e11`, de modo que las barras tenían E = 2 Pa y se obtenían desplazamientos de casi 3.000 km. Además, el ángulo de cada barra se calculaba con `acosd`, que siempre devuelve un valor entre 0° y 180° y no distingue las barras ascendentes de las descendentes, por lo que se sustituyó por `atan2d`. En el cálculo de tensiones se reutilizaban las coordenadas de la última barra, los desplazamientos del nodo final estaban en orden (uy, ux) y se dividía entre el índice del área en lugar de entre el área. Por último, la comprobación del apoyo en y consultaba la columna correspondiente a x, y se ajustó el dibujo para que la deformada se escale automáticamente.

En cuanto al análisis no lineal, la versión entregada estaba sin terminar y no llegaba a ejecutarse. Se completó el bucle de Newton-Raphson conservando la estructura del código y la función `Kt` originales.

## Cómo ejecutarlo

En MATLAB o GNU Octave:

```matlab
cd practica2
practica2
```

Para ver únicamente el análisis lineal, puede ejecutarse `practica1` desde su carpeta.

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

*Prácticas de la asignatura de Simulación de Materiales y Estructuras, Grado en Ingeniería Informática y Tecnologías Virtuales (Universidad Loyola).*
