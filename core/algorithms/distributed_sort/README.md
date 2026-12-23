# Distributed Sort — Ada

Implementación de la especificación [09 — Distributed Sort](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/09_Distributed_Sort.md) en **Ada**, con un enfoque manual y minimalista. Implementa `Counting_Sort`, `Radix_Sort`, `Bucket_Sort` y `Shell_Sort` sobre secuencias de `Natural` expuestas como acceso a arreglo sin restricción. Se construye y prueba con Alire, GPRbuild y el framework AUnit.

Implementation of the [09 — Distributed Sort](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/09_Distributed_Sort.md) specification in **Ada**, with a manual, minimalist approach. It implements `Counting_Sort`, `Radix_Sort`, `Bucket_Sort` and `Shell_Sort` over `Natural` sequences exposed as an unconstrained array access. It builds and tests with Alire, GPRbuild and the AUnit framework.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `src/distributed_sort.ads` | Contrato público: tipos `Integer_Array` e `Integer_Array_Access` y las cuatro operaciones / Public contract: `Integer_Array` and `Integer_Array_Access` types and the four operations |
| `src/distributed_sort.adb` | Implementación de las cuatro operaciones y de sus helpers privados / Implementation of the four operations and their private helpers |
| `distributed_sort.gpr` | Proyecto de biblioteca GPRbuild (estática por defecto) / GPRbuild library project (static by default) |
| `alire.toml` | Manifiesto de Alire: nombre, versión y metadatos / Alire manifest: name, version and metadata |
| `config/` | Configuración generada por Alire (switches de compilación, versión) / Alire-generated configuration (compiler switches, version). Ignorada en git / Git-ignored |
| `tests/tests.gpr` | Proyecto ejecutable de pruebas / Test executable project |
| `tests/alire.toml` | Manifiesto de las pruebas, con dependencia en AUnit / Test manifest, depends on AUnit |
| `tests/src/tests.adb` | Punto de entrada: ejecuta la suite y propaga el fallo al proceso / Entry point: runs the suite and propagates failure to the process |
| `tests/src/distributed_sort_suite.ads/.adb` | Agrega las cinco rutinas de prueba / Aggregates the five test routines |
| `tests/src/distributed_sort_tests.ads/.adb` | Casos de la especificación y comprobación del caso ausente / Specification cases and the absent-input check |
| `.gitignore` | Excluye `obj/`, `lib/`, `alire/` y `config/` generados / Excludes generated `obj/`, `lib/`, `alire/` and `config/` |

**ES:** La especificación no fija una ubicación de archivos, así que el árbol sigue el layout de Alire que usan las bases del mismo lenguaje (`src/` para la biblioteca, `tests/` como subproyecto con su propio manifiesto). No hay un archivo por algoritmo: las cuatro operaciones comparten `distributed_sort.ads`.

**EN:** The specification does not fix a file location, so the tree follows the Alire layout used by the same-language references (`src/` for the library, `tests/` as a subproject with its own manifest). There is no file per algorithm: the four operations share `distributed_sort.ads`.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se organiza como paquete de Alire (`alire.toml`) con una biblioteca GPRbuild y un subproyecto de pruebas que depende de ella por ruta. Ninguna operación se delega en la biblioteca estándar de ordenación: el helper `Insertion_Sort` y el conteo de Radix están escritos a mano.

**EN:** The project is organised as an Alire package (`alire.toml`) with a GPRbuild library and a test subproject that depends on it by path. No operation delegates to a standard sorting library: the `Insertion_Sort` helper and Radix counting are hand-written.

**ES:** Los comandos de inicialización del paquete no se reejecutan aquí; por eso no se copian. Solo se documentan los comandos de compilación y prueba de la sección siguiente, que sí se ejecutaron.

**EN:** Package initialisation commands are not re-run here, so they are not copied. Only the build and test commands in the next section are documented, since those were actually run.

---

## 📄 Configuración clave / Key Configuration

