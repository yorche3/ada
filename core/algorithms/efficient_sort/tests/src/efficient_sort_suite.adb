with AUnit;
with AUnit.Test_Cases;
with Efficient_Sort; use Efficient_Sort;
with Efficient_Sort_Tests; use Efficient_Sort_Tests;

package body Efficient_Sort_Suite is
   type Sort_Test_Access is access Sort_Test;

   function Suite return Access_Test_Suite is
      Result : constant Access_Test_Suite := new Test_Suite;

      procedure Add
        (Label : String;
         Sort  : Sort_Function;
         In_Situ : Boolean;
         Kind  : Algorithm_Kind)
      is
         Item : constant Sort_Test_Access :=
           new Sort_Test'(AUnit.Test_Cases.Test_Case with
                          Label   => AUnit.Format (Label),
                          Sort    => Sort,
                          In_Situ => In_Situ,
                          Kind    => Kind);
      begin
         Result.Add_Test (Item);
      end Add;
   begin
      --  Quick y Heap mutan in-situ; Merge y Rojo-Negro devuelven copia nueva.
      Add ("Quick_Sort", Quick_Sort'Access, True, Quick);
      Add ("Merge_Sort", Merge_Sort'Access, False, Merge);
      Add ("Heap_Sort", Heap_Sort'Access, True, Heap);
      Add
        ("Red_Black_Tree_Sort", Red_Black_Tree_Sort'Access, False, Red_Black);
      return Result;
   end Suite;
end Efficient_Sort_Suite;
