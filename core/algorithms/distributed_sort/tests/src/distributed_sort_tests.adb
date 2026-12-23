with AUnit.Assertions; use AUnit.Assertions;

with Distributed_Sort; use Distributed_Sort;

--  Rows follow the spec's test-case table. Every case sorts a fresh copy of
--  its fixture. Absent input is represented by a null access; the failure
--  indicator is a null result, distinct from an empty array (1 .. 0).
package body Distributed_Sort_Tests is
   type Sort_Function is access function (Arr : Integer_Array_Access)
      return Integer_Array_Access;

   Empty_Input    : constant Integer_Array (1 .. 0) := (others => 0);
   Single_Input   : constant Integer_Array (1 .. 1) := (1 => 5);
   Repeated_Input : constant Integer_Array (1 .. 4) := (3, 0, 3, 1);
   Repeated_Output : constant Integer_Array (1 .. 4) := (0, 1, 3, 3);

   procedure Check
      (Sort     : Sort_Function;
       Input    : Integer_Array;
       Expected : Integer_Array;
       Name     : String)
   is
      Copy   : constant Integer_Array_Access :=
         new Integer_Array'(Input);
      Result : constant Integer_Array_Access := Sort (Copy);
   begin
      Assert (Result /= null, Name & ": result should not be absent");
      if Result /= null then
         Assert (Result'First = 1 and then Result'Last = Expected'Last,
                 Name & ": result bounds should match the expected array");
         if Result'Last = Expected'Last then
            Assert (Result.all = Expected,
                    Name & ": result should be the sorted sequence");
         end if;
      end if;
   end Check;

   procedure Check_Common (Sort : Sort_Function; Algorithm : String) is
   begin
      Check (Sort, Empty_Input, Empty_Input, Algorithm & " empty []");
      Check (Sort, Single_Input, Single_Input, Algorithm & " single [5]");
      Check (Sort, Repeated_Input, Repeated_Output,
             Algorithm & " [3, 0, 3, 1]");
   end Check_Common;

   procedure Test_Counting_Sort (Self : in out Test) is
   begin
      Check (Counting_Sort'Access, (4, 2, 2, 8, 3, 3, 1),
             (1, 2, 2, 3, 3, 4, 8), "counting_sort 1");
      Check (Counting_Sort'Access, (0, 0, 1, 0), (0, 0, 0, 1),
             "counting_sort 4");
      Check_Common (Counting_Sort'Access, "counting_sort");
   end Test_Counting_Sort;

   procedure Test_Radix_Sort (Self : in out Test) is
   begin
      Check (Radix_Sort'Access, (170, 45, 75, 90, 802, 24, 2, 66),
             (2, 24, 45, 66, 75, 90, 170, 802), "radix_sort 2");
      Check (Radix_Sort'Access, (1000, 0, 10, 1000), (0, 10, 1000, 1000),
             "radix_sort 8");
      Check (Radix_Sort'Access, (21, 12, 11), (11, 12, 21),
             "radix_sort 9");
      Check (Radix_Sort'Access, (0, 0), (0, 0), "radix_sort 10");
      Check_Common (Radix_Sort'Access, "radix_sort");
   end Test_Radix_Sort;

   procedure Test_Shell_Sort (Self : in out Test) is
   begin
      Check (Shell_Sort'Access, (12, 34, 54, 2, 3), (2, 3, 12, 34, 54),
             "shell_sort 3");
      Check (Shell_Sort'Access, (4, 0, 5, 1, 6, 2, 7, 3),
             (0, 1, 2, 3, 4, 5, 6, 7), "shell_sort 11");
      Check_Common (Shell_Sort'Access, "shell_sort");
   end Test_Shell_Sort;

   procedure Test_Bucket_Sort (Self : in out Test) is
   begin
      Check (Bucket_Sort'Access, (8, 2, 4, 1), (1, 2, 4, 8),
             "bucket_sort 5");
      Check (Bucket_Sort'Access, (5, 5, 5, 5), (5, 5, 5, 5),
             "bucket_sort 6");
      Check (Bucket_Sort'Access, (2, 1, 0, 16), (0, 1, 2, 16),
             "bucket_sort 7");
      Check (Bucket_Sort'Access, (1000, 0, 10, 1000), (0, 10, 1000, 1000),
             "bucket_sort 8");
      Check_Common (Bucket_Sort'Access, "bucket_sort");
   end Test_Bucket_Sort;

   procedure Test_Absent_Input (Self : in out Test) is
   begin
      Assert (Counting_Sort (null) = null,
              "counting_sort absent input should return failure indicator");
      Assert (Radix_Sort (null) = null,
              "radix_sort absent input should return the failure indicator");
      Assert (Shell_Sort (null) = null,
              "shell_sort absent input should return the failure indicator");
      Assert (Bucket_Sort (null) = null,
              "bucket_sort absent input should return the failure indicator");
   end Test_Absent_Input;
end Distributed_Sort_Tests;