- **`distributed_sort.gpr`**: `Library_Type` se elige con `DISTRIBUTED_SORT_LIBRARY_TYPE` o `LIBRARY_TYPE` (por defecto `static`). Los switches de compilación vienen de `config/distributed_sort_config.gpr`, que incluye `-gnatwa` (todos los warnings), `-gnatVa` (validez completa) y las comprobaciones de estilo `-gnaty`.
- **`alire.toml`**: versión `0.1.0-dev`, sin dependencias de ejecución.
- **`tests/alire.toml`**: depende de `aunit ^26.0.0` y fija `distributed_sort` por ruta (`path='..'`), así que las pruebas siempre enlazan la biblioteca local.
- **`tests/tests.gpr`**: `Main` es `tests.adb`; el ejecutable se escribe en `bin/`.

---

## 🚀 Compilación y ejecución / Build & Run

### Compilar la biblioteca / Build the library

```bash
alr build
```

### Ejecutar pruebas unitarias / Run unit tests

```bash
alr -C tests run
```

**Salida real / Actual output:**

```text
$ alr build
Note: Building distributed_sort=0.1.0-dev/distributed_sort.gpr...
Compile
   [Ada]          distributed_sort_config.ads
Build Libraries
   [gprlib]       Distributed_Sort.lexch
   [archive]      libDistributed_Sort.a
   [index]        libDistributed_Sort.a
Success: Build finished successfully in 0.33 seconds.

$ alr -C tests run
Note: Building tests=0.1.0-dev/tests.gpr...
Bind
   [gprbind]      tests.bexch
   [Ada]          tests.ali
Link
   [link]         tests.adb
Success: Build finished successfully in 0.46 seconds.

OK Counting_Sort
OK Radix_Sort
OK Shell_Sort
OK Bucket_Sort
OK Absent_Input

Total Tests Run:   5
Successful Tests:  5
Failed Assertions: 0
Unexpected Errors: 0
```

**ES:** Salida copiada de la última ejecución real, sin editar. La compilación completa con `-gnatwa` (forzada con `gprbuild -f`) terminó sin warnings ni errores, tanto en la biblioteca como en las pruebas.

**EN:** Output copied from the last real run, unedited. The full forced build with `-gnatwa` (`gprbuild -f`) finished with no warnings or errors, for both the library and the tests.

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `Counting_Sort (Arr)` | `Integer_Array_Access → Integer_Array_Access` | Θ(n + k) tiempo; O(n + k) espacio auxiliar, con `k = max + 1` / time Θ(n + k); O(n + k) auxiliary space, `k = max + 1` | Devuelve una salida nueva; la entrada no cambia. Para `n ≤ 1` devuelve una copia sin construir la tabla / Returns a new output; the input is unchanged. For `n ≤ 1` returns a copy without building the table |
| `Radix_Sort (Arr)` | `Integer_Array_Access → Integer_Array_Access` | Θ(n + d(n + b)) tiempo, `b = 10`, `d` pasadas; O(n) espacio auxiliar / time Θ(n + d(n + b)), `b = 10`, `d` passes; O(n) auxiliary space | Devuelve una salida nueva; la entrada no cambia. Para `n ≤ 1` devuelve **la misma** referencia de entrada / Returns a new output; the input is unchanged. For `n ≤ 1` returns **the same** input reference |
| `Bucket_Sort (Arr)` | `Integer_Array_Access → Integer_Array_Access` | O(n + Σnᵢ²) tiempo, peor caso O(n²); O(n) espacio auxiliar / time O(n + Σnᵢ²), worst case O(n²); O(n) auxiliary space | Devuelve una salida nueva; la entrada no cambia. Las cubetas se reservan en el montículo y se liberan al volcarlas / Returns a new output; the input is unchanged. Buckets are heap-allocated and freed after being copied out |
| `Shell_Sort (Arr)` | `Integer_Array_Access → Integer_Array_Access` (misma referencia / same reference) | O(n²) peor caso; O(1) auxiliar / worst case O(n²); O(1) auxiliary | **Modifica la entrada en el sitio** y devuelve la misma referencia. No es estable / **Mutates the input in place** and returns the same reference. Not stable |

### Counting: contar, acumular y colocar / Counting: count, accumulate and place

**ES:** La idea es no comparar claves. Se cuenta cuántas veces aparece cada clave, se acumula para saber dónde termina cada grupo y se coloca cada elemento en la última posición libre de su grupo. Leer la entrada de derecha a izquierda hace que los iguales conserven su orden, lo que la hace estable. *Invariante:* tras procesar un elemento, `Count (clave)` indica cuántas posiciones libres de su grupo quedan por la izquierda. *Terminación:* cada una de las tres fases es un bucle finito sobre `n` elementos o sobre `k` claves. *Coste:* contar y colocar son `Θ(n)`; acumular es `Θ(k)`; la tabla ocupa `k` celdas, así que el coste total es `Θ(n + k)` también en el peor caso.

