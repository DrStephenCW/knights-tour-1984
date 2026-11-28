/* runtime.c -- stands in for Arcturus 1.6-A when the 1984 C Knight's Tour
   runs on its own.

   Inside Arcturus, k.c was compiled to k.O and pulled in with
   load("k").  The import laundry (object.c) then bound the
   calls k.c makes -- putchr, putstr, putint, new_line, getchr, getint --
   to the interpreter's own I/O routines.  These are small C versions of
   those routines, and main() does what Arcturus did: run the package's
   initialization code (k.c's empty "main", renamed k_init by the
   Makefile) and then call the exported procedure knights(). */
#include <stdio.h>

void putchr(int c)          { putchar(c); }
void putstr(const char *s)  { fputs(s, stdout); }
void putint(int n, int w)   { printf("%*d", w, n); }
void new_line(int n)        { do putchar('\n'); while (--n > 0); }
void getchr(char *c)        { int ch = getchar(); *c = ch == EOF ? 4 : ch; }
void getint(int *n)         { if (scanf("%d", n) != 1) *n = 0; }

int k_init(void);
int knights(void);

int main(void)
{
	k_init();
	knights();
	return 0;
}
