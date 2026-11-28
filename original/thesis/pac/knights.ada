with text_io;  use text_io;
procedure knights is
--.
--.	This version is for the ICSC ADA compiler.
--.
--. Knights Tour using Warnsdorff's Rule
--.
--.       Attempts to find a complete tour of a chess knight
--.	  on an n x n chess board.  A tour is a sequence of legal
--.	  moves such that each square of the chess board is reached
--.	  exactly once. 
--. 
    esc: constant character := character'val(27);
    type row is array (0..16) of integer;
    type board is array (0..16) of row;
    type a_move is
	   record
		i,j: integer range -2..2;
	   end record;
    type moves is 
	array (0..8) of a_move;
    type terminals is 
	(zenith, televideo950, datamedia1520, 
	 vt100, colorscan10);
    c: board;
    b: moves;
    p: integer := 1;
    size: integer := 0;
    x, y, i, j, m, npos, newi, newj, min, exits: 
	integer;
    nexti, nextj: array (1..8) of integer;
    terminal: terminals;
    type colors is 
	(black, blue, red, green, yellow, magenta, 
	 cyan, white);

    procedure clearscreen is
    begin
	case terminal is
	when datamedia1520 =>  null;
	when zenith =>
	    put(esc);
	    put('E');
	when televideo950 =>
	    put(character'val(26));
	when vt100 | colorscan10 =>
	    put(esc);
	    put("[2J");
	end case;
	new_line;
    end clearscreen;

    procedure gotorc(r, c: in integer) is
    begin
	case terminal is
	when zenith =>
	    put(esc);
	    put('Y');
	    put(character'val(32 + r));
	    put(character'val(32 + c));
	when televideo950 =>
	    put(esc);
	    put('=');
	    put(character'val(32 + r));
	    put(character'val(32 + c));
	when datamedia1520 =>  null;
	when vt100 | colorscan10 =>
	    put(esc);
	    put('[');
	    put(r);
	    put(';');
	    put(c);
	    put('H');
	end case;
    end gotorc;

    procedure setcolor(
	    foreground, background: in colors) is

	function colornumber(color: in colors) 
	    return character is
	begin
	    case color is
	    when black =>  return '0';
	    when blue =>  return '1';
	    when red =>  return '2';
	    when green =>  return '3';
	    when yellow =>  return '4';
	    when magenta =>  return '5';
	    when cyan =>  return '6';
	    when white =>  return '7';
	    end case;
	end colornumber;

    begin
	put(esc);
	put('[');
	put('1');
	put(colornumber(foreground));
	put(';');
	put('2');
	put(colornumber(background));
	put('m');
    end setcolor;

    procedure movetosquare(r, c: in integer) is
    begin
	if size < 10 then
	    gotorc(r * 2, c * 3);
	else
	    gotorc(r, c * 4);
	end if;
    end movetosquare;

    function askterminal 
	return terminals is
	code, dummy: character;
    begin
	while true loop
	    put("Terminal:");
	    new_line;
	    put("    a) Televideo 950");
	    new_line;
	    put("    b) Zenith");
	    new_line;
	    put("    c) Datamedia 1520");
	    new_line;
	    put("    d) VT100");
	    new_line;
	    put("    e) ColorScan 10");
	    new_line;
	    put("=> ");
	    get(code);
	    get(dummy);
	    case code is
	    when 'A' | 'a' =>
		return televideo950;
	    when 'B' | 'b' =>  return zenith;
	    when 'C' | 'c' =>
		return datamedia1520;
	    when 'D' | 'd' =>  return vt100;
	    when 'E' | 'e' =>  return colorscan10;
	    when others =>
		put("Invalid selection: ");
		put(code);
		new_line;
	    end case;
	end loop;
    end askterminal;

    function squarecolor(r, c: in integer) 
	return colors is
    begin
	if (r + c) mod 2 = 0 then
	    return white;
	else
	    return red;
	end if;
    end squarecolor;

    function numcolor(r, c: in integer) 
	return colors is
    begin
	if (r + c) mod 2 = 0 then
	    return black;
	else
	    return yellow;
	end if;
    end numcolor;

    procedure pick_move(min: out integer) is
	minexits: integer := 999999;
    begin
	min := 1;
	for p in 1..npos loop
	    exits := 0;
	    for k in 1..8 loop
		newi := nexti(p) + b(k).i;
		newj := nextj(p) + b(k).j;
		if newi > size or else 
		   newi < 1 or else 
		   newj > size or else 
		   newj < 1 or else 
		   c(newi)( newj) /= 0 then
		    null;
		else
		    exits := exits + 1;
		end if;
	    end loop;
	    if minexits > exits then
		minexits := exits;  min := p;
	    end if;
	end loop;
    end pick_move;

begin
    terminal := askterminal;
    while size = 0 loop
	put("Size of board [4..16] : ");
	get(size);
	if size not in 4..16 then
	    size := 0;
	end if;
    end loop;
    b(1).i := 1;
    b(1).j := - 2;
    b(2).i := 2;
    b(2).j := - 1;
    b(3).i := 2;
    b(3).j := 1;
    b(4).i := 1;
    b(4).j := 2;
    b(5).i := - 1;
    b(5).j := 2;
    b(6).i := - 2;
    b(6).j := 1;
    b(7).i := - 2;
    b(7).j := - 1;
    b(8).i := - 1;
    b(8).j := - 2;
    i := 0;
    while i = 0 loop
	put("Starting position (row column): ");
	get(i);
	get(j);
	if (i not in 1..size) or else 
	   (j not in 1..size) then
	    i := 0;
	end if;
    end loop;
    clearscreen;
    if terminal = colorscan10 or else 
       terminal = vt100 then
	setcolor(foreground => blue, 
		 background => black);
	gotorc(20, 20);
	put(esc);
	put("#3");
	put("Knights tour");
	gotorc(21, 20);
	put(esc);
	put("#4");
	put("Knights tour");
    else
	gotorc(20, 40);  put("Knights tour");
    end if;
    new_line;
    for x in 1..size loop
	for y in 1..size loop
	    movetosquare(x, y);
	    if terminal = colorscan10 then
		setcolor(foreground => black, 
			 background => 
		      squarecolor(x, y));
		put("  ");
		if size > 9 then
		    put(' ');
		end if;
	    else
		put(".");
	    end if;
	end loop;
    end loop;
    c(i)( j) := 1;
    movetosquare(i, j);
    if terminal = colorscan10 then
	setcolor(foreground => numcolor(i, j), 
		 background => squarecolor(i, j));
    end if;
    put(1);
    new_line;
    for m in 2..size * size loop
	npos := 0;
	for p in 1..8 loop
	    newi := i + b(p).i;
	    newj := j + b(p).j;
	    if newi > size or else 
	       newi < 1 or else 
	       newj > size or else 
	       newj < 1 or else 
	       c(newi)( newj) /= 0 then
		null;
	    else
		npos := npos + 1;
		nexti(npos) := newi;
		nextj(npos) := newj;
	    end if;
	end loop;
	if npos = 0 then
	    if terminal = colorscan10 then
		setcolor(foreground => yellow, 
			 background => black);
		gotorc(20, 1);
		put("No path found");
		gotorc(21, 1);
		put("No path found");
	    else
		gotorc(20, 1);
		put("No path found");
	    end if;
	    new_line;
	    return;
	end if;
	pick_move(min);
	i := nexti(min);
	j := nextj(min);
	c(i)( j) := m;
	movetosquare(i, j);
	if terminal = colorscan10 then
	    setcolor(foreground => numcolor(i, j), 
		     background => 
		  squarecolor(i, j));
	end if;
	put(m);
	new_line;
    end loop;
    if terminal = colorscan10 then
	setcolor(foreground => yellow, 
		 background => black);
	gotorc(20, 1);
	put("Path found");
	gotorc(21, 1);
	put("Path found");
    else
	gotorc(20, 1);  put("Path found");
    end if;
    new_line;
    setcolor(foreground => green, 
	     background => black);
end knights;
