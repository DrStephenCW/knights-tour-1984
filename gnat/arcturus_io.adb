with Ada.Text_IO;
with Ada.Text_IO.Text_Streams;
package body Arcturus_IO is
   use Ada.Text_IO;

   Input  : constant Text_Streams.Stream_Access :=
     Text_Streams.Stream (Standard_Input);
   Output : constant Text_Streams.Stream_Access :=
     Text_Streams.Stream (Standard_Output);

   Saved     : Character;
   Have_Save : Boolean := False;

   function Next return Character is
      C : Character;
   begin
      if Have_Save then
         Have_Save := False;
         return Saved;
      end if;
      Character'Read (Input, C);
      return C;
   exception
      when End_Error => return ASCII.EOT;
   end Next;

   procedure Put (C : Character) is
   begin
      Character'Write (Output, C);
   end Put;

   procedure Put (S : String) is
   begin
      String'Write (Output, S);
   end Put;

   procedure Put (N : Integer) is
      Image : constant String := Integer'Image (N);
   begin
      if N < 0 then Put (Image); else Put (Image (2 .. Image'Last)); end if;
   end Put;

   procedure New_Line is
   begin
      Put (ASCII.LF);
   end New_Line;

   procedure Get (C : out Character) is
   begin
      C := Next;
   end Get;

   procedure Get (N : out Integer) is
      C        : Character := Next;
      Negative : Boolean := False;
   begin
      N := 0;
      while C = ' ' or C = ASCII.HT or C = ASCII.LF or C = ASCII.CR loop
         C := Next;
      end loop;
      if C = '-' then Negative := True; C := Next; end if;
      while C in '0' .. '9' loop
         N := N * 10 + (Character'Pos (C) - Character'Pos ('0'));
         C := Next;
      end loop;
      if Negative then N := -N; end if;
      Saved := C;
      Have_Save := True;
   end Get;
end Arcturus_IO;
