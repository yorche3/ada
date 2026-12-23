with AUnit.Test_Caller;

with Distributed_Sort_Tests; use Distributed_Sort_Tests;

package body Distributed_Sort_Suite is
   --  One test per algorithm (each has its own contract); the absent-input
   --  case is shared by all four.
   package Caller is new AUnit.Test_Caller (Distributed_Sort_Tests.Test);

   function Suite return Access_Test_Suite is
      Result : constant Access_Test_Suite := new Test_Suite;
   begin
      Result.Add_Test
         (Caller.Create ("Counting_Sort", Test_Counting_Sort'Access));
      Result.Add_Test (Caller.Create ("Radix_Sort", Test_Radix_Sort'Access));
      Result.Add_Test (Caller.Create ("Shell_Sort", Test_Shell_Sort'Access));
      Result.Add_Test
         (Caller.Create ("Bucket_Sort", Test_Bucket_Sort'Access));
      Result.Add_Test
         (Caller.Create ("Absent_Input", Test_Absent_Input'Access));
      return Result;
   end Suite;
end Distributed_Sort_Suite;
