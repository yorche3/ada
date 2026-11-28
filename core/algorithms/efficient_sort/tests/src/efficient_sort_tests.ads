with AUnit.Test_Cases;

with Efficient_Sort; use Efficient_Sort;

package Efficient_Sort_Tests is
   type Sort_Function is access function
     (Arr : Integer_Array_Access) return Integer_Array_Access;

   type Algorithm_Kind is (Quick, Merge, Heap, Red_Black);

   --  Un fixture por algoritmo: los cuatro comparten contrato y casos.
   type Sort_Test is new AUnit.Test_Cases.Test_Case with record
      Label   : AUnit.Message_String;
      Sort    : Sort_Function;
      In_Situ : Boolean;
      Kind    : Algorithm_Kind := Quick;
   end record;

   overriding function Name (T : Sort_Test) return AUnit.Message_String;
   overriding procedure Register_Tests (T : in out Sort_Test);
end Efficient_Sort_Tests;
