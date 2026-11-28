/*
	Original in Applesoft Basic (ha ha) from a trade journal.
	Translated to Ada by Stephen Willson.
	Fixed up by Frank Tadman to use Warnsdorff's rule.
	Translated by the now defunct "cpp.c" to C.
	Manually hacked around on occasion by Stephen Willson.
*/

main() {}	/* Package initialization code goes in here. */

#define not !

static IN(expr, lowerbound, upperbound)
int expr, lowerbound, upperbound;
/* as in "if x in 1..10" */
{
        if (((expr) >= lowerbound) && ((expr) <= upperbound)) return 1;
        else return 0;
}

/* Declare stuff static that is local to the package */

static   char esc = (char)(27)/* constant */;
         typedef int board[17][17];
         typedef int moves[9][3];
         typedef enum {zenith,televideo950,datamedia1520,vt100,colorscan10} terminals;
static   board c;
static   moves b;
static   int p = 1;
static   int size = 0;
static   int x,y,i,j,m,npos,newi,newj,min,exits;
         typedef int SHW0[9];	/* cpp.c generated name */
static   SHW0 nexti,nextj;
static   terminals terminal;
  typedef enum {black,blue,red,green,yellow,magenta,cyan,white} colors;

static clearscreen()
{
  switch(terminal)  {
      case datamedia1520:
          /* null*/;
          break;
      case zenith:
          putchr(esc);
          putchr('E');
          break;
      case televideo950:
          putchr((char)(26));
          break;
      case vt100:
      case colorscan10:
          putchr(esc);
          putstr("[2J");
          break;
      }
  new_line(1);
} /* end clearscreen */

static gotorc(r,c)
int r;
int c;
{
  switch(terminal)  {
      case zenith:
          putchr(esc);
          putchr('Y');
          putchr((char)((32 + r)));
          putchr((char)((32 + c)));
          break;
      case televideo950:
          putchr(esc);
          putchr('=');
          putchr((char)((32 + r)));
          putchr((char)((32 + c)));
          break;
      case datamedia1520:
          /* null*/;
          break;
      case vt100:
      case colorscan10:
          putchr(esc);
          putchr('[');
          putint(r,0);
          putchr(';');
          putint(c,0);
          putchr('H');
          break;
      }
} /* end gotorc */



static char colornumber(color)
colors color;
{
  switch(color)  {
      case black:
          return '0';
          break;
      case blue:
          return '1';
          break;
      case red:
          return '2';
          break;
      case green:
          return '3';
          break;
      case yellow:
          return '4';
          break;
      case magenta:
          return '5';
          break;
      case cyan:
          return '6';
          break;
      case white:
          return '7';
          break;
      }
} /* end colornumber */
static setcolor(foreground,background)
colors foreground;
colors background;
{
  if((terminal == colorscan10)) {
    putchr(esc);
    putchr('[');
    putchr('1');
    putchr(colornumber(foreground));
    putchr(';');
    putchr('2');
    putchr(colornumber(background));
    putchr('m');
  }
} /* end setcolor */

static movetosquare(r,c)
int r;
int c;
{
  if((size < 10)) {
    gotorc((r * 2),(c * 3));
  } else {
    gotorc(r,(c * 4));
  }
} /* end movetosquare */


static   char code,dummy;
static   terminals askterminal()
{
  while(1) {
    putstr("Terminal:");
    new_line(1);
    putstr("    a) Televideo 950");
    new_line(1);
    putstr("    b) Zenith");
    new_line(1);
    putstr("    c) Datamedia 1520");
    new_line(1);
    putstr("    d) VT100");
    new_line(1);
    putstr("    e) ColorScan 10");
    new_line(1);
    putstr("=> ");
    getchr(&code);
    code = (char)(((int)(code) % 128));
    getchr(&dummy);	/* Ada craziness; toss newline character */
    switch(code)  {
        case 'A':
        case 'a':
            return televideo950;
            break;
        case 'B':
        case 'b':
            return zenith;
            break;
        case 'C':
        case 'c':
            return datamedia1520;
            break;
        case 'D':
        case 'd':
            return vt100;
            break;
        case 'E':
        case 'e':
            return colorscan10;
            break;
        default:
            putstr("Invalid selection: ");
            putchr(code);
            new_line(1);
            break;
        }
  } /* end while */
} /* end askterminal */

static colors squarecolor(r,c)
int r;
int c;
{
  if(((((r + c)) % 2) == 0)) {
    return white;
  } else {
    return red;
  }
} /* end squarecolor */

static colors numcolor(r,c)
int r;
int c;
{
  if(((((r + c)) % 2) == 0)) {
    return black;
  } else {
    return yellow;
  }
} /* end numcolor */


