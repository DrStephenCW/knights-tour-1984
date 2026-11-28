program knights(input,output);
(*
--.
--.
--. knights tour using warnsdorff's rule
--.
--.       attempts to find a complete tour of a chess knight
--.	  on an n x n chess board.  a tour is a sequence of legal
--.	  moves such that each square of the chess board is reached
--.	  exactly once. 
--. 
*)
label 999;
const	esc = 27;
type
    row = array [0..16] of integer;
    board = array [0..16] of row;
    amove = record  i, j: -2..2;  end;
    moves = array [0..8] of amove;
    terminals = 
	    (zenith, televideo950, datamedia1520, vt100, colorscan10);
    colors = 
	    (black, blue, red, green, yellow, magenta, cyan, white);
var
    c: board;
    b: moves;
    p: integer;
    size: integer;
    x, y, i, j, m, npos, newi, newj, min, exits: integer;
    nexti, nextj: array [1..8] of integer;
    terminal: terminals;

    procedure null;
    begin end;

    procedure clearscreen;
    begin
	case terminal of
	 datamedia1520 : null;
	 zenith : begin write(chr(esc));  write('E'); end;
	 televideo950 : write(chr(26));
	 vt100, colorscan10 : begin write(chr(esc));  write('[2J'); end
	end;
	writeln;
    end;

    procedure gotorc(r, c: integer);
    begin
	case terminal of
	 zenith : begin
	    write(chr(esc));
	    write('Y');
	    write(chr(32 + r));
	    write(chr(32 + c));
	 end;
	 televideo950 : begin
	    write(chr(esc));
	    write('=');
	    write(chr(32 + r));
	    write(chr(32 + c));
	 end;
	 datamedia1520 : null;
	 vt100, colorscan10 : begin
	    write(chr(esc));
	    write('[');
	    write(r:0);
	    write(';');
	    write(c:0);
	    write('H');
	 end
	end;
    end;

    procedure setcolor(foreground, background: colors);

	function colornumber(color: colors) : char;
	begin
	    case color of
	     black :  colornumber := '0';
	     blue :  colornumber := '1';
	     red :  colornumber := '2';
	     green :  colornumber := '3';
	     yellow :  colornumber := '4';
	     magenta :  colornumber := '5';
	     cyan :  colornumber := '6';
	     white :  colornumber := '7'
	    end;
	end;

    begin
	write(chr(esc));
	write('[');
	write('1');
	write(colornumber(foreground));
	write(';');
	write('2');
	write(colornumber(background));
	write('m');
    end;

    procedure movetosquare(r, c: integer);
    begin
	if size < 10 then
	    gotorc(r * 2, c * 3)
	else
	    gotorc(r, c * 4);
    end;

    function askterminal : terminals;
	label 999;
	var code: char;
    begin
	while true do begin
	    write('Terminal:');
	    writeln;
	    write('    a) televideo 950');
	    writeln;
	    write('    b) zenith');
	    writeln;
	    write('    c) datamedia 1520');
	    writeln;
	    write('    d) vt100');
	    writeln;
	    write('    e) colorscan 10');
	    writeln;
	    write('=> ');
	    readln(code);
	    if code in ['a', 'b', 'c', 'd', 'e',
			'A', 'B', 'C', 'D', 'E'] then begin
	      case code of
	       'A', 'a' :  askterminal := televideo950;
	       'B', 'b' :  askterminal := zenith;
	       'C', 'c' :  askterminal := datamedia1520;
	       'D', 'd' :  askterminal := vt100;
	       'E', 'e' :  askterminal := colorscan10
	      end;
	      goto 999;
	    end
	    else begin
		write('Invalid selection: ');
		write(code);
		writeln;
	    end;
	end;
      999:
    end;

    function squarecolor(r, c: integer) : colors;
    begin
	if (r + c) mod 2 = 0 then
	    squarecolor := white
	else
	    squarecolor := red;
    end;

    function numcolor(r, c: integer) : colors;
    begin
	if (r + c) mod 2 = 0 then
	    numcolor := black
	else
	    numcolor := yellow;
    end;

    procedure pickmove(var min: integer);
	var minexits: integer;
	    k : integer;
    begin
	minexits := 999999;
	min := 1;
	for p := 1 to npos do begin
	    exits := 0;
	    for k := 1 to 8 do begin
		newi := nexti[p] + b[k].i;
		newj := nextj[p] + b[k].j;
		if (newi <= size) and (newi >= 1) and 
		   (newj <= size) and (newj >= 1) then 
		   if (c[newi][newj] = 0) then
		    exits := exits + 1;
	    end;
	    if minexits > exits then begin
		minexits := exits;  min := p;
	    end;
	end;
    end;

