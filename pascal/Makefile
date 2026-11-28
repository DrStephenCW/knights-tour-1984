# The 1984 Pascal Knight's Tour (original/thesis/pascal), unchanged.
# -Miso: Free Pascal's default mode has 16-bit integers, and the program
# needs 32 bits (minexits := 999999), as Berkeley Pascal on the VAX had.
knights: knights.pas
	fpc -Miso -O2 knights.pas

clean:
	rm -f knights *.o