**EN:** The idea is to avoid comparing keys. Count how many times each key appears, accumulate to know where each group ends, and place each element in the last free slot of its group. Reading the input right to left makes equal keys keep their order, so the sort is stable. *Invariant:* after processing an element, `Count (key)` gives the number of free slots of its group still to the left. *Termination:* each of the three phases is a finite loop over `n` elements or `k` keys. *Cost:* counting and placing are `Θ(n)`; accumulating is `Θ(k)`; the table holds `k` cells, so the total is `Θ(n + k)` even in the worst case.

**Ejemplo razonado / Worked example.** Entrada `[2, 0, 2, 1]` con `max = 2`, `k = 3`. Conteo: `[1, 1, 2]` para las claves 0, 1, 2. Acumulados: `[1, 2, 4]`, es decir, cada grupo termina en `1`, `2` y `4` (exclusivo). Colocación de derecha a izquierda: el `1` va a la posición 2, el `2` de la derecha a la 4, el `0` a la 1, el `2` de la izquierda a la 3. Resultado: `[0, 1, 2, 2]`. La implementación usa `Count (Key + 1)` porque su tabla es 1-based.

**EN:** Input `[2, 0, 2, 1]` with `max = 2`, `k = 3`. Counts: `[1, 1, 2]` for keys 0, 1, 2. Prefix sums: `[1, 2, 4]`, so each group ends at `1`, `2` and `4` (exclusive). Right-to-left placement: `1` goes to position 2, the right `2` to 4, `0` to 1, the left `2` to 3. Result: `[0, 1, 2, 2]`. The implementation uses `Count (Key + 1)` because its table is 1-based.

### Radix LSD: una pasada estable por dígito / Radix LSD: one stable pass per digit

**ES:** Cada pasada es un counting sort estable sobre un dígito decimal (`(x / Exp) mod 10`). Como las pasadas van de menos a más significativo y cada una es estable, al terminar la pasada `j` los elementos están ordenados por sus `j` dígitos inferiores: la pasada siguiente solo reordena según su dígito, y la estabilidad conserva el orden previo entre iguales de ese dígito. *Invariante:* tras la pasada `j`, la secuencia está ordenada según el número formado por los `j` dígitos menos significativos. *Terminación:* `Exp` se multiplica por 10 y el bucle sale cuando `Exp > max / 10`, así que hay tantas pasadas como dígitos tiene el máximo (`d`). *Coste:* cada pasada es `Θ(n + b)` con `b = 10`; con `d` pasadas y la búsqueda del máximo, `Θ(n + d(n + b))`. Si el máximo es 0, `d = 0` y solo se recorre la entrada.

**EN:** Each pass is a stable counting sort on one decimal digit (`(x / Exp) mod 10`). Passes run from least to most significant and each is stable, so after pass `j` the elements are ordered by their `j` lowest digits: the next pass only reorders by its digit, and stability keeps the previous order among equal digits. *Invariant:* after pass `j`, the sequence is ordered by the number formed by its `j` least significant digits. *Termination:* `Exp` is multiplied by 10 and the loop exits when `Exp > max / 10`, so there are as many passes as the maximum has digits (`d`). *Cost:* each pass is `Θ(n + b)` with `b = 10`; with `d` passes plus finding the maximum, `Θ(n + d(n + b))`. If the maximum is 0, `d = 0` and only the input scan is needed.

**Ejemplo razonado / Worked example.** Entrada `[21, 12, 11]`, `max = 21`, `d = 2`. Pasada de unidades (`Exp = 1`): `[21, 11, 12]`. Los dígitos de unidades son 1, 1 y 2; `21` y `11` comparten dígito 1 y conservan su orden relativo de entrada (`21` antes que `11`), y `12` va al final. Pasada de decenas (`Exp = 10`): `[11, 12, 21]`. La implementación alterna entre dos buffers (`Result` y `Buffer`) para no reservar memoria en cada pasada.