static  int minexits;
static int pick_move()
{
  min = 1;
  minexits = 999999;
  {int p;
  for(p = 1; p <= npos; p++) {
    exits = 0;
    {int k;
    for(k = 1; k <= 8; k++) {
      newi = (nexti[p] + b[k][1]);
      newj = (nextj[p] + b[k][2]);
      if((((((newi > size) || (newi < 1)) || (newj > size)) || (newj < 1)) || (c[newi][newj] != 0))) {
        /* null*/;
      } else {
        exits = (exits + 1);
      }
    }} /* end for loop */
    if((minexits > exits)) {
      minexits = exits;
      min = p;
    }
  }} /* end for loop */
  return min;
} /* end pick_move */

knights()
{
  terminal = askterminal();
  while((size == 0)) {
    putstr("Size of board [4..16] : ");
    getint(&size);
    if( not( IN(size,4,16))) {
      size = 0;
    }
  } /* end while */
  b[1][1] = 1;
  b[1][2] = (- 2);
  b[2][1] = 2;
  b[2][2] = (- 1);
  b[3][1] = 2;
  b[3][2] = 1;
  b[4][1] = 1;
  b[4][2] = 2;
  b[5][1] = (- 1);
  b[5][2] = 2;
  b[6][1] = (- 2);
  b[6][2] = 1;
  b[7][1] = (- 2);
  b[7][2] = (- 1);
  b[8][1] = (- 1);
  b[8][2] = (- 2);
  i = 0;
  while((i == 0)) {
    putstr("Starting position (row column): ");
/*    getint(&i); */ i = 1;
/*    getint(&j); */ j = 1;
    if(( not( IN(i,1,size)) ||  not( IN(j,1,size)))) {
      i = 0;
    }
  } /* end while */
  clearscreen();
  if(((terminal == colorscan10) || (terminal == vt100))) {
    setcolor(/* foreground => */blue,/* background => */black);
    gotorc(20,20);
    putchr(esc);
    putstr("#3");
    putstr("Knights tour");
    gotorc(21,20);
    putchr(esc);
    putstr("#4");
    putstr("Knights tour");
  } else {
    gotorc(20,40);
    putstr("Knights tour");
  }
  new_line(1);
  {int x;
  for(x = 1; x <= size; x++) {
    {int y;
    for(y = 1; y <= size; y++) {
      movetosquare(x,y);
      if((terminal == colorscan10)) {
        setcolor(/* foreground => */black,/* background => */squarecolor(x,y));
        putstr("  ");
        if((size > 9)) {
          putchr(' ');
        }
      } else {
        putchr('.');
      }
    }} /* end for loop */
  }} /* end for loop */
  c[i][j] = 1;
  movetosquare(i,j);
  if((terminal == colorscan10)) {
    setcolor(/* foreground => */numcolor(i,j),/* background => */squarecolor(i,j));
  }
  putint(1,0);
  new_line(1);
  {int m;
  for(m = 2; m <= (size * size); m++) {
    npos = 0;
    {int p;
    for(p = 1; p <= 8; p++) {
      newi = (i + b[p][1]);
      newj = (j + b[p][2]);
      if((((((newi > size) || (newi < 1)) || (newj > size)) || (newj < 1)) || (c[newi][newj] != 0))) {
        /* null*/;
      } else {
        npos = (npos + 1);
        nexti[npos] = newi;
        nextj[npos] = newj;
      }
    }} /* end for loop */
    if((npos == 0)) {
      if(((terminal == colorscan10) || (terminal == vt100))) {
        setcolor(/* foreground => */yellow,/* background => */black);
        gotorc(20,1);
        putstr("No path found");
        gotorc(21,1);
        putstr("No path found");
      } else {
        gotorc(20,1);
        putstr("No path found");
      }
      new_line(1);
      return;
    }
    min = pick_move();
    gotorc(22,10);
    i = nexti[min];
    j = nextj[min];
    c[i][j] = m;
    movetosquare(i,j);
    if((terminal == colorscan10)) {
      setcolor(/* foreground => */numcolor(i,j),/* background => */squarecolor(i,j));
    }
    putint(m,0);
    new_line(1);
  }} /* end for loop */
  if(((terminal == colorscan10) || (terminal == vt100))) {
    setcolor(/* foreground => */yellow,/* background => */black);
    gotorc(20,1);
    putstr("Path found");
    gotorc(21,1);
    putstr("Path found");
  } else {
    gotorc(20,1);
    putstr("Path found");
  }
  new_line(1);
  if((terminal == colorscan10)) {
    setcolor(/* foreground => */green,/* background => */black);
  }
} /* end knights */
