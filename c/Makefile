# The 1984 C Knight's Tour (lib/k.c), unchanged, linked with runtime.c.
# k.c is K&R C, so gcc is told to accept the 1984 dialect.
CC     ?= gcc
CFLAGS ?= -O2
OLDC    = -std=gnu89 -w -Dmain=k_init

all: knights knights_any thesis_knights

knights: k.c runtime.c
	$(CC) $(CFLAGS) $(OLDC) -c k.c -o k.o
	$(CC) $(CFLAGS) -c runtime.c -o runtime.o
	$(CC) -o $@ k.o runtime.o

# k.c as found always starts at square 1 1: the two getint calls for the
# starting square were commented out by hand in 1984.  knights_any puts
# them back (on a copy, k_any.c) so every start square can be tested.
knights_any: k.c runtime.c
	sed -e 's|^/\*    getint(&i); \*/ i = 1;|    getint(\&i);|' \
	    -e 's|^/\*    getint(&j); \*/ j = 1;|    getint(\&j);|' k.c > k_any.c
	$(CC) $(CFLAGS) $(OLDC) -c k_any.c -o k_any.o
	$(CC) $(CFLAGS) -c runtime.c -o runtime.o
	$(CC) -o $@ k_any.o runtime.o

# The benchmark copy from the thesis directory: terminal, board size and
# start square are wired in (ColorScan 10, 6x6, square 1 1).
thesis_knights: thesis_knights.c adamacs runtime.c
	$(CC) $(CFLAGS) $(OLDC) -I. -c thesis_knights.c -o thesis_knights.o
	$(CC) $(CFLAGS) -c runtime.c -o runtime.o
	$(CC) -o $@ thesis_knights.o runtime.o

clean:
	rm -f *.o k_any.c knights knights_any thesis_knights