**EN:** Input `[21, 12, 11]`, `max = 21`, `d = 2`. Units pass (`Exp = 1`): `[21, 11, 12]`. Tens pass (`Exp = 10`): `[11, 12, 21]`. The implementation alternates between two buffers (`Result` and `Buffer`) so that it does not allocate on every pass.

### Bucket: distribuir por rango y reunir / Bucket: distribute by range and gather

**ES:** La idea es separar el rango de valores en `n` intervalos contiguos y ordenados. Cada valor `x` cae en la cubeta `floor(x · n / (max + 1))`, que es creciente en `x`: todas las cubetas de índice menor contienen valores menores que las de índice mayor. Por eso basta ordenar cada cubeta por separado y concatenarlas. *Invariante:* al terminar el reparto, cada cubeta contiene solo valores de su intervalo; al volcar la cubeta `i`, todos los valores ya volcados son menores o iguales. *Terminación:* son bucles finitos sobre `n` elementos y `n` cubetas. *Coste:* el reparto y la concatenación son `O(n)`; la inserción de cada cubeta cuesta `O(nᵢ²)`, así que el total es `O(n + Σnᵢ²)`. Con valores muy agrupados en una sola cubeta, `Σnᵢ²` llega a `n²`.

**EN:** The idea is to split the value range into `n` contiguous, ordered intervals. Each value `x` falls into bucket `floor(x · n / (max + 1))`, which is non-decreasing in `x`: lower-index buckets hold smaller values than higher-index ones. So it suffices to sort each bucket separately and concatenate. *Invariant:* once distribution ends, each bucket holds only values from its interval; when bucket `i` is copied out, all values already copied are less than or equal to its values. *Termination:* finite loops over `n` elements and `n` buckets. *Cost:* distribution and concatenation are `O(n)`; inserting each bucket costs `O(nᵢ²)`, so the total is `O(n + Σnᵢ²)`. If many values fall into a single bucket, `Σnᵢ²` reaches `n²`.

**Ejemplo razonado / Worked example.** Entrada `[8, 2, 4, 1]`, `n = 4`, `max = 8`, índice `floor(x · 4 / 9)`: `2 → 0`, `1 → 0`, `4 → 1`, `8 → 3`. Cubetas: `[2, 1]`, `[4]`, `[]`, `[8]`. Tras ordenar la primera (`[1, 2]`) y concatenar: `[1, 2, 4, 8]`. La cubeta se reserva con el tamaño exacto contado en una primera pasada, así que no crece dinámicamente.

**EN:** Input `[8, 2, 4, 1]`, `n = 4`, `max = 8`, index `floor(x · 4 / 9)`: `2 → 0`, `1 → 0`, `4 → 1`, `8 → 3`. Buckets: `[2, 1]`, `[4]`, `[]`, `[8]`. After sorting the first (`[1, 2]`) and concatenating: `[1, 2, 4, 8]`. Each bucket is allocated with its exact size counted in a first pass, so it never grows dynamically.

### Shell: inserciones con brechas, en el sitio / Shell: gapped insertions, in place

**ES:** Cada pasada hace una inserción sobre las subsecuencias de elementos separados por `gap`; la brecha se divide por dos hasta llegar a 1, donde la última pasada es una inserción normal sobre toda la secuencia. Las pasadas grandes dejan los elementos cerca de su posición final, y así la última pasada tiene menos trabajo. *Invariante:* tras una pasada con brecha `g`, cada subsecuencia de paso `g` está ordenada. *Terminación:* la brecha decrece estrictamente hasta 0. *Coste:* en el peor caso, con la secuencia de mitades de este módulo, `O(n²)`; la memoria auxiliar es `O(1)` (un `Temp`, un `J` y el índice), porque se desplaza en la misma secuencia. Como las pasadas con brecha no son estables, Shell tampoco lo es.

**EN:** Each pass performs an insertion over the subsequences of elements `gap` apart; the gap is halved until it reaches 1, where the last pass is an ordinary insertion over the whole sequence. Large passes leave elements near their final position, so the last pass has less work. *Invariant:* after a pass with gap `g`, each subsequence of step `g` is sorted. *Termination:* the gap strictly decreases to 0. *Cost:* in the worst case, with this module's halving sequence, `O(n²)`; auxiliary memory is `O(1)` (a `Temp`, a `J` and the index), since it shifts within the same sequence. Because gapped passes are not stable, Shell is not stable either.

