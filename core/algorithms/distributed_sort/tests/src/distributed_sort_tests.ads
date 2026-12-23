with AUnit.Test_Fixtures; use AUnit.Test_Fixtures;

package Distributed_Sort_Tests is
   type Test is new Test_Fixture with null record;

   procedure Test_Counting_Sort (Self : in out Test);
   procedure Test_Radix_Sort (Self : in out Test);
   procedure Test_Shell_Sort (Self : in out Test);
   procedure Test_Bucket_Sort (Self : in out Test);
   procedure Test_Absent_Input (Self : in out Test);
end Distributed_Sort_Tests;
