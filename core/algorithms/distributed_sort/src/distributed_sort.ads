package Distributed_Sort is
   type Integer_Array is array (Positive range <>) of Natural;
   type Integer_Array_Access is access all Integer_Array;

   function Bucket_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   function Shell_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   function Counting_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
   function Radix_Sort (Arr : Integer_Array_Access)
      return Integer_Array_Access;
end Distributed_Sort;