**Ejemplo razonado / Worked example.** Entrada `[12, 34, 54, 2, 3]`, `n = 5`, brecha inicial `2`. Pasada con brecha 2 sobre las subsecuencias `[12, 54, 3]` y `[34, 2]`: `[3, 2, 12, 34, 54]`. Brecha 1: una inserción sobre toda la secuencia desplaza `2` y `3` a su sitio: `[2, 3, 12, 34, 54]`.

**EN:** Input `[12, 34, 54, 2, 3]`, `n = 5`, initial gap `2`. Gap-2 pass over the subsequences `[12, 54, 3]` and `[34, 2]`: `[3, 2, 12, 34, 54]`. Gap 1: a plain insertion over the whole sequence moves `2` and `3` into place: `[2, 3, 12, 34, 54]`.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Entrada y salida como `Integer_Array_Access` (acceso a arreglo sin restricción) / Input and output as `Integer_Array_Access` (unconstrained array access) | Devolver un `Integer_Array` restringido por valor / Return a constrained `Integer_Array` by value | El acceso admite `null`, que es el indicador de fallo de la especificación sin envolturas. Un arreglo por valor no puede ser nulo / Access admits `null`, the specification's failure indicator without wrappers. A value array cannot be null |
| `Shell_Sort` opera en el sitio y devuelve la misma referencia / `Shell_Sort` works in place and returns the same reference | Copiar la entrada y ordenar la copia / Copy the input and sort the copy | La especificación fija `O(1)` auxiliar sin copia. Una copia añadiría `O(n)` de memoria / The specification requires `O(1)` auxiliary without a copy. A copy would add `O(n)` memory |
| Radix con doble buffer / Radix with double buffer | Reservar una secuencia nueva en cada pasada / Allocate a new sequence on every pass | Dos reservas en total en lugar de `d`; el resultado observable es el mismo / Two allocations in total instead of `d`; the observable result is the same |
| Tabla de Counting indexada desde 1 (`clave + 1`) / Counting table indexed from 1 (`key + 1`) | Tabla con rango `0 .. max` / Table with range `0 .. max` | Se mantiene el formato 1-based del módulo en toda la implementación; ambas opciones son correctas / Keeps the module's 1-based format throughout; both options are correct |
| Radix devuelve la misma referencia para `n ≤ 1` / Radix returns the same reference for `n ≤ 1` | Copiar también en ese caso, como Counting y Bucket / Copy in that case too, as Counting and Bucket do | Evita una reserva inútil y cumple «retornan la secuencia» de la especificación / Avoids a useless allocation and meets the specification's "return the sequence" |
| Una rutina de prueba por algoritmo más una para la entrada ausente / One test routine per algorithm plus one for absent input | Una rutina por fila de la tabla / One routine per table row | Cada algoritmo tiene su contrato; las filas comparten fixture y helper `Check`. La entrada ausente es común a los cuatro / Each algorithm has its own contract; rows share the fixture and the `Check` helper. Absent input is shared by all four |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Secuencia indexable, índices desde 0 / Indexable sequence, indices from 0 | `Integer_Array (Positive range <>)`; los resultados siempre van de `1` a `N` / results always run from `1` to `N` | Ada indexa con cualquier tipo discreto; el rango `Positive` es el idiomático del módulo / Ada indexes with any discrete type; the `Positive` range is the module's idiomatic choice |
| Secuencia de enteros no negativos / Non-negative integer sequence | Elementos de tipo `Natural` / `Natural` elements | El tipo expresa el dominio común. Los negativos quedan fuera, como pide la especificación / The type expresses the common domain. Negatives are outside, as the specification requires |
| `counting_sort` usa `count[x]` con `x` desde 0 / `counting_sort` uses `count[x]` with `x` from 0 | Índice `Key + 1` en una tabla 1-based / Index `Key + 1` in a 1-based table | Adaptación de índice, no de resultado / Index adaptation, not result |
| `arr = counting_sort_by_digit(arr, exp)` reasigna una secuencia por pasada / reassigns a sequence per pass | Doble buffer `Result`/`Buffer` alternado / Alternating `Result`/`Buffer` double buffer | Misma salida, menos reservas; las pasadas siguen siendo estables / Same output, fewer allocations; passes remain stable |
| `shell_sort` devuelve el arreglo / `shell_sort` returns the array | Devuelve la misma referencia, modificada / Returns the same reference, modified | El contrato admite modificación en el sitio; cada prueba copia su fixture / The contract allows in-place modification; each test copies its fixture |
| Memoria implícita del pseudocódigo / Implicit memory in the pseudocode | Reservas con `new` y liberación con `Ada.Unchecked_Deallocation` para tablas, cubetas y buffers de trabajo / Allocations with `new` and `Ada.Unchecked_Deallocation` for tables, buckets and work buffers | Ada no tiene recolección de basura. Las reservas de trabajo se liberan dentro de la operación / Ada has no garbage collector. Work allocations are freed inside the operation |
| Salida nueva de Counting, Bucket y Radix / New output from Counting, Bucket and Radix | Reserva de la salida con `new`; el llamador es dueño de ella y debe liberarla / Output allocated with `new`; the caller owns it and must free it | No hay operación de liberación en el módulo. Ver _Limitaciones conocidas_ / The module has no release operation. See _Known limitations_ |
| Ubicación esperada / Expected location | No definida por la especificación; layout de Alire con `src/` y `tests/` / Not defined by the specification; Alire layout with `src/` and `tests/` | Mismo layout que las bases del lenguaje; no hay desviación porque la especificación no fija ruta / Same layout as the language references; no deviation because the specification fixes no path |
| Suite y runner / Suite and runner | `tests/` con `tests.gpr`, runner `tests.adb` con `Failed_Tests` si la suite falla / `tests/` with `tests.gpr`, runner `tests.adb` raising `Failed_Tests` if the suite fails | Mismo patrón de la base `data_structures_basics`; el proceso termina con error si falla una prueba / Same pattern as the `data_structures_basics` reference; the process exits with an error if a test fails |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `Counting_Sort` | Entrada ausente / Absent input | `null` | `Counting_Sort (null) = null` |
| `Radix_Sort` | Entrada ausente / Absent input | `null` | `Radix_Sort (null) = null` |
| `Bucket_Sort` | Entrada ausente / Absent input | `null` | `Bucket_Sort (null) = null` |
| `Shell_Sort` | Entrada ausente / Absent input | `null` | `Shell_Sort (null) = null` |
| Las cuatro / All four | Secuencia vacía `[]` / Empty sequence `[]` | No es un fallo: devuelve una secuencia de longitud 0 (`1 .. 0`), distinta de `null` / Not a failure: returns a length-0 sequence (`1 .. 0`), distinct from `null` | `Counting_Sort` devuelve `1 .. 0` / returns `1 .. 0` |
| Las cuatro / All four | Valor negativo / Negative value | No representable: el tipo `Natural` lo impide. Ver _Limitaciones conocidas_ / Not representable: the `Natural` type prevents it. See _Known limitations_ | — |

