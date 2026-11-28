--  The handful of I/O routines that Arcturus 1.6-A gave every program
--  without a "with", so the 1984 knights.ada can be compiled unchanged
--  by GNAT.  Put of an integer prints no padding, as Arcturus did, and
--  Get of a character returns the next character even if it is the end
--  of a line, which is why the 1984 code reads a Dummy after the
--  terminal letter.
package Arcturus_IO is
   procedure Put (C : Character);
   procedure Put (S : String);
   procedure Put (N : Integer);
   procedure New_Line;
   procedure Get (C : out Character);
   procedure Get (N : out Integer);
end Arcturus_IO;
