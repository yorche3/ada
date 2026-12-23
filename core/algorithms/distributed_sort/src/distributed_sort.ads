package Distributed_Sort is
   type Integer_Array is array (Positive range <>) of Natural;
   type Integer_Array_Access is access all Integer_Array;

   --  Bucket_Sort: n cubetas sobre el rango [0, max_val], insercion propia en
   --  cada cubeta y concatenacion; O(n^2) en el peor caso. Devuelve una
   --  secuencia nueva sin modificar la entrada; null es la entrada ausente.
   function Bucket_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   --  Shell_Sort: inserción con brechas por mitades (gap = floor (gap / 2)),
   --  O(n^2) en el peor caso, O(1) auxiliar y sin copia: ordena en el sitio la
   --  secuencia recibida y devuelve la misma; null es la entrada ausente.
   function Shell_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   --  Counting_Sort: tabla de conteo acumulado de tamaño k = max_val + 1 y
   --  colocación estable leída de derecha a izquierda; coste Theta(n + k)
   --  para n >= 2. null es la entrada ausente.
   function Counting_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   --  Radix_Sort: counting sort estable por digito, LSD (menos a mas
   --  significativo), base 10; O(n + d (n + b)) con d pasadas y b = 10.
   --  null es la entrada ausente.
   function Radix_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;

private
   function Maximum (Arr : Integer_Array) return Natural;
   procedure Insertion_Sort (Arr : in out Integer_Array);
   function Bucket_Index
     (Value : Natural; N : Positive; Max_Val : Natural) return Positive;
   --  Una pasada estable de counting sort por el digito div (x, Exp) mod 10,
   --  con tabla de 10 contadores; apoyo de Radix_Sort. Escribe en el buffer
   --  Output del llamador, que debe tener la longitud de Arr.
   procedure Counting_Sort_By_Digit
     (Arr : Integer_Array; Exp : Positive; Output : out Integer_Array);
end Distributed_Sort;
