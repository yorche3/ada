# Efficient Sort — Ada

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **Ada**, usando el patrón **biblioteca (`--lib`) + subproyecto de pruebas (`tests/`, `--bin`)** con [AUnit](https://github.com/AdaCore/aunit) y **Alire** como gestor de dependencias. Se implementan de forma manual y comparativa **Quick Sort**, **Merge Sort**, **Heap Sort** y ordenamiento mediante árbol rojo-negro (**Left-Leaning Red-Black Tree - LLRB 2-3**).

Implementation of the [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) specification in **Ada**, using the **library (`--lib`) + test subproject (`tests/`, `--bin`)** pattern with [AUnit](https://github.com/AdaCore/aunit) and **Alire** as dependency manager. It manually implements and compares **Quick Sort**, **Merge Sort**, **Heap Sort**, and balanced red-black tree sorting (**Left-Leaning Red-Black Tree - LLRB 2-3**).

---

## 📂 Archivos y estructura / Files & Structure

### Raíz del proyecto / Project root (`--lib`)

| Archivo / File | Propósito / Purpose |
|----------------|---------------------|
| [`src/efficient_sort.ads`](src/efficient_sort.ads) | Especificación del paquete: tipos `Integer_Array`, `Integer_Array_Access`, funciones de dominio `Quick_Sort`, `Merge_Sort`, `Heap_Sort`, `Red_Black_Tree_Sort`, y superficie de inspección (Vía B) `Heap_Build`, `Heap_Sift_Down`, `Tree_View`, `Tree_Color`, `Node_View`, `Node_View_Array`. Parte privada encapsula `Node` y `Node_Access`. |
| [`src/efficient_sort.adb`](src/efficient_sort.adb) | Implementación de partición Hoare con pivote central, fusión con buffer auxiliar preasignado, max-heap plano con `sift_down` iterativo, inserción LLRB con balanceo (rotaciones izquierda/derecha y cambio de color), recorrido in-order, y liberación de memoria manual con `Ada.Unchecked_Deallocation`. |
| [`efficient_sort.gpr`](efficient_sort.gpr) | Proyecto GPRbuild de la biblioteca; compila la librería estática `lib/libEfficient_Sort.a`. |
| [`alire.toml`](alire.toml) | Manifiesto Alire — nombre `efficient_sort`, versión, autor, licencia `GPL-3.0-or-later`. |
| [`.gitignore`](.gitignore) | Ignora los artefactos generados por la compilación: `obj/`, `lib/`, `alire/` y `config/`. |

### Subproyecto de pruebas / Test subproject (`tests/`, `--bin`)

| Archivo / File | Propósito / Purpose |
|----------------|---------------------|
| [`tests/src/efficient_sort_tests.ads`](tests/src/efficient_sort_tests.ads) | Definición del fixture `Sort_Test` (deriva de `AUnit.Test_Cases.Test_Case`), puntero funcional `Sort_Function`, enumerador `Algorithm_Kind`, y rutinas de prueba compartidas. |
| [`tests/src/efficient_sort_tests.adb`](tests/src/efficient_sort_tests.adb) | Implementación de las 12 pruebas de ordenamiento/ausencia/propiedad y las pruebas de invariantes estructurales para `Heap` y `Red_Black` (verificación de ABB, raíz negra, ausencia de enlace rojo-rojo, igual altura negra y balance LLRB en `test/`). |
| [`tests/src/efficient_sort_suite.ads`](tests/src/efficient_sort_suite.ads) / [`.adb`](tests/src/efficient_sort_suite.adb) | Creación y registro de suites en AUnit para los 4 algoritmos bajo prueba. |
| [`tests/src/tests.adb`](tests/src/tests.adb) | Punto de entrada del ejecutable de pruebas — ejecuta la suite mediante `AUnit.Run.Test_Runner_With_Status` y `AUnit.Reporter.Text`. |
| [`tests/tests.gpr`](tests/tests.gpr) | Proyecto GPRbuild del ejecutable de pruebas (`Main` = `tests.adb`). |
| [`tests/alire.toml`](tests/alire.toml) | Dependencias de pruebas: crate local `efficient_sort` (pin `..`) y `aunit ^26.0.0`. |
| [`tests/.gitignore`](tests/.gitignore) | Ignora `obj/`, `bin/`, `alire/` y `config/` del subproyecto. |

**Estructura de directorios / Directory structure:**

```text
efficient_sort/                     # Biblioteca / Library (alr init --lib --in-place)
├── src/
│   ├── efficient_sort.ads          # Contrato y superficie de inspección Vía B
│   └── efficient_sort.adb          # Implementación de algoritmos y LLRB
├── tests/                          # Subproyecto de pruebas / Test subproject (alr init --bin)
│   ├── src/
│   │   ├── efficient_sort_tests.ads / .adb   # Fixture y casos de prueba
│   │   ├── efficient_sort_suite.ads / .adb   # Suite agregada AUnit
│   │   └── tests.adb                         # Punto de entrada / Entry point
│   ├── tests.gpr                   # Proyecto GPRbuild de pruebas
│   ├── alire.toml                  # Dependencias (local + aunit)
│   └── .gitignore
├── efficient_sort.gpr              # Proyecto GPRbuild de la biblioteca
├── alire.toml                      # Manifiesto Alire
├── .gitignore
├── obj/                            # Objetos (generado) / Objects (generated)
├── lib/                            # Biblioteca compilada (generado) / Compiled library (generated)
├── alire/                          # Dependencias resueltas (generado) / Resolved dependencies (generated)
└── config/                         # Configuración autogenerada por Alire (generado)
```

**Desviación respecto a la ubicación esperada / Deviation from the expected location:** la especificación propone `src/efficient_sort.ext` y una carpeta `test/` (singular) con `efficient_sort_test.ext` y `run_tests.ext`. El layout real adopta la convención idiomática de Ada y Alire en este monorepo: `src/` con el par `.ads`/`.adb` y un subproyecto independiente **`tests/`** (plural) que compila un ejecutable binario AUnit con suite modular.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se construyó con las herramientas oficiales de Alire (`alr init --lib --in-place` para la biblioteca y `alr init --bin tests` para el ejecutable de pruebas). La implementación de los cuatro algoritmos es completamente manual y autónoma, sin recurrir a paquetes de ordenación o estructuras de datos de la biblioteca estándar de Ada (`Ada.Containers`). Se implementó un tipo de registro `Node` con enlaces recursivos en memoria dinámica para el árbol balanceado LLRB, y un array plano para el montículo binario (`Heap`).

**EN:** The project was built using official Alire tooling (`alr init --lib --in-place` for the library and `alr init --bin tests` for the test binary). All four algorithms are implemented entirely manually, without delegating to standard Ada sorting or container packages (`Ada.Containers`). A custom `Node` record type with dynamic memory pointers is used for the LLRB balanced tree, alongside a flat array for the binary heap.

**Comandos de inicialización ejecutados / Initialisation commands run:**

```bash
alr -n init --lib --in-place efficient_sort
alr -n init --bin tests
cd tests && alr with efficient_sort --use=..
cd tests && alr with aunit
```

---

## 📄 Configuración clave / Key Configuration

| Archivo / File | Qué aporta / What it provides |
|----------------|-------------------------------|
| `efficient_sort.gpr` | Proyecto GPRbuild de biblioteca: `Source_Dirs ("src/", "config/")`, `Library_Name` y `Library_Version` generados por Alire, tipo de biblioteca estática y switches de compilación. |
| `tests/tests.gpr` | Proyecto GPRbuild de pruebas: `Main` = `tests.adb`, `Exec_Dir` = `bin`, enlace con el crate local `efficient_sort` y con la biblioteca AUnit. |
| `alire.toml` | Manifiesto Alire: crate `efficient_sort`, versión `0.1.0-dev`, licencia `GPL-3.0-or-later`. |
| `tests/alire.toml` | Manifiesto del crate de pruebas: `[[depends-on]] efficient_sort = "*"` con `[[pins]] path = '..'` y `[[depends-on]] aunit = "^26.0.0"`. |

---

## 🚀 Compilación y ejecución / Build & Run

```bash
alr build
alr -C tests run
```

**Salida real / Actual output:**

```text
$ alr build
Note: Building efficient_sort=0.1.0-dev/efficient_sort.gpr...
Compile
   [Ada]          efficient_sort_config.ads
Build Libraries
   [gprlib]       Efficient_Sort.lexch
   [archive]      libEfficient_Sort.a
   [index]        libEfficient_Sort.a
Success: Build finished successfully in 0.35 seconds.

$ alr -C tests run
Note: Building tests=0.1.0-dev/tests.gpr...
Bind
   [gprbind]      tests.bexch
   [Ada]          tests.ali
Link
   [link]         tests.adb
Success: Build finished successfully in 0.53 seconds.

OK Quick_Sort : Unordered sequence
OK Quick_Sort : Sequence with duplicates
OK Quick_Sort : All equal
OK Quick_Sort : Ascending
OK Quick_Sort : Reverse-ordered sequence
OK Quick_Sort : Odd and even sizes
OK Quick_Sort : Sequence with negatives
OK Quick_Sort : Two elements
OK Quick_Sort : Repeated negatives
OK Quick_Sort : Single element and empty
OK Quick_Sort : Absent input
OK Quick_Sort : Ownership
OK Merge_Sort : Unordered sequence
OK Merge_Sort : Sequence with duplicates
OK Merge_Sort : All equal
OK Merge_Sort : Ascending
OK Merge_Sort : Reverse-ordered sequence
OK Merge_Sort : Odd and even sizes
OK Merge_Sort : Sequence with negatives
OK Merge_Sort : Two elements
OK Merge_Sort : Repeated negatives
OK Merge_Sort : Single element and empty
OK Merge_Sort : Absent input
OK Merge_Sort : Ownership
OK Heap_Sort : Unordered sequence
OK Heap_Sort : Sequence with duplicates
OK Heap_Sort : All equal
OK Heap_Sort : Ascending
OK Heap_Sort : Reverse-ordered sequence
OK Heap_Sort : Odd and even sizes
OK Heap_Sort : Sequence with negatives
OK Heap_Sort : Two elements
OK Heap_Sort : Repeated negatives
OK Heap_Sort : Single element and empty
OK Heap_Sort : Absent input
OK Heap_Sort : Ownership
OK Heap_Sort : Heap invariants
OK Red_Black_Tree_Sort : Unordered sequence
OK Red_Black_Tree_Sort : Sequence with duplicates
OK Red_Black_Tree_Sort : All equal
OK Red_Black_Tree_Sort : Ascending
OK Red_Black_Tree_Sort : Reverse-ordered sequence
OK Red_Black_Tree_Sort : Odd and even sizes
OK Red_Black_Tree_Sort : Sequence with negatives
OK Red_Black_Tree_Sort : Two elements
OK Red_Black_Tree_Sort : Repeated negatives
OK Red_Black_Tree_Sort : Single element and empty
OK Red_Black_Tree_Sort : Absent input
OK Red_Black_Tree_Sort : Ownership
OK Red_Black_Tree_Sort : Tree invariants

Total Tests Run:   50
Successful Tests:  50
Failed Assertions: 0
Unexpected Errors: 0
```

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `Quick_Sort` | `Integer_Array_Access → Integer_Array_Access` | Temporal: $O(n \log n)$ promedio, $O(n^2)$ peor.<br>Espacio auxiliar: $O(\log n)$ peor (pila). | Partición Hoare in-place con pivote en punto medio `Arr(Low + (High - Low) / 2)`. Recursión sobre partición menor e iteración sobre la mayor para garantizar cota de pila. Muta y devuelve el mismo contenedor. Retorna `null` si `Arr = null`. |
| `Merge_Sort` | `Integer_Array_Access → Integer_Array_Access` | Temporal: $O(n \log n)$ en todos los casos.<br>Espacio auxiliar: $O(n)$ (buffer). | Enfoque top-down con buffer preasignado `Buf`. Preserva la colección original y retorna una nueva secuencia asignada en el heap (`new Integer_Array`). Fusión estable con `<=` ante valores iguales. Retorna `null` si `Arr = null`. |
| `Heap_Sort` | `Integer_Array_Access → Integer_Array_Access` | Temporal: $O(n \log n)$ en todos los casos.<br>Espacio auxiliar: $O(1)$. | Max-heap plano sobre el propio array mutable. Construcción bottom-up en $O(n)$ con `Heap_Build` y extracciones sucesivas mediante intercambio y `Heap_Sift_Down`. Muta y devuelve el mismo contenedor. Retorna `null` si `Arr = null`. |
| `Red_Black_Tree_Sort` | `Integer_Array_Access → Integer_Array_Access` | Temporal: $O(n \log(d + 1))$ inserción, $\Theta(n)$ emisión in-order; $O(n \log n)$ peor.<br>Espacio auxiliar: $O(n)$ (árbol y salida). | Inserta elementos en árbol balanceado LLRB 2-3 con contador de duplicados positivo por clave (`Count`). Emite in-order preservando multiplicidad en nueva secuencia asignada. Libera memoria dinámica del árbol antes de retornar. Retorna `null` si `Arr = null`. |
| `Heap_Build` | `in out Integer_Array → —` | Temporal: $O(n)$.<br>Espacio auxiliar: $O(1)$. | Superficie de inspección (Vía B). Construye el max-heap aplicando `Heap_Sift_Down` desde los últimos padres hacia la raíz. |
| `Heap_Sift_Down` | `(in out Integer_Array, Integer, Integer) → —` | Temporal: $O(\log n)$.<br>Espacio auxiliar: $O(1)$. | Desciende la raíz comparando con el hijo mayor hasta restaurar la propiedad de max-heap. Valida límites sin excepciones en llamadas fuera de rango. |
| `Tree_View` | `Integer_Array → Node_View_Array` | Temporal: $O(n \log n)$.<br>Espacio auxiliar: $O(n)$. | Superficie de inspección (Vía B). Construye un árbol LLRB con la entrada y devuelve una instantánea plana de solo lectura en preorden (raíz en 1), liberando el árbol interno. Permite a `test/` verificar las invariantes estructurales. |

### Fundamento teórico y ejemplos razonados / Theoretical foundation & worked examples

#### 1. Quick Sort: Partición Hoare y recursión acotada
- **Idea e invariante:** El algoritmo elige un pivote (elemento central `Low + (High - Low) / 2`) y organiza el array en dos regiones: a la izquierda elementos `<= pivot` y a la derecha elementos `>= pivot`. Hoare escanea desde ambos extremos e intercambia elementos desubicados. Al cruzarse los índices (`I >= J`), se devuelve la frontera `J` (`Low <= J < High`).
- **Terminación y espacio de pila:** Al dividir en subproblemas estrictamente más pequeños, el proceso desciende hasta sub-arrays de tamaño 0 o 1. Para evitar que el peor caso degrade la pila a $O(n)$, el código recurre recursivamente sobre el subproblema de menor tamaño e itera (`while Low < High`) sobre el mayor, garantizando una profundidad máxima de pila de $O(\log n)$.
- **Ejemplo razonado:** Para `[2, 3, 1]`, `Low = 1`, `High = 3`. El pivote es `Arr(2) = 3`. El puntero `I` avanza hasta 2 (`3 >= 3`), y `J` retrocede hasta 3 (`1 <= 3`). Se intercambian `Arr(2)` y `Arr(3)`, quedando `[2, 1, 3]`. La frontera de Hoare devuelve `J = 2`. El algoritmo ordena `[2, 1]` en la siguiente llamada y el array queda totalmente ordenado como `[1, 2, 3]`.

#### 2. Merge Sort: Fusión ordenada y estabilidad
- **Idea e invariante:** Divide la secuencia recursivamente por la mitad hasta llegar a secuencias unitarias trivialmente ordenadas. Luego fusiona pares de subsecuencias ordenadas comparando sus cabezas. La invariante de fusión establece que en cada paso el menor elemento no procesado se traslada a la posición contigua del buffer auxiliar.
- **Estabilidad y coste:** Al resolver empates dando preferencia a la subsecuencia izquierda (`if Left_Val <= Right_Val`), los elementos iguales conservan su orden relativo original (estabilidad). Dividir a la mitad produce siempre $\lceil \log_2 n \rceil$ niveles, y cada nivel procesa $n$ elementos, asegurando una cota estricta de $O(n \log n)$ comparaciones independientemente de la distribución inicial.
- **Ejemplo razonado:** Para `[4, 1, 3, 2]`, se divide en `[4, 1]` y `[3, 2]`. Éstos se ordenan como `[1, 4]` y `[2, 3]`. En la fusión final, las cabezas son `1` y `2` (gana `1`), luego `4` y `2` (gana `2`), luego `4` y `3` (gana `3`), y finalmente el resto `4`, produciendo `[1, 2, 3, 4]`.

#### 3. Heap Sort: Max-heap plano y orden implícito
- **Idea e invariante:** Modela un árbol binario completo dentro de un array contiguo sin punteros, donde el nodo en índice `i` tiene hijos en `2*i` y `2*i + 1` (ajustado a la base 1 del slice). La invariante del max-heap asegura que `Arr(parent) >= Arr(child)`.
- **Construcción y extracción:** La construcción bottom-up procesa los nodos padre en orden inverso; como la mayoría de los nodos son hojas o están cerca de ellas, la suma ponderada de alturas converge a $O(n)$. Tras construir el heap, la raíz (máximo global) se intercambia con la última posición del heap activo, y se reduce el tamaño activo restaurando la propiedad mediante `sift_down`. Esto mantiene el prefijo como heap y el sufijo como secuencia ordenada ascendente.
- **Ejemplo razonado:** Para `[2, 1, 3]`, `Heap_Build` reubica el array como `[3, 1, 2]` (raíz 3). Se intercambia `3` con la última posición `Arr(3)`, dejando `[2, 1 | 3]`. Se aplica `sift_down` sobre `[2, 1]`, que ya es un heap. Luego se intercambia `2` con `Arr(2)`, resultando en `[1 | 2, 3]`, finalizando con el array completamente ordenado `[1, 2, 3]`.

#### 4. Red-Black Tree Sort: Balanceo LLRB 2-3 y recorrido in-order
- **Idea e invariante:** Representa un árbol 2-3 isomorfo mediante un árbol binario donde los enlaces rojos se inclinan estrictamente a la izquierda. Cumple las propiedades fundamentales: raíz negra, ausencia de dos enlaces rojos consecutivos, e idéntica altura negra en todos los caminos hacia hojas ausentes. Los duplicados se gestionan incrementando el campo `Count` del nodo existente, evitando duplicar nodos y rotaciones innecesarias.
- **Reparaciones y emisión:** Tras insertar recursivamente un nodo rojo: (1) si el enlace derecho es rojo y el izquierdo no, se rota a la izquierda (`Rotate_Left`); (2) si dos enlaces izquierdos seguidos son rojos, se rota a la derecha (`Rotate_Right`); (3) si ambos hijos son rojos, se cambian colores (`Flip_Colors`). La emisión in-order visita recursivamente subárbol izquierdo, repite la clave `Count` veces, y visita subárbol derecho, logrando ordenación en tiempo $\Theta(n)$.
- **Ejemplo razonado:** Insertar `[1, 2]` crea raíz `1` con hijo derecho rojo `2`; `Rotate_Left` lo convierte en nodo `2` con hijo izquierdo rojo `1`. Al insertar `3` en la derecha de `2`, ambos hijos de `2` (`1` y `3`) quedan rojos, disparando `Flip_Colors` que vuelve negros a ambos hijos y promueve rojo a la raíz, que finalmente se pinta de negro. El recorrido in-order emite `1, 2, 3`.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Puntero de acceso `Integer_Array_Access` para arrays dinámicos | Pasar arrays no restringidos por valor `Integer_Array` | Permite representar la ausencia conceptual de entrada mediante `null` (`absent`), y modelar semántica in-situ (mutación del mismo contenedor en Quick y Heap) distinguiéndola de la devolución de nuevas secuencias en Merge y LLRB. |
| Gestión de duplicados con campo `Count` en el nodo LLRB | Insertar nodos duplicados en subárbol izquierdo o derecho | Preserva exactamente la cota teórica de altura $O(\log(d + 1))$ (dependiente de claves distintas $d$), simplifica las rotaciones LLRB y evita desbalanceos espurios causados por secuencias de claves idénticas. |
| Invariantes LLRB 2-3 frente a árbol rojo-negro convencional | Rojo-negro convencional con punteros al padre | LLRB elimina la necesidad de punteros `Parent`, mantiene una correspondencia directa con árboles 2-3 y centraliza las reparaciones en solo tres transformaciones locales al regresar de la recursión. |
| Superficie de inspección Vía B (`Tree_View` y `Heap_Build`/`Heap_Sift_Down`) | Mover la suite dentro de la misma unidad o relajar encapsulación (`private`) | Ada separa estrictamente la especificación `.ads` de las pruebas en subproyecto Alire `tests/`. La Vía B autorizada por la especificación expone una vista plana de solo lectura `Node_View_Array`, manteniendo el tipo real `Node` y sus punteros estrictamente encapsulados en la parte `private`. |
| Liberación explícita con `Ada.Unchecked_Deallocation` | Dejar los nodos sin liberar esperando recolección | Ada no cuenta con recolector de basura automático. `Red_Black_Tree_Sort` libera recursivamente el árbol construido antes de retornar el array ordenado, evitando fugas de memoria. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `arr is absent` devuelve `absent` | Parámetro `Arr : Integer_Array_Access` con verificación `if Arr = null then return null;` | En Ada, los tipos por valor no admiten estado nulo. Se utiliza un tipo de acceso (`access all Integer_Array`), donde `null` representa la ausencia conceptual sin recurrir a excepciones ni centinelas numéricos. |
| Índices de arrays basados en 0 en el pseudocódigo | Índices genéricos `Arr'First .. Arr'Last` y base 1 para vistas e índices de heap | Ada soporta arrays con rangos arbitrarios. El código respeta `Arr'Range` y normaliza la aritmética de hijos del heap (`2*R - Arr'First + 1`) y de vistas LLRB (raíz en 1, 0 para ausente). |
| Ubicación esperada `src/efficient_sort.ext` y `test/run_tests.ext` | `src/efficient_sort.ads` / `.adb` y subproyecto `tests/` (`tests.adb`) | Convención estándar del gestor Alire y del compilador GNAT/GPRbuild en Ada, compartida con las demás implementaciones del repositorio. |
| Helpers de verificación Vía B | Funciones `Tree_View`, `Heap_Build`, `Heap_Sift_Down` expuestas en el `.ads` público | La suite de pruebas vive en un subproyecto Alire separado (`tests/`) sin visibilidad de la sección `private` del paquete. La especificación autoriza expresamente esta superficie de inspección de solo lectura. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `Quick_Sort` | Entrada ausente (`null`) | `null` | `Quick_Sort(null) = null` |
| `Merge_Sort` | Entrada ausente (`null`) | `null` | `Merge_Sort(null) = null` |
| `Heap_Sort` | Entrada ausente (`null`) | `null` | `Heap_Sort(null) = null` |
| `Red_Black_Tree_Sort` | Entrada ausente (`null`) | `null` | `Red_Black_Tree_Sort(null) = null` |
| `Heap_Sift_Down` | Parámetros fuera de rango (`Root < Arr'First`, `Root > Last`, `Last > Arr'Last`) | Retorno silencioso sin mutación | `Heap_Sift_Down(Arr, 10, 5)` no modifica `Arr` |
| Entrada nula / ausente | Ausencia en contenedor | `null` de `Integer_Array_Access` | Se distingue de array vacío presente `[ ]` (`Length = 0`) |

---

## ✅ Cobertura de pruebas / Test coverage

La suite ejecuta **50 pruebas** con AUnit (12 casos comunes por algoritmo × 4 algoritmos = 48 pruebas, más 1 prueba de invariantes de Heap y 1 prueba de invariantes de Árbol LLRB). Todas concluyen en estado exitoso (`OK`).

### Trazabilidad caso → prueba para cada algoritmo (`Quick_Sort`, `Merge_Sort`, `Heap_Sort`, `Red_Black_Tree_Sort`)

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| Secuencia desordenada / Unordered sequence (`[12, 11, 13, 5, 6, 7]`) | Sí / Yes | `Test_Unordered` | Verifica salida `[5, 6, 7, 11, 12, 13]`. |
| Secuencia con duplicados / Duplicates (`[4, 10, 3, 5, 1, 4]`) | Sí / Yes | `Test_Duplicates` | Verifica salida `[1, 3, 4, 4, 5, 10]`. |
| Todos iguales / All equal (`[5, 5, 5]`) | Sí / Yes | `Test_All_Equal` | Verifica estabilidad y particiones sin estancamiento. |
| Ascendente / Ascending (`[1, 2, 3, 4, 5]`) | Sí / Yes | `Test_Ascending` | Verifica caso ya ordenado. |
| Inversamente ordenada / Reverse-ordered (`[9, 8, 7, 6, 5, 4]`) | Sí / Yes | `Test_Reverse` | Verifica salida `[4, 5, 6, 7, 8, 9]`. |
| Tamaño impar y par / Odd and even (`[3, 1, 2]` y `[4, 2, 1, 3]`) | Sí / Yes | `Test_Odd_And_Even` | Verifica `[1, 2, 3]` y `[1, 2, 3, 4]`. |
| Con negativos / Negatives (`[0, -5, 7, -2, 3]`) | Sí / Yes | `Test_Negatives` | Verifica orden con enteros negativos: `[-5, -2, 0, 3, 7]`. |
| Dos elementos / Two elements (`[2, 1]`, `[1, 2]`, `[1, 1]`) | Sí / Yes | `Test_Two_Elements` | Cubre invertido, ordenado e idéntico. |
| Negativos repetidos / Repeated negatives (`[-1, 0, -1]`) | Sí / Yes | `Test_Repeated_Negatives` | Verifica salida `[-1, -1, 0]`. |
| Un solo elemento y vacía / Single and empty (`[1]` y `[]`) | Sí / Yes | `Test_Single_And_Empty` | Verifica `[1]` y colección vacía presente `[]`. |
| Entrada ausente / Absent input (`absent`) | Sí / Yes | `Test_Absent` | Verifica retorno de `null` distinguiéndolo de `[]`, `[0]` y `[-1]`. |
| Propiedad e identidad / Ownership | Sí / Yes | `Test_Ownership` | Verifica mutación in-situ (`Result = Source`) en Quick/Heap y nueva copia (`Result /= Source`) en Merge/LLRB. |

### Pruebas de invariantes estructurales (Superficie de inspección)

| Caso de invariante / Invariant case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| Invariantes de Heap / Heap invariants | Sí / Yes | `Test_Heap_Invariants` | Verifica `Arr(parent) >= Arr(child)` tras construir (`Heap_Build`) y tras cada extracción sucesiva, además de prefijo `<= Arr(last)` y sufijo ordenado en tamaños pares e impares. |
| Invariantes de Árbol / Tree invariants | Sí / Yes | `Test_Tree_Invariants` | Inspecciona mediante `Tree_View` tras **cada inserción**: verifica orden ABB con cotas de ancestros, raíz negra, ausencia de enlace rojo-rojo, ausencia de enlaces rojos derechos (LLRB), igual altura negra en ambos subárboles y suma de contadores igual a las inserciones. Cubre rotación izquierda `[1, 2]`, rotación derecha `[3, 2, 1]`, combinadas `[3, 1, 2]`, propagación `1..7`, inversa `7..1`, duplicados, y secuencias de 15 elementos (ascendente, descendente y aleatoria). |

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Ninguna / None | Ninguno en el alcance del módulo | Los cuatro algoritmos cumplen estrictamente el contrato, la memoria dinámica del árbol y buffers temporales se liberan adecuadamente, y la suite cubre el 100% de los casos e invariantes exigidas. |

---

## 📝 Notas de implementación / Implementation Notes

- **Aislamiento y propiedad de contenedores:** `Quick_Sort` y `Heap_Sort` ordenan in-situ y devuelven el mismo puntero `Integer_Array_Access`. Por su parte, `Merge_Sort` y `Red_Black_Tree_Sort` no modifican el array original y devuelven una nueva instancia dinámica reservada con `new Integer_Array`.
- **Recursión acotada en Quick Sort:** Para evitar desbordamiento de pila en el peor caso ($O(n)$ marcos de llamada), la función `Quick_Help` recurre recursivamente sobre el subrango más pequeño y actualiza los límites de un bucle iterativo para procesar el subrango mayor.
- **Gestión de memoria:** En Ada no existe recolección de basura automática. `Red_Black_Tree_Sort` instancia `Ada.Unchecked_Deallocation` para liberar exhaustivamente todos los nodos del árbol LLRB una vez completada la emisión ordenada hacia el array de salida.
- **Manejo de ausencia:** El tipo de puntero de acceso `Integer_Array_Access` se evalúa antes de consultar cualquier atributo como `'Length` o `'Range`. La entrada `null` retorna inmediatamente `null` sin levantar excepciones (`Constraint_Error`), garantizando la regla de ausencia sin excepciones de Fase 1.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](https://yorche3.github.io/programming_languages/core/00_Project_Initialization_Guide/) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](https://yorche3.github.io/programming_languages/AGENT_Template/) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](https://yorche3.github.io/programming_languages/WORKFLOW/) |
| Documentación oficial del lenguaje / Language official docs | [GNAT & Alire Documentation](https://alire.ada.dev/docs/) · [AUnit Reference Manual](https://github.com/AdaCore/aunit) |

---

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
