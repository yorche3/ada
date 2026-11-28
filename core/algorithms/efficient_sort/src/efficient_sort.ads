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

   --  Inspection surface required by the module specification: the suite runs
   --  from a separate crate, so it cannot reach the private representation and
   --  needs these steps to verify the heap and red-black invariants. They are
   --  test surface, not extra domain API (see the deviation policy's exception
   --  for inspection helpers).
   type Tree_Color is (Red, Black);

   type Node_View is record
      Key   : Integer;
      Count : Positive;
      Color : Tree_Color;
      Left  : Integer;   --  0 = no link; otherwise an index of the view
      Right : Integer;
   end record;

   type Node_View_Array is array (Integer range <>) of Node_View;

   --  Max-heap construction over the whole array, and one sift-down step
   --  between Root and Last (both inclusive): the steps Heap_Sort uses.
   procedure Heap_Build (Arr : in out Integer_Array);
   procedure Heap_Sift_Down
     (Arr : in out Integer_Array; Root : Integer; Last : Integer);

   --  Left-leaning red-black tree obtained by inserting Arr's keys in order,
   --  node 1 being the root and 0 an absent link. A duplicate increments the
   --  node's Count instead of creating a node.
   function Tree_View (Arr : Integer_Array) return Node_View_Array;

private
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
