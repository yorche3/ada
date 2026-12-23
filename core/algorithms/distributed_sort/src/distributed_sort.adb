with Ada.Unchecked_Deallocation;

package body Distributed_Sort is

   procedure Free_Sequence is new Ada.Unchecked_Deallocation
     (Integer_Array, Integer_Array_Access);

   --  Tabla de conteo de Counting_Sort: en el monticulo, porque su tamano
   --  es proporcional al maximo y no cabe en la pila para entradas grandes.
   type Count_Table is array (Long_Long_Integer range <>) of Natural;
   type Count_Table_Access is access Count_Table;
   procedure Free_Table is new Ada.Unchecked_Deallocation
     (Count_Table, Count_Table_Access);

   --  Arreglo de cubetas de Bucket_Sort: una entrada por elemento, asi que
   --  tambien va en el monticulo.
   type Bucket_Array is array (Positive range <>) of Integer_Array_Access;
   type Bucket_Array_Access is access Bucket_Array;
   procedure Free_Buckets is new Ada.Unchecked_Deallocation
     (Bucket_Array, Bucket_Array_Access);

   --  Maximo de una secuencia no vacia (precondicion del pseudocodigo).
   --  Recorre por el rango de la secuencia, sin suponer que empiece en 1.
   function Maximum (Arr : Integer_Array) return Natural is
      Result : Natural := Arr (Arr'First);
   begin
      for I in Arr'First + 1 .. Arr'Last loop
         if Arr (I) > Result then
            Result := Arr (I);
         end if;
      end loop;
      return Result;
   end Maximum;

   --  Insercion en el sitio con desplazamientos (como en 05); apoyo de las
   --  cubetas de Bucket_Sort. Recorre por el rango, sin suponer base 1.
   procedure Insertion_Sort (Arr : in out Integer_Array) is
   begin
      for I in Arr'First + 1 .. Arr'Last loop
         declare
            Key : constant Natural := Arr (I);
            J : Integer := I - 1;
         begin
            while J >= Arr'First and then Arr (J) > Key loop
               Arr (J + 1) := Arr (J);
               J := J - 1;
            end loop;
            Arr (J + 1) := Key;
         end;
      end loop;
   end Insertion_Sort;

   --  Indice de la cubeta de `Value` en 1 .. N: la formula de la referencia
   --  `floor (Value * N / (Max_Val + 1))`, calculada en 64 bits para no
   --  desbordar `Value * N` ni `Max_Val + 1` con Natural de 32 bits.
   function Bucket_Index
     (Value : Natural; N : Positive; Max_Val : Natural) return Positive
   is
      Bucket : constant Long_Long_Integer :=
        Long_Long_Integer (Value) * Long_Long_Integer (N)
        / (Long_Long_Integer (Max_Val) + 1);
   begin
      --  Bucket queda en 0 .. N - 1; las cubetas de Ada van de 1 a N.
      return Positive (Natural (Bucket) + 1);
   end Bucket_Index;

   function Bucket_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access
   is
   begin
      if Arr = null then
         return null;
      end if;

      declare
         N : constant Natural := Arr.all'Length;
         Result : constant Integer_Array_Access := new Integer_Array (1 .. N);
      begin
         if N <= 1 then
            --  Copia: la salida es nueva, tambien para 0 o 1 elementos.
            Result.all := Arr.all;
            return Result;
         end if;

         declare
            Max_Val : constant Natural := Maximum (Arr.all);
            --  Arreglo de contadores por cubeta, para determinar el
            --  tamano de cada una.
            Counts  : Integer_Array_Access :=
              new Integer_Array'(1 .. N => 0);
            --  Cursors para cada cubeta, indicando la siguiente posicion
            --  libre.
            Cursors : Integer_Array_Access :=
              new Integer_Array'(1 .. N => 0);
            --  Arreglo de cubetas, cada una con su propio arreglo dinamico.
            Buckets : Bucket_Array_Access := new Bucket_Array'(1 .. N => null);
            --  Posicion actual en la salida, para volcar las cubetas
            --  ordenadas.
            Pos  : Positive;
            Next : Natural := 0;
         begin
            --  Reparto en dos pasadas: contar por cubeta y, ya con el tamano
            --  exacto de cada una, colocar cada valor con su cursor.
            for I in Arr.all'Range loop
               Pos := Bucket_Index (Arr.all (I), N, Max_Val);
               Counts (Pos) := Counts (Pos) + 1;
            end loop;
            for I in 1 .. N loop
               Buckets (I) := new Integer_Array (1 .. Counts (I));
            end loop;
            for I in Arr.all'Range loop
               Pos := Bucket_Index (Arr.all (I), N, Max_Val);
               Cursors (Pos) := Cursors (Pos) + 1;
               Buckets (Pos) (Cursors (Pos)) := Arr.all (I);
            end loop;

            --  Cada cubeta se ordena con insercion propia, se vuelca a la
            --  salida en orden de cubeta y se libera al dejar de hacer falta.
            for I in 1 .. N loop
               Insertion_Sort (Buckets (I).all);
               for J in 1 .. Counts (I) loop
                  Next := Next + 1;
                  Result (Next) := Buckets (I) (J);
               end loop;
               Free_Sequence (Buckets (I));
            end loop;
            --  Ya solo queda Result; se liberan los arreglos de trabajo.
            Free_Sequence (Counts);
            Free_Sequence (Cursors);
            Free_Buckets (Buckets);
         end;
         return Result;
      end;
   end Bucket_Sort;

   function Shell_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access
   is
   begin
      --  1. Si Arr = null, devolver null (fallo, sin excepciones).
      if Arr = null then
         return null;
      end if;

      declare
         --  2. n := Arr'Length; gap := n / 2. Natural: n puede ser 0.
         N   : constant Natural := Arr.all'Length;
         Gap : Natural := N / 2;
      begin
         --  3. Mientras gap > 0: inserción con brecha y gap := gap / 2.
         while Gap > 0 loop
            for I in Arr.all'First + Gap .. Arr.all'Last loop
               declare
                  --  temp := arr[i]; j := i (indices reales, base 'First).
                  Temp : constant Natural := Arr.all (I);
                  J    : Positive := I;
               begin
                  --  j >= gap (base 0) es J - Gap dentro de la secuencia.
                  while J >= Arr.all'First + Gap
                    and then Arr.all (J - Gap) > Temp
                  loop
                     Arr.all (J) := Arr.all (J - Gap);
                     J := J - Gap;
                  end loop;
                  Arr.all (J) := Temp;
               end;
            end loop;
            Gap := Gap / 2;
         end loop;
      end;
      --  4. Se devuelve la misma secuencia: in-place, sin copia.
      return Arr;
   end Shell_Sort;

   function Counting_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access
   is
   begin
      --  1. Entrada ausente: indicador de fallo (null), sin excepciones.
      if Arr = null then
         return null;
      end if;

      declare
         N      : constant Natural := Arr.all'Length;
         Output : constant Integer_Array_Access := new Integer_Array (1 .. N);
      begin
         --  2. Vacio o un elemento: salida nueva copia del argumento, sin
         --  construir la tabla.
         if N <= 1 then
            Output.all := Arr.all;
            return Output;
         end if;

         declare
            --  3. Tabla de tamano k = max_val + 1; Count (x + 1) es el
            --  contador de la clave x (base 1 frente a la base 0 del
            --  pseudocodigo). K y los indices se calculan en 64 bits para
            --  que max_val + 1 no desborde; la tabla de k celdas es la
            --  memoria de la referencia, proporcional al maximo.
            Max_Val : constant Natural := Maximum (Arr.all);
            K       : constant Long_Long_Integer :=
              Long_Long_Integer (Max_Val) + 1;
            Count   : Count_Table_Access := new Count_Table'(1 .. K => 0);
         begin
            --  4. Frecuencias de cada clave.
            for X in Arr.all'Range loop
               declare
                  Key : constant Long_Long_Integer :=
                    Long_Long_Integer (Arr.all (X)) + 1;
               begin
                  Count (Key) := Count (Key) + 1;
               end;
            end loop;
            --  5. Acumulados: fin exclusivo del grupo de cada clave.
            for I in 2 .. K loop
               Count (I) := Count (I) + Count (I - 1);
            end loop;
            --  6. De derecha a izquierda: colocacion estable, cada elemento
            --  ocupa la ultima posicion libre de su grupo.
            for I in reverse Arr.all'Range loop
               declare
                  Key  : constant Long_Long_Integer :=
                    Long_Long_Integer (Arr.all (I)) + 1;
                  Slot : constant Natural := Count (Key);
               begin
                  Output (Slot) := Arr.all (I);
                  Count (Key) := Slot - 1;
               end;
            end loop;
            --  La tabla ya no hace falta; Output es de quien llama.
            Free_Table (Count);
         end;
         --  7. Se devuelve la salida nueva.
         return Output;
      end;
   end Counting_Sort;

   procedure Counting_Sort_By_Digit
     (Arr : Integer_Array; Exp : Positive; Output : out Integer_Array)
   is
      Count : array (1 .. 10) of Natural := (others => 0);
      Digit : Natural;
   begin
      --  Pasos del pseudocodigo:
      --  1. count : 10 contadores a 0; output : buffer de Arr'Length.
      --  2. Para cada x de Arr: digit := div (x, Exp) mod 10;
      --     count(digit) := count(digit) + 1.
      for X in Arr'Range loop
         Digit := (Arr (X) / Exp) mod 10;
         Count (Digit + 1) := Count (Digit + 1) + 1;
      end loop;
      --  3. Para i de 1 a 9: count(i) := count(i) + count(i - 1).
      for I in 2 .. 10 loop
         Count (I) := Count (I) + Count (I - 1);
      end loop;
      --  4. De derecha a izquierda, para ser estable por digito:
      --     digit := div (x, Exp) mod 10; output(count(digit) - 1) := x;
      --     count(digit) := count(digit) - 1.
      for X in reverse Arr'Range loop
         Digit := (Arr (X) / Exp) mod 10;
         Output (Output'First + Count (Digit + 1) - 1) := Arr (X);
         Count (Digit + 1) := Count (Digit + 1) - 1;
      end loop;
   end Counting_Sort_By_Digit;

   function Radix_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access
   is
   begin
      --  Pasos del pseudocodigo:
      --  1. Si Arr = null, devolver null (fallo, sin excepciones).
      if Arr = null then
         return null;
      end if;
      --  2. Si Arr'Length <= 1, devolver la secuencia sin ejecutar pasadas.
      if Arr.all'Length <= 1 then
         return Arr;
      end if;
      declare
         N       : constant Natural := Arr.all'Length;
         Max_Val : constant Integer := Maximum (Arr.all);
         Exp     : Positive := 1;
         Result  : constant Integer_Array_Access := new Integer_Array (1 .. N);
         Buffer  : Integer_Array_Access := new Integer_Array (1 .. N);
         --  Doble buffer: cada pasada lee de Source y escribe en Target, y
         --  se alternan Result y Buffer para no reservar por pasada.
         Source  : Integer_Array_Access := Arr;
         Target  : Integer_Array_Access := Result;
      begin
         --  3. max_val := Maximum (Arr.all); exp := 1.
         --  4. Mientras div (max_val, exp) > 0 (pasadas LSD, de menos a mas):
         --     counting_sort_by_digit (source, exp, target);
         --     si exp > div (max_val, 10) terminar;
         --     exp := exp * 10 (sin desbordar).
         while Max_Val / Exp > 0 loop
            Counting_Sort_By_Digit (Source.all, Exp, Target.all);
            Source := Target;
            Target := (if Target = Result then Buffer else Result);
            exit when Exp > Max_Val / 10;
            Exp := Exp * 10;
         end loop;
         --  5. Si la ultima pasada escribio en Buffer, se vuelca a Result.
         if Source /= Result then
            Result.all := Source.all;
         end if;
         Free_Sequence (Buffer);
         return Result;
      end;
   end Radix_Sort;
end Distributed_Sort;