begin
    p := 1;
    size := 0;
    terminal := askterminal;
    while size = 0 do begin
	write('size of board [4..16] : ');
	readln(size);
	if not (size in [4..16]) then  size := 0;
    end;
    b[1].i := 1;
    b[1].j := -2;
    b[2].i := 2;
    b[2].j := -1;
    b[3].i := 2;
    b[3].j := 1;
    b[4].i := 1;
    b[4].j := 2;
    b[5].i := -1;
    b[5].j := 2;
    b[6].i := -2;
    b[6].j := 1;
    b[7].i := -2;
    b[7].j := -1;
    b[8].i := -1;
    b[8].j := -2;
    i := 0;
    while i = 0 do begin
	write('Starting position (row column): ');
	readln(i,j);
	if (not (i in [1..size])) or (not (j in [1..size])) then
	    i := 0;
    end;
    clearscreen;
    if (terminal = colorscan10) or (terminal = vt100) then begin
	setcolor(blue, black);
	gotorc(20, 20);
	write(chr(esc));
	write('#3');
	write('Knights tour');
	gotorc(21, 20);
	write(chr(esc));
	write('#4');
	write('Knights tour');
    end
    else begin
	gotorc(20, 40);  write('Knights tour');
    end;
    writeln;
    for x := 1 to size do begin
	for y := 1 to size do begin
	    movetosquare(x, y);
	    if terminal = colorscan10 then begin
		setcolor(black, squarecolor(x, y));
		write('  ');
		if size > 9 then  write(' '); 
	    end
	    else
		write('.');
	end;
    end;
    c[i][j] := 1;
    movetosquare(i, j);
    if terminal = colorscan10 then
	setcolor(numcolor(i, j), squarecolor(i, j));
    write(1:0);
    writeln;
    for m := 2 to size * size do begin
	npos := 0;
	for p := 1 to 8 do begin
	    newi := i + b[p].i;
	    newj := j + b[p].j;
	    if (newi <= size) and (newi >= 1) and 
	       (newj <= size) and (newj >= 1) then
	       if (c[newi][newj] = 0) then begin
		npos := npos + 1;
		nexti[npos] := newi;
		nextj[npos] := newj;
	    end;
	end;
	if npos = 0 then begin
	    if terminal = colorscan10 then begin
		setcolor(yellow, black);
		gotorc(20, 1);
		write('No path found');
		gotorc(21, 1);
		write('No path found');
	    end
	    else begin
		gotorc(20, 1);  write('No path found');
	    end;
	    writeln;
	    goto 999;
	end;
	pickmove(min);
	i := nexti[min];
	j := nextj[min];
	c[i][j] := m;
	movetosquare(i, j);
	if terminal = colorscan10 then
	    setcolor(numcolor(i, j), squarecolor(i, j));
	write(m:0);
	writeln;
    end;
    if terminal = colorscan10 then begin
	setcolor(yellow, black);
	gotorc(20, 1);
	write('Path found');
	gotorc(21, 1);
	write('Path found');
    end
    else begin
	gotorc(20, 1);  write('Path found');
    end;
    writeln;
    setcolor(green, black);
999:
end.
