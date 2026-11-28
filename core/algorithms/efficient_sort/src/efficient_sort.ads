package Efficient_Sort is
   type Integer_Array is array (Integer range <>) of Integer;
   type Integer_Array_Access is access all Integer_Array;

   function Quick_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access;
   function Merge_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access;
   function Heap_Sort (Arr : Integer_Array_Access) return Integer_Array_Access;
   function Red_Black_Tree_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access;

   --  Superficie de inspección para la suite (Vía B): `tests/` vive en un
   --  subproyecto Alire separado sin acceso a `private`, por lo que expone los
   --  pasos de heap y una vista de solo lectura del LLRB sin abrir `Node_Access`.
   type Tree_Color is (Red, Black);

   type Node_View is record
      Key   : Integer;
      Count : Positive;
      Color : Tree_Color;
      Left  : Integer;   --  0 = enlace ausente; > 0 = índice en la vista
      Right : Integer;
   end record;

   type Node_View_Array is array (Integer range <>) of Node_View;

   --  Pasos internos de Heap_Sort expuestos para verificar la invariante;
   --  llamadas fuera de rango no hacen nada (sin excepciones en Fase 1).
   procedure Heap_Build (Arr : in out Integer_Array);
   procedure Heap_Sift_Down
     (Arr : in out Integer_Array; Root : Integer; Last : Integer);

   --  Construye el LLRB insertando `Arr` en orden y devuelve una copia
   --  aplanada (raíz en 1, 0 = ausente) tras liberar los nodos internos.
   function Tree_View (Arr : Integer_Array) return Node_View_Array;

private
   --  `Node` y sus punteros quedan encapsulados para impedir mutaciones
   --  externas sobre enlaces, colores o contadores y centralizar su liberación.
   type Node;
   type Node_Access is access Node;

   type Node is record
      Key   : Integer;
      Count : Positive := 1;
      Color : Tree_Color := Red;
      Left  : Node_Access := null;
      Right : Node_Access := null;
   end record;
end Efficient_Sort;