**ES:** Ninguna operación lanza excepciones por entrada ausente. No se usa `Option`/`Maybe`: `null` basta porque la entrada ausente se distingue de `[]` por el propio acceso, sin envoltorio.

**EN:** No operation raises exceptions for absent input. `Option`/`Maybe` is not used: `null` suffices because absent input is distinguished from `[]` by the access itself, with no wrapper.

---

## ✅ Cobertura de pruebas / Test coverage

Las 5 rutinas AUnit (`Test_Counting_Sort`, `Test_Radix_Sort`, `Test_Shell_Sort`, `Test_Bucket_Sort`, `Test_Absent_Input`) están en `tests/src/distributed_sort_tests.adb`. Cada caso de la especificación se compara con `Check`, que copia su fixture antes de ordenarlo. Aquí `Check_Common` aplica a cada algoritmo las filas comunes de vacío, unitario y `[3, 0, 3, 1]`.

The five AUnit routines (`Test_Counting_Sort`, `Test_Radix_Sort`, `Test_Shell_Sort`, `Test_Bucket_Sort`, `Test_Absent_Input`) are in `tests/src/distributed_sort_tests.adb`. Each specification case is compared with `Check`, which copies its fixture before sorting it. Here `Check_Common` applies the common empty, single and `[3, 0, 3, 1]` rows to every algorithm.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|:--:|---|---|
| `counting_sort` `[4, 2, 2, 8, 3, 3, 1]` → `[1, 2, 2, 3, 3, 4, 8]` | Sí / Yes | `Test_Counting_Sort`, `counting_sort 1` (l. 48) | — |
| `radix_sort` `[170, 45, 75, 90, 802, 24, 2, 66]` | Sí / Yes | `Test_Radix_Sort`, `radix_sort 2` (l. 57) | — |
| `shell_sort` `[12, 34, 54, 2, 3]` → `[2, 3, 12, 34, 54]` | Sí / Yes | `Test_Shell_Sort`, `shell_sort 3` (l. 69) | — |
| `counting_sort` `[0, 0, 1, 0]` → `[0, 0, 0, 1]` | Sí / Yes | `Test_Counting_Sort`, `counting_sort 4` (l. 50) | — |
| `bucket_sort` `[8, 2, 4, 1]` → `[1, 2, 4, 8]` | Sí / Yes | `Test_Bucket_Sort`, `bucket_sort 5` (l. 78) | — |
| `bucket_sort` `[5, 5, 5, 5]` | Sí / Yes | `Test_Bucket_Sort`, `bucket_sort 6` (l. 80) | — |
| `bucket_sort` `[2, 1, 0, 16]` → `[0, 1, 2, 16]` | Sí / Yes | `Test_Bucket_Sort`, `bucket_sort 7` (l. 82) | — |
| `bucket_sort` y `radix_sort` `[1000, 0, 10, 1000]` | Sí / Yes | `Test_Bucket_Sort`, `bucket_sort 8` (l. 84); `Test_Radix_Sort`, `radix_sort 8` (l. 59) | — |
| `radix_sort` `[21, 12, 11]` → `[11, 12, 21]` | Sí / Yes | `Test_Radix_Sort`, `radix_sort 9` (l. 61) | — |
| `radix_sort` `[0, 0]` | Sí / Yes | `Test_Radix_Sort`, `radix_sort 10` (l. 63) | — |
| `shell_sort` `[4, 0, 5, 1, 6, 2, 7, 3]` → `[0, 1, ..., 7]` | Sí / Yes | `Test_Shell_Sort`, `shell_sort 11` (l. 71) | — |
| Secuencia vacía `[]` y unitaria `[5]` (los cuatro) / Empty `[]` and single `[5]` (all four) | Sí / Yes | `Check_Common` en los cuatro tests / in all four tests (l. 40–41) | — |
| `[3, 0, 3, 1]` → `[0, 1, 3, 3]` (los cuatro) / (all four) | Sí / Yes | `Check_Common` (l. 42–43) | — |
| Entrada nula / Null input, los cuatro / all four | Sí / Yes | `Test_Absent_Input` (l. 89–99) | Fila de indicador de fallo, no de la tabla de casos / Failure-indicator row, not a table case |

