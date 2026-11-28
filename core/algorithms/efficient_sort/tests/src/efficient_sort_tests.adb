with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package body Efficient_Sort_Tests is
   --  Normaliza el índice inicial a 1 en una copia nueva.
   function Fresh (Values : Integer_Array) return Integer_Array_Access is
      Result : constant Integer_Array_Access :=
        new Integer_Array (1 .. Values'Length);
   begin
      for I in Values'Range loop
         Result (I - Values'First + 1) := Values (I);
      end loop;
      return Result;
   end Fresh;

   function Image (Values : Integer_Array) return String is
      Text : String (1 .. Integer'Width * Values'Length + 2) := (others => ' ');
      Last : Natural := 0;
   begin
      for V of Values loop
         declare
            Item : constant String := Integer'Image (V);
         begin
            Text (Last + 1 .. Last + Item'Length) := Item;
            Last := Last + Item'Length;
         end;
      end loop;
      return "[" & Text (1 .. Last) & " ]";
   end Image;

   --  Ejecutor compartido: ordena una copia y compara longitud, orden y valores.
   procedure Check
     (T          : Sort_Test;
      Case_Name  : String;
      Input      : Integer_Array;
      Output     : Integer_Array)
   is
      Subject : constant String :=
        AUnit.Message_String'(T.Label).all & " " & Case_Name;
      Source  : constant Integer_Array_Access := Fresh (Input);
      Result  : constant Integer_Array_Access := T.Sort (Source);
      --  Evaluación condicional para no desreferenciar un resultado `null`.
      Found   : constant String :=
        (if Result = null then "absent" else Image (Result.all));
   begin
      Assert (Result /= null,
              Subject & ": a present input should give a present output");
      Assert (Result'Length = Output'Length,
              Subject & ": output should keep " & Integer'Image (Output'Length)
              & " elements, found " & Found);
      for I in 0 .. Output'Length - 1 loop
         Assert (Result (Result'First + I) = Output (Output'First + I),
                 Subject & ": output should be " & Image (Output)
                 & " for input " & Image (Input)
                 & ", found " & Found);
      end loop;
   end Check;

   function Label_Of (T : Sort_Test) return String is
     (AUnit.Message_String'(T.Label).all);

   overriding function Name (T : Sort_Test) return AUnit.Message_String is
   begin
      return T.Label;
   end Name;

   procedure Test_Unordered (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (12, 11, 13, 5, 6, 7);
      Standard_Output : constant Integer_Array := (5, 6, 7, 11, 12, 13);
   begin
      Check (Sort_Test (T), "unordered", Standard_Input, Standard_Output);
   end Test_Unordered;

   procedure Test_Duplicates (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (4, 10, 3, 5, 1, 4);
      Standard_Output : constant Integer_Array := (1, 3, 4, 4, 5, 10);
   begin
      Check (Sort_Test (T), "duplicates", Standard_Input, Standard_Output);
   end Test_Duplicates;

   procedure Test_All_Equal (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (5, 5, 5);
      Standard_Output : constant Integer_Array := (5, 5, 5);
   begin
      Check (Sort_Test (T), "all equal", Standard_Input, Standard_Output);
   end Test_All_Equal;

   procedure Test_Ascending (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (1, 2, 3, 4, 5);
      Standard_Output : constant Integer_Array := (1, 2, 3, 4, 5);
   begin
      Check (Sort_Test (T), "ascending", Standard_Input, Standard_Output);
   end Test_Ascending;

   procedure Test_Reverse (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (9, 8, 7, 6, 5, 4);
      Standard_Output : constant Integer_Array := (4, 5, 6, 7, 8, 9);
   begin
      Check (Sort_Test (T), "reverse", Standard_Input, Standard_Output);
   end Test_Reverse;

   procedure Test_Odd_And_Even (T : in out Test_Case'Class) is
      Odd_Input    : constant Integer_Array := (3, 1, 2);
      Odd_Output   : constant Integer_Array := (1, 2, 3);
      Even_Input   : constant Integer_Array := (4, 2, 1, 3);
      Even_Output  : constant Integer_Array := (1, 2, 3, 4);
   begin
      Check (Sort_Test (T), "odd size", Odd_Input, Odd_Output);
      Check (Sort_Test (T), "even size", Even_Input, Even_Output);
   end Test_Odd_And_Even;

   procedure Test_Negatives (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (0, -5, 7, -2, 3);
      Standard_Output : constant Integer_Array := (-5, -2, 0, 3, 7);
   begin
      Check (Sort_Test (T), "negatives", Standard_Input, Standard_Output);
   end Test_Negatives;

   procedure Test_Two_Elements (T : in out Test_Case'Class) is
      Swapped_Input   : constant Integer_Array := (2, 1);
      Swapped_Output  : constant Integer_Array := (1, 2);
      Ordered_Input   : constant Integer_Array := (1, 2);
      Ordered_Output  : constant Integer_Array := (1, 2);
      Equal_Input     : constant Integer_Array := (1, 1);
      Equal_Output    : constant Integer_Array := (1, 1);
   begin
      Check (Sort_Test (T), "two swapped", Swapped_Input, Swapped_Output);
      Check (Sort_Test (T), "two ordered", Ordered_Input, Ordered_Output);
      Check (Sort_Test (T), "two equal", Equal_Input, Equal_Output);
   end Test_Two_Elements;

   procedure Test_Repeated_Negatives (T : in out Test_Case'Class) is
      Standard_Input  : constant Integer_Array := (-1, 0, -1);
      Standard_Output : constant Integer_Array := (-1, -1, 0);
   begin
      Check (Sort_Test (T), "repeated negatives",
             Standard_Input, Standard_Output);
   end Test_Repeated_Negatives;

   procedure Test_Single_And_Empty (T : in out Test_Case'Class) is
      Single_Input  : constant Integer_Array := (1 => 1);
      Single_Output : constant Integer_Array := (1 => 1);
      Empty_Input   : constant Integer_Array (1 .. 0) := (others => 0);
      Empty_Output  : constant Integer_Array (1 .. 0) := (others => 0);
   begin
      Check (Sort_Test (T), "single element", Single_Input, Single_Output);
      Check (Sort_Test (T), "empty", Empty_Input, Empty_Output);
   end Test_Single_And_Empty;

   --  `null` representa ausencia y debe distinguirse de `[]`, `[0]` y `[-1]`.
   procedure Test_Absent (T : in out Test_Case'Class) is
      Subject : constant String := Label_Of (Sort_Test (T)) & " absent";
      Absent  : constant Integer_Array_Access := null;
      Empty   : constant Integer_Array_Access := Fresh ((1 .. 0 => 0));
      Zero    : constant Integer_Array_Access := Fresh ((1 => 0));
      Minus   : constant Integer_Array_Access := Fresh ((1 => -1));
      Present_Empty : constant Integer_Array_Access :=
        Sort_Test (T).Sort (Empty);
      Present_Zero : constant Integer_Array_Access :=
        Sort_Test (T).Sort (Zero);
      Present_Minus : constant Integer_Array_Access :=
        Sort_Test (T).Sort (Minus);
   begin
      Assert (Sort_Test (T).Sort (Absent) = null,
              Subject & ": absent input should return absent");
      Assert (Present_Empty /= null,
              Subject & ": empty input should return a present sequence");
      Assert (Present_Empty'Length = 0,
              Subject & ": empty input should stay empty");
      Assert (Present_Zero /= null,
              Subject & ": [0] should return a present sequence");
      Assert (Present_Zero'Length = 1 and then Present_Zero (1) = 0,
              Subject & ": [0] should stay [0]");
      Assert (Present_Minus /= null,
              Subject & ": [-1] should return a present sequence");
      Assert (Present_Minus'Length = 1 and then Present_Minus (1) = -1,
              Subject & ": [-1] should stay [-1]");
   end Test_Absent;

   --  Propiedad: Quick/Heap conservan identidad; Merge/LLRB devuelven otra copia.
   procedure Test_Ownership (T : in out Test_Case'Class) is
      Subject : constant String := Label_Of (Sort_Test (T)) & " ownership";
      Values  : constant Integer_Array := (3, 1, 2);
      Sorted  : constant Integer_Array := (1, 2, 3);

      procedure Check_Container (Case_Name : String; Input : Integer_Array) is
         Source   : constant Integer_Array_Access := Fresh (Input);
         Original : constant Integer_Array := Source.all;
         Result   : constant Integer_Array_Access :=
           Sort_Test (T).Sort (Source);
      begin
         Assert (Result /= null,
                 Subject & " " & Case_Name
                 & ": a present input should give a present output");
         if Sort_Test (T).In_Situ then
            Assert (Result = Source,
                    Subject & " " & Case_Name
                    & ": should return the same container");
         else
            Assert (Result /= Source,
                    Subject & " " & Case_Name
                    & ": should return another container");
            Assert (Source.all = Original,
                    Subject & " " & Case_Name
                    & ": should leave the input unchanged");
         end if;
      end Check_Container;
   begin
      Check_Container ("unordered", Values);
      Check_Container ("sorted", Sorted);
      Check_Container ("single element", (1 => 1));
      Check_Container ("empty", (1 .. 0 => 0));
   end Test_Ownership;

   --  Invariantes del heap tras construir y tras cada extracción.
   procedure Test_Heap_Invariants (T : in out Test_Case'Class) is
      Subject : constant String :=
        Label_Of (Sort_Test (T)) & " heap invariants";

      procedure Check_Case (Case_Name : String; Input : Integer_Array) is
         --  Índice base 1 requerido por `Work (I / 2) >= Work (I)`.
         Work : Integer_Array (1 .. Input'Length);
         Last : Integer;
         Root : constant Integer := 1;
      begin
         for I in Input'Range loop
            Work (I - Input'First + 1) := Input (I);
         end loop;

         Heap_Build (Work);
         for I in 2 .. Work'Last loop
            Assert (Work (I / 2) >= Work (I),
                    Subject & " " & Case_Name
                    & ": parent should be >= its children after building");
         end loop;

         Last := Work'Last;
         while Last > 1 loop
            declare
               Held : constant Integer := Work (Root);
            begin
               Work (Root) := Work (Last);
               Work (Last) := Held;
            end;
            Heap_Sift_Down (Work, Root, Last - 1);
            for I in 2 .. Last - 1 loop
               Assert (Work (I / 2) >= Work (I),
                       Subject & " " & Case_Name
                       & ": heap property should hold after each extraction");
            end loop;
            for I in Last .. Work'Last - 1 loop
               Assert (Work (I) <= Work (I + 1),
                       Subject & " " & Case_Name
                       & ": the sorted suffix should keep growing");
            end loop;
            for I in 1 .. Last - 1 loop
               Assert (Work (I) <= Work (Last),
                       Subject & " " & Case_Name
                       & ": every prefix value should be <= the suffix");
            end loop;
            Last := Last - 1;
         end loop;
      end Check_Case;
   begin
      Check_Case ("unordered", (12, 11, 13, 5, 6, 7));
      Check_Case ("odd size", (3, 1, 2));
      Check_Case ("even size", (4, 2, 1, 3));
      Check_Case ("duplicates", (4, 10, 3, 5, 1, 4));
   end Test_Heap_Invariants;

   --  Invariantes del LLRB tras cada inserción usando la vista de solo lectura.
   procedure Test_Tree_Invariants (T : in out Test_Case'Class) is
      Subject : constant String :=
        Label_Of (Sort_Test (T)) & " tree invariants";
      type View_Access is access Node_View_Array;
      Current : View_Access := null;

      procedure Check_Order
        (Index : Integer; Low, High : Integer; Has_Low, Has_High : Boolean)
      is
         Key : Integer;
      begin
         if Index = 0 then
            return;
         end if;
         Assert (Index >= Current'First and then Index <= Current'Last,
                 Subject & ": a child index should stay inside the view");
         Key := Current (Index).Key;
         Assert ((not Has_Low or else Key > Low)
                 and then (not Has_High or else Key < High),
                 Subject & ": BST order should respect ancestor bounds");
         Check_Order (Current (Index).Left, Low, Key, Has_Low, True);
         Check_Order (Current (Index).Right, Key, High, True, Has_High);
      end Check_Order;

      function Black_Height (Index : Integer) return Natural is
         --  Un índice fuera de rango ya lo reporta Check_Order; aquí se trata como ausente.
         function Safe (Child : Integer) return Integer is
           (if Child = 0 then 0
            elsif Child >= Current'First and then Child <= Current'Last
            then Child
            else 0);
         Left_Height  : Natural;
         Right_Height : Natural;
      begin
         if Index = 0 then
            return 1;
         end if;
         Left_Height := Black_Height (Safe (Current (Index).Left));
         Right_Height := Black_Height (Safe (Current (Index).Right));
         Assert (Left_Height = Right_Height,
                 Subject & ": both subtrees should keep the same black height");
         return Left_Height
           + (if Current (Index).Color = Black then 1 else 0);
      end Black_Height;

      procedure Check_Links (Index : Integer) is
         Red_Child : Boolean;
      begin
         if Index = 0 then
            return;
         end if;
         if Current (Index).Left /= 0 then
            Assert (Current (Index).Left >= Current'First
                    and then Current (Index).Left <= Current'Last,
                    Subject & ": left child index should stay in the view");
            Red_Child := Current (Current (Index).Left).Color = Red;
            Assert (Current (Index).Color /= Red or else not Red_Child,
                    Subject & ": a red node should not have a red left child");
         end if;
         if Current (Index).Right /= 0 then
            Assert (Current (Index).Right >= Current'First
                    and then Current (Index).Right <= Current'Last,
                    Subject & ": right child index should stay in the view");
            Red_Child := Current (Current (Index).Right).Color = Red;
            Assert (not Red_Child,
                    Subject & ": LLRB should keep no red right link");
         end if;
         Check_Links (Current (Index).Left);
         Check_Links (Current (Index).Right);
      end Check_Links;

      procedure Check_Counts (Insertions : Natural) is
         Total : Natural := 0;
      begin
         for I in Current'Range loop
            Total := Total + Current (I).Count;
         end loop;
         Assert (Total = Insertions,
                 Subject & ": node counts should sum to the insertions");
      end Check_Counts;

      procedure Check_Case (Case_Name : String; Keys : Integer_Array) is
      begin
         for Length in 1 .. Keys'Length loop
            declare
               Prefix : Integer_Array (1 .. Length);
            begin
               for I in 1 .. Length loop
                  Prefix (I) := Keys (Keys'First + I - 1);
               end loop;
               Current := new Node_View_Array'(Tree_View (Prefix));
               Assert (Current'Length > 0,
                       Subject & " " & Case_Name
                       & ": the tree should hold the inserted keys");
               Assert (Current (1).Color = Black,
                       Subject & " " & Case_Name
                       & ": the root should be black");
               Check_Order (1, 0, 0, False, False);
               Check_Links (1);
               Assert (Black_Height (1) >= 1,
                       Subject & " " & Case_Name
                       & ": both subtrees should keep the same black height");
               Check_Counts (Length);
            end;
         end loop;
      end Check_Case;
   begin
      Assert (Tree_View ((1 .. 0 => 0))'Length = 0,
              Subject & ": an empty input should give an empty view");
      Check_Case ("left rotation", (1 => 1, 2 => 2));
      Check_Case ("right rotation", (1 => 3, 2 => 2, 3 => 1));
      Check_Case ("combined rotations", (1 => 3, 2 => 1, 3 => 2));
      Check_Case ("propagation",
                  (1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7));
      Check_Case ("reverse propagation",
                  (1 => 7, 2 => 6, 3 => 5, 4 => 4, 5 => 3, 6 => 2, 7 => 1));
      Check_Case ("counts", (1 => 2, 2 => 2, 3 => 1, 4 => 3, 5 => 2));
      Check_Case ("negatives", (1 => -3, 2 => -1, 3 => -2));
      Check_Case ("zero and repeated", (1 => 0, 2 => -5, 3 => -5));
      Check_Case
        ("fifteen ascending",
         (1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7, 8 => 8,
          9 => 9, 10 => 10, 11 => 11, 12 => 12, 13 => 13, 14 => 14, 15 => 15));
      Check_Case
        ("fifteen descending",
         (1 => 15, 2 => 14, 3 => 13, 4 => 12, 5 => 11, 6 => 10, 7 => 9,
          8 => 8, 9 => 7, 10 => 6, 11 => 5, 12 => 4, 13 => 3, 14 => 2, 15 => 1));
      Check_Case
        ("fifteen shuffled",
         (1 => 8, 2 => 3, 3 => 12, 4 => 1, 5 => 15, 6 => 6, 7 => 10, 8 => 2,
          9 => 14, 10 => 5, 11 => 11, 12 => 4, 13 => 13, 14 => 7, 15 => 9));
   end Test_Tree_Invariants;

   overriding procedure Register_Tests (T : in out Sort_Test) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (T, Test_Unordered'Access, "Unordered sequence");
      Register_Routine (T, Test_Duplicates'Access, "Sequence with duplicates");
      Register_Routine (T, Test_All_Equal'Access, "All equal");
      Register_Routine (T, Test_Ascending'Access, "Ascending");
      Register_Routine (T, Test_Reverse'Access, "Reverse-ordered sequence");
      Register_Routine (T, Test_Odd_And_Even'Access, "Odd and even sizes");
      Register_Routine (T, Test_Negatives'Access, "Sequence with negatives");
      Register_Routine (T, Test_Two_Elements'Access, "Two elements");
      Register_Routine
        (T, Test_Repeated_Negatives'Access, "Repeated negatives");
      Register_Routine
        (T, Test_Single_And_Empty'Access, "Single element and empty");
      Register_Routine (T, Test_Absent'Access, "Absent input");
      Register_Routine (T, Test_Ownership'Access, "Ownership");
      --  Cada grupo de invariantes se registra solo en su estructura.
      case T.Kind is
         when Heap =>
            Register_Routine
              (T, Test_Heap_Invariants'Access, "Heap invariants");
         when Red_Black =>
            Register_Routine
              (T, Test_Tree_Invariants'Access, "Tree invariants");
         when Quick | Merge =>
            null;
      end case;
   end Register_Tests;
end Efficient_Sort_Tests;
