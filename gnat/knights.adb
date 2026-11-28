with Arcturus_IO; use Arcturus_IO;
Procedure Knights Is
--.
--.
--. Knights Tour using Warnsdorff's Rule
--.
--.       Attempts to find a complete tour of a chess knight
--.	  on an n x n chess board.  A tour is a sequence of legal
--.	  moves such that each square of the chess board is reached
--.	  exactly once. 
--. 
    Esc: Constant Character := Character'Val(27);
    Type Row Is Array (0..16) Of Integer;
    Type Board Is Array (0..16) Of Row;
    Type A_Move Is Record  I, J: Integer Range - 2..2;  End Record;
    Type Moves Is Array (0..8) Of A_Move;
    Type Terminals Is 
	    (Zenith, Televideo950, Datamedia1520, Vt100, Colorscan10);
    C: Board := (Others => (Others => 0));  -- Arcturus zeroed it for us
    B: Moves;
    P: Integer := 1;
    Size: Integer := 0;
    X, Y, I, J, M, Npos, Newi, Newj, Min, Exits: Integer;
    Nexti, Nextj: Array (1..8) Of Integer;
    Terminal: Terminals;
    Type Colors Is 
	    (Black, Blue, Red, Green, Yellow, Magenta, Cyan, White);

    Procedure Clearscreen Is
    Begin
	Case Terminal Is
	When Datamedia1520 =>  Null;
	When Zenith =>  Put(Esc);  Put('E');
	When Televideo950 =>  Put(Character'Val(26));
	When Vt100 | Colorscan10 =>  Put(Esc);  Put("[2J");
	End Case;
	New_Line;
    End Clearscreen;

    Procedure Gotorc(R, C: In Integer) Is
    Begin
	Case Terminal Is
	When Zenith =>
	    Put(Esc);
	    Put('Y');
	    Put(Character'Val(32 + R));
	    Put(Character'Val(32 + C));
	When Televideo950 =>
	    Put(Esc);
	    Put('=');
	    Put(Character'Val(32 + R));
	    Put(Character'Val(32 + C));
	When Datamedia1520 =>  Null;
	When Vt100 | Colorscan10 =>
	    Put(Esc);
	    Put('[');
	    Put(R);
	    Put(';');
	    Put(C);
	    Put('H');
	End Case;
    End Gotorc;

    Procedure Setcolor(Foreground, Background: In Colors) Is

	Function Colornumber(Color: In Colors) Return Character Is
	Begin
	    Case Color Is
	    When Black =>  Return '0';
	    When Blue =>  Return '1';
	    When Red =>  Return '2';
	    When Green =>  Return '3';
	    When Yellow =>  Return '4';
	    When Magenta =>  Return '5';
	    When Cyan =>  Return '6';
	    When White =>  Return '7';
	    End Case;
	End Colornumber;

    Begin
	Put(Esc);
	Put('[');
	Put('1');
	Put(Colornumber(Foreground));
	Put(';');
	Put('2');
	Put(Colornumber(Background));
	Put('m');
    End Setcolor;

    Procedure Movetosquare(R, C: In Integer) Is
    Begin
	If Size < 10 Then
	    Gotorc(R * 2, C * 3);
	Else
	    Gotorc(R, C * 4);
	End If;
    End Movetosquare;

    Function Askterminal Return Terminals Is
	Code, Dummy: Character;
    Begin
	While True Loop
	    Put("Terminal:");
	    New_Line;
	    Put("    a) Televideo 950");
	    New_Line;
	    Put("    b) Zenith");
	    New_Line;
	    Put("    c) Datamedia 1520");
	    New_Line;
	    Put("    d) VT100");
	    New_Line;
	    Put("    e) ColorScan 10");
	    New_Line;
	    Put("=> ");
	    Get(Code);
	    Get(Dummy);
	    Case Code Is
	    When 'A' | 'a' =>  Return Televideo950;
	    When 'B' | 'b' =>  Return Zenith;
	    When 'C' | 'c' =>  Return Datamedia1520;
	    When 'D' | 'd' =>  Return Vt100;
	    When 'E' | 'e' =>  Return Colorscan10;
	    When Others =>
		Put("Invalid selection: ");
		Put(Code);
		New_Line;
	    End Case;
	End Loop;
    End Askterminal;

    Function Squarecolor(R, C: In Integer) Return Colors Is
    Begin
	If (R + C) mod 2 = 0 Then
	    Return White;
	Else
	    Return Red;
	End If;
    End Squarecolor;

    Function Numcolor(R, C: In Integer) Return Colors Is
    Begin
	If (R + C) mod 2 = 0 Then
	    Return Black;
	Else
	    Return Yellow;
	End If;
    End Numcolor;

    Procedure Pick_Move(Min: Out Integer) Is
	Minexits: Integer := 999999;
    Begin
	Min := 1;
	For P In 1..Npos Loop
	    Exits := 0;
	    For K In 1..8 Loop
		Newi := Nexti(P) + B(K).I;
		Newj := Nextj(P) + B(K).J;
		If Newi > Size or else Newi < 1 or else 
		   Newj > Size or else Newj < 1 or else 
		   C(Newi)(Newj) /= 0 Then
		    Null;
		Else
		    Exits := Exits + 1;
		End If;
	    End Loop;
	    If Minexits > Exits Then
		Minexits := Exits;  Min := P;
	    End If;
	End Loop;
    End Pick_Move;

Begin
    Terminal := Askterminal;
    While Size = 0 Loop
	Put("Size of board [4..16] : ");
	Get(Size);
	If Size Not In 4..16 Then  Size := 0;  End If;
    End Loop;
    B(1).I := 1;
    B(1).J := - 2;
    B(2).I := 2;
    B(2).J := - 1;
    B(3).I := 2;
    B(3).J := 1;
    B(4).I := 1;
    B(4).J := 2;
    B(5).I := - 1;
    B(5).J := 2;
    B(6).I := - 2;
    B(6).J := 1;
    B(7).I := - 2;
    B(7).J := - 1;
    B(8).I := - 1;
    B(8).J := - 2;
    I := 0;
    While I = 0 Loop
	Put("Starting position (row column): ");
	Get(I);
	Get(J);
	If (I Not In 1..Size) or else (J Not In 1..Size) Then
	    I := 0;
	End If;
    End Loop;
    Clearscreen;
    If Terminal = Colorscan10 or else Terminal = Vt100 Then
	Setcolor(foreground => Blue, background => Black);
	Gotorc(20, 20);
	Put(Esc);
	Put("#3");
	Put("Knights tour");
	Gotorc(21, 20);
	Put(Esc);
	Put("#4");
	Put("Knights tour");
    Else
	Gotorc(20, 40);  Put("Knights tour");
    End If;
    New_Line;
    For X In 1..Size Loop
	For Y In 1..Size Loop
	    Movetosquare(X, Y);
	    If Terminal = Colorscan10 Then
		Setcolor(foreground => Black, 
			 background => Squarecolor(X, Y));
		Put("  ");
		If Size > 9 Then  Put(' ');  End If;
	    Else
		Put(".");
	    End If;
	End Loop;
    End Loop;
    C(I)(J) := 1;
    Movetosquare(I, J);
    If Terminal = Colorscan10 Then
	Setcolor(foreground => Numcolor(I, J), 
		 background => Squarecolor(I, J));
    End If;
    Put(1);
    New_Line;
    For M In 2..Size * Size Loop
	Npos := 0;
	For P In 1..8 Loop
	    Newi := I + B(P).I;
	    Newj := J + B(P).J;
	    If Newi > Size or else Newi < 1 or else 
	       Newj > Size or else Newj < 1 or else 
	       C(Newi)(Newj) /= 0 Then
		Null;
	    Else
		Npos := Npos + 1;
		Nexti(Npos) := Newi;
		Nextj(Npos) := Newj;
	    End If;
	End Loop;
	If Npos = 0 Then
	    If Terminal = Colorscan10 Then
		Setcolor(foreground => Yellow, background => Black);
		Gotorc(20, 1);
		Put("No path found");
		Gotorc(21, 1);
		Put("No path found");
	    Else
		Gotorc(20, 1);  Put("No path found");
	    End If;
	    New_Line;
	    Return;
	End If;
	Pick_Move(Min);
	I := Nexti(Min);
	J := Nextj(Min);
	C(I)(J) := M;
	Movetosquare(I, J);
	If Terminal = Colorscan10 Then
	    Setcolor(foreground => Numcolor(I, J), 
		     background => Squarecolor(I, J));
	End If;
	Put(M);
	New_Line;
    End Loop;
    If Terminal = Colorscan10 Then
	Setcolor(foreground => Yellow, background => Black);
	Gotorc(20, 1);
	Put("Path found");
	Gotorc(21, 1);
	Put("Path found");
    Else
	Gotorc(20, 1);  Put("Path found");
    End If;
    New_Line;
    Setcolor(foreground => Green, background => Black);
End Knights;
