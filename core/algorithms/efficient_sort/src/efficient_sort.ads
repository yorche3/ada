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

private
   type Node;
   type Node_Access is access Node;
   type Node_Color is (Red, Black);

   type Node is record
      Key   : Integer;
      Count : Positive := 1;
      Color : Node_Color := Red;
      Left  : Node_Access := null;
      Right : Node_Access := null;
   end record;
end Efficient_Sort;