**ES:** Trazabilidad: 13 filas de la especificación, todas cubiertas; 5 rutinas AUnit y 0 aserciones fallidas en la salida real. Las rutinas AUnit no son el número de casos: cada rutina agrupa las filas de su algoritmo. El caso `[3, 0, 3, 1]` aparece en la tabla de la especificación; no es un caso añadido.

**EN:** Traceability: 13 specification rows, all covered; 5 AUnit routines and 0 failed assertions in the real output. AUnit routines are not the case count: each groups the rows of its algorithm. The `[3, 0, 3, 1]` case appears in the specification's table; it is not an added case.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Sin operación de liberación: las secuencias devueltas por `Counting_Sort`, `Radix_Sort` y `Bucket_Sort` son asignaciones en el montículo que el llamador debe liberar / No release operation: sequences returned by `Counting_Sort`, `Radix_Sort` and `Bucket_Sort` are heap allocations the caller must free | Si el llamador no las libera, hay fugas de memoria / If the caller does not free them, memory leaks | El llamador usa `Ada.Unchecked_Deallocation` sobre `Integer_Array_Access`. Las pruebas no liberan sus copias ni sus resultados / The caller uses `Ada.Unchecked_Deallocation` on `Integer_Array_Access`. The tests do not free their copies or results |
| Valores negativos y mayores que `Natural'Last` no son representables / Negative values and values above `Natural'Last` are not representable | El dominio común no negativo se fuerza con el tipo; un valor fuera provoca `Constraint_Error` al construirlo, no dentro de la operación / The non-negative common domain is enforced by the type; an out-of-range value raises `Constraint_Error` when built, not inside the operation | Fuera del dominio común según la especificación / Outside the common domain per the specification |
| Si falla una reserva a mitad de una operación, las reservas ya hechas no se liberan / If an allocation fails mid-operation, allocations already made are not released | Solo afecta a la memoria ante un `Storage_Error` / Only affects memory on `Storage_Error` | Sin plan en esta fase: el manejo de excepciones de memoria no es objeto del módulo / No plan in this phase: memory-exception handling is outside the module's scope |

