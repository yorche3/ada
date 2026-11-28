with Ada.Unchecked_Deallocation;

package body Efficient_Sort is

   function Partition
     (Arr : in out Integer_Array; Low, High : Integer) return Integer
   is
      Pivot : constant Integer := Arr (Low + (High - Low) / 2);
      I : Integer := Low;
      J : Integer := High;
   begin
      loop
         while I < High and then Arr (I) < Pivot loop
            I := I + 1;
         end loop;
         while J > Low and then Arr (J) > Pivot loop
            J := J - 1;
         end loop;
         exit when I >= J;
         declare
            Temp : constant Integer := Arr (I);
         begin
            Arr (I) := Arr (J);
            Arr (J) := Temp;
         end;
         I := I + 1;
         J := J - 1;
      end loop;
      return J;
   end Partition;

   procedure Quick_Help
      (Arr : in out Integer_Array; Low_First, High_Last : Integer)
   is
      Low  : Integer := Low_First;
      High : Integer := High_Last;
      P : Integer;
   begin
      while Low < High loop
         P := Partition (Arr, Low, High);
         if P - Low < High - P - 1 then
            Quick_Help (Arr, Low, P);
            Low := P + 1;
         else
            Quick_Help (Arr, P + 1, High);
            High := P;
         end if;
      end loop;
   end Quick_Help;

   function Quick_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access
   is
   begin
      if Arr = null then
         return null;
      end if;
      Quick_Help (Arr.all, Arr'First, Arr'Last);
      return Arr;
   end Quick_Sort;

   procedure Merge_Runs
     (Arr, Buff : in out Integer_Array;
      Low, Mid, High : Integer)
   is
      I, J, K : Integer;
   begin
      I := Low;
      J := Mid + 1;
      K := Low;
      while I <= Mid and then J <= High loop
         if Arr (I) <= Arr (J) then -- `<=` preserva estabilidad en duplicados
            Buff (K) := Arr (I);
            I := I + 1;
         else
            Buff (K) := Arr (J);
            J := J + 1;
         end if;
         K := K + 1;
      end loop;
      while I <= Mid loop
         Buff (K) := Arr (I);
         I := I + 1;
         K := K + 1;
      end loop;
      while J <= High loop
         Buff (K) := Arr (J);
         J := J + 1;
         K := K + 1;
      end loop;
      Arr(Low .. High) := Buff(Low .. High);
   end Merge_Runs;

   procedure Merge_Help
     (Arr, Buff : in out Integer_Array; Low, High : Integer)
   is
      Mid : Integer;
   begin
      if Low < High then
         Mid := (Low + High) / 2;
         Merge_Help (Arr, Buff, Low, Mid);
         Merge_Help (Arr, Buff, Mid + 1, High);
         Merge_Runs (Arr, Buff, Low, Mid, High);
      end if;
   end Merge_Help;

   function Merge_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access
   is
      Result : Integer_Array_Access;
   begin
      if Arr = null then
         return null;
      end if;
      Result := new Integer_Array (Arr'Range);
      --  Copia previa para no mutar la entrada (incluso si Length <= 1).
      Result.all := Arr.all;
      if Arr'Length > 1 then
         declare
            Buf : Integer_Array (Arr'Range);
         begin
            Merge_Help (Result.all, Buf, Arr'First, Arr'Last);
         end;
      end if;
      return Result;
   end Merge_Sort;

   procedure Heap_Sift_Down
     (Arr : in out Integer_Array; Root : Integer; Last : Integer)
   is
      R, L, Right : Integer;
      Largest : Integer;
   begin
      if Root < Arr'First or else Root > Last or else Last > Arr'Last then
         return;
      end if;
      R := Root;
      L := 2 * R - Arr'First + 1;
      while L <= Last loop
         Largest := R;
         if Arr (L) > Arr (Largest) then
            Largest := L;
         end if;
         Right := L + 1;
         if Right <= Last and then Arr (Right) > Arr (Largest) then
            Largest := Right;
         end if;
         exit when Largest = R;
         declare
            Temp : constant Integer := Arr (R);
         begin
            Arr (R) := Arr (Largest);
            Arr (Largest) := Temp;
         end;
         R := Largest;
         L := 2 * R - Arr'First + 1;
      end loop;
   end Heap_Sift_Down;

   procedure Heap_Build
     (Arr : in out Integer_Array) is
   begin
      for I in reverse Arr'First .. Arr'Last loop
         Heap_Sift_Down (Arr, I, Arr'Last);
      end loop;
   end Heap_Build;

   function Heap_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access
   is
   begin
      if Arr = null then
         return null;
      end if;
      if Arr'Length <= 1 then
         return Arr;
      end if;
      Heap_Build (Arr.all);
      for I in reverse Arr'First + 1 .. Arr'Last loop
         declare
            Temp : constant Integer := Arr.all (Arr'First);
         begin
            Arr.all (Arr'First) := Arr.all (I);
            Arr.all (I) := Temp;
         end;
         Heap_Sift_Down (Arr.all, Arr'First, I - 1);
      end loop;
      return Arr;
   end Heap_Sort;

   function Is_Red (N : Node_Access) return Boolean is
     (N /= null and then N.Color = Red);

   function New_Node (Value : Integer) return Node_Access is
     (new Node'(Key   => Value,
                Count => 1,
                Color => Red,
                Left  => null,
                Right => null));

   function LLRB_Rotate_Left (N : Node_Access) return Node_Access is
      Child : constant Node_Access := N.Right;
   begin
      N.Right := Child.Left;
      Child.Left := N;
      Child.Color := N.Color;
      N.Color := Red;
      return Child;
   end LLRB_Rotate_Left;

   function LLRB_Rotate_Right (N : Node_Access) return Node_Access is
      Child : constant Node_Access := N.Left;
   begin
      N.Left := Child.Right;
      Child.Right := N;
      Child.Color := N.Color;
      N.Color := Red;
      return Child;
   end LLRB_Rotate_Right;

   procedure LLRB_Flip_Colors (N : Node_Access) is
   begin
      N.Color := (if N.Color = Red then Black else Red);
      N.Left.Color := (if N.Left.Color = Red then Black else Red);
      N.Right.Color := (if N.Right.Color = Red then Black else Red);
   end LLRB_Flip_Colors;

   --  Inserción LLRB: las claves repetidas incrementan `Count`.
   function LLRB_Insert (N : Node_Access; Value : Integer) return Node_Access is
      Result : Node_Access := N;
   begin
      if Result = null then
         return New_Node (Value);
      end if;

      if Value < Result.Key then
         Result.Left := LLRB_Insert (Result.Left, Value);
      elsif Value > Result.Key then
         Result.Right := LLRB_Insert (Result.Right, Value);
      else
         Result.Count := Result.Count + 1;
      end if;

      if Is_Red (Result.Right) and then not Is_Red (Result.Left) then
         Result := LLRB_Rotate_Left (Result);
      end if;
      if Is_Red (Result.Left) and then Is_Red (Result.Left.Left) then
         Result := LLRB_Rotate_Right (Result);
      end if;
      if Is_Red (Result.Left) and then Is_Red (Result.Right) then
         LLRB_Flip_Colors (Result);
      end if;

      return Result;
   end LLRB_Insert;

   procedure Emit_In_Order
     (N : Node_Access; Target : in out Integer_Array; Cursor : in out Natural)
   is
      Remaining : Natural;
   begin
      if N = null then
         return;
      end if;
      Emit_In_Order (N.Left, Target, Cursor);
      Remaining := N.Count;
      while Remaining > 0 loop
         Cursor := Cursor + 1;
         Target (Cursor) := N.Key;
         Remaining := Remaining - 1;
      end loop;
      Emit_In_Order (N.Right, Target, Cursor);
   end Emit_In_Order;

   procedure Free_Tree (Subtree : in out Node_Access) is
      procedure Deallocate is
         new Ada.Unchecked_Deallocation (Node, Node_Access);
   begin
      if Subtree /= null then
         Free_Tree (Subtree.Left);
         Free_Tree (Subtree.Right);
         Deallocate (Subtree);
      end if;
   end Free_Tree;

   function Count_Nodes (N : Node_Access) return Natural is
     (if N = null then 0
      else 1 + Count_Nodes (N.Left) + Count_Nodes (N.Right));

   --  Numeración en preorden (raíz en 1) para construir `Node_View_Array`.
   procedure Serialize
     (N      : Node_Access;
      Target : in out Node_View_Array;
      Next   : in out Integer;
      Index  : out Integer)
   is
      Left_Index  : Integer;
      Right_Index : Integer;
   begin
      if N = null then
         Index := 0;
         return;
      end if;
      Next := Next + 1;
      Index := Next;
      Target (Index) := (Key   => N.Key,
                         Count => N.Count,
                         Color => N.Color,
                         Left  => 0,
                         Right => 0);
      Serialize (N.Left, Target, Next, Left_Index);
      Serialize (N.Right, Target, Next, Right_Index);
      Target (Index).Left := Left_Index;
      Target (Index).Right := Right_Index;
   end Serialize;

   function Red_Black_Tree_Sort
     (Arr : Integer_Array_Access) return Integer_Array_Access
   is
      Root : Node_Access := null;
   begin
      if Arr = null then
         return null;
      end if;

      for I in Arr'Range loop
         Root := LLRB_Insert (Root, Arr (I));
      end loop;
      if Root /= null then
         Root.Color := Black;
      end if;

      declare
         Result : constant Integer_Array_Access :=
           new Integer_Array (1 .. Arr'Length);
         Cursor : Natural := 0;
      begin
         Emit_In_Order (Root, Result.all, Cursor);
         Free_Tree (Root);
         return Result;
      end;
   end Red_Black_Tree_Sort;

   function Tree_View (Arr : Integer_Array) return Node_View_Array is
      Root : Node_Access := null;
   begin
      for I in Arr'Range loop
         Root := LLRB_Insert (Root, Arr (I));
      end loop;
      if Root /= null then
         Root.Color := Black;
      end if;

      declare
         Nodes : constant Integer := Count_Nodes (Root);
      begin
         if Nodes = 0 then
            Free_Tree (Root);
            return (1 .. 0 => (Key   => 0,
                               Count => 1,
                               Color => Black,
                               Left  => 0,
                               Right => 0));
         end if;
         declare
            Result : Node_View_Array (1 .. Nodes);
            Next   : Integer := 0;
            First  : Integer;
         begin
            Serialize (Root, Result, Next, First);
            Free_Tree (Root);
            return Result;
         end;
      end;
   end Tree_View;
end Efficient_Sort;
