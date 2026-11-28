# The 1984 Arcturus Knight's Tour (original/ada/t/knights) built with GNAT.
# knights.adb is that file with two lines changed; see the README.
knights: knights.adb arcturus_io.ads arcturus_io.adb
	gnatmake -q -O2 knights.adb

clean:
	rm -f knights *.o *.ali