---

## 📝 Notas de implementación / Implementation Notes

**ES:** **Recursión y TCO:** el módulo no usa recursión; todos los algoritmos son bucles, así que no depende de la optimización de llamadas en cola. **Errores:** no hay excepciones propias; la entrada ausente es `null`. **Propiedad y copias:** la entrada de Counting, Bucket y Radix no se modifica; Shell sí, y devuelve la misma referencia. Las salidas nuevas pertenecen al llamador. **Helpers privados:** `Maximum` (recorre desde `'First`), `Insertion_Sort` (desplazamientos, usado por las cubetas), `Bucket_Index` (aritmética en `Long_Long_Integer` para que `Value * N` y `Max_Val + 1` no desborden), `Counting_Sort_By_Digit` (una pasada de Radix con 10 contadores). Ninguno es público: la especificación no pide inspeccionar nodos internos, así que no se exponen. **Pruebas:** AUnit con un único `Test_Suite`; cada prueba llama a `Check`, que copia el fixture antes de ordenarlo; `tests.adb` termina con error si la suite no pasa.

**EN:** **Recursion and TCO:** the module uses no recursion; every algorithm is a loop, so it does not depend on tail-call optimisation. **Errors:** no custom exceptions; absent input is `null`. **Ownership and copies:** the input of Counting, Bucket and Radix is not modified; Shell does modify it and returns the same reference. New outputs belong to the caller. **Private helpers:** `Maximum` (walks from `'First`), `Insertion_Sort` (shifts, used by buckets), `Bucket_Index` (arithmetic in `Long_Long_Integer` so that `Value * N` and `Max_Val + 1` do not overflow), `Counting_Sort_By_Digit` (one Radix pass with 10 counters). None is public: the specification does not require inspecting internal nodes, so none is exposed. **Tests:** AUnit with a single `Test_Suite`; each test calls `Check`, which copies the fixture before sorting it; `tests.adb` ends with an error if the suite fails.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón). / **EN:** Every specification case has its row in _Test coverage_ (or `Omitted` with a reason).
- [x] **ES:** Cada desviación del pseudocódigo, representación (incluyendo `Option`/`Maybe` por restricción para `absent`) o ubicación esperada está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation (including `Option`/`Maybe` by restriction for `absent`), or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`09_Distributed_Sort.md`](https://github.com/yorche3/programming_languages/blob/main/docs/core/algorithms/09_Distributed_Sort.md) |
| Guía por familias (si existe) / Family guide (if present) | [`09_Distributed_Sort.md`](https://github.com/yorche3/programming_languages/blob/main/docs/implementations/09_Distributed_Sort.md) — usada para las variantes y adaptaciones / used for variants and adaptations |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md): forma del README, layout `src/` + `tests/`, runner con `Failed_Tests` / README form, `src/` + `tests/` layout, runner with `Failed_Tests` |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md): dominio `Natural` en las firmas; no aporta patrón de overflow ni de variantes, que no aplican a este módulo / `Natural` domain in signatures; provides no overflow or variant pattern, which do not apply to this module |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](https://github.com/yorche3/programming_languages/blob/main/docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](https://github.com/yorche3/programming_languages/blob/main/docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](https://github.com/yorche3/programming_languages/blob/main/docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | No aplica / Not applicable — no se consultó una referencia oficial verificada en esta pasada / no verified official reference was consulted in this pass |

---

*[← Volver a Algoritmos](../README.md) | [↑ Inicio](https://github.com/yorche3/programming_languages)*
