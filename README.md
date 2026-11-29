# Knight's Tour, 1983-84: the Arcturus benchmark

_This recovery project was done with Claude Opus 5.5 Medium Effort guided by Stephen Clarke-Willson._

This is the Knight's Tour program from Stephen Willson's first PhD thesis
draft at UC Irvine (1983-84), *On the Construction of Interactive Programming
Environments for Strongly Typed Programming Languages*. It was the standard
test program for **Arcturus**, the interactive Ada environment built at the
UCI Programming Environment Project. It exists in Ada, C and Pascal, and all
three survive on the 1984 backup tapes.

The program moves a knight around an n x n board (4 to 16) so that it
visits every square once. It picks each move with **Warnsdorff's rule**: go
to the square that has the fewest onward moves. It draws the board on a
Zenith, Televideo 950, Datamedia 1520, VT100 or ColorScan 10 terminal.

From the header of the C version:

    Original in Applesoft Basic (ha ha) from a trade journal.
    Translated to Ada by Stephen Willson.
    Fixed up by Frank Tadman to use Warnsdorff's rule.
    Translated by the now defunct "cpp.c" to C.
    Manually hacked around on occasion by Stephen Willson.

## What we found

- **The 1984 Ada runs unchanged in Arcturus 1.6-A, and gives the thesis's
  numbers.** Under the Linux port of the interpreter, `treesize` reports
  `1155 nodes, 25100 bytes` for the program. The thesis says "25,100 bytes
  contained in 1,155 internal form nodes".
- **The four versions agree on every tour.** The original in Arcturus, the
  same Ada under GNAT, the 1984 C, and the 1984 Pascal were run on every
  start square of every board size from 4 to 10, plus 12 and 16. That is 771
  runs, and all four gave the same board every time. 660 of them find a
  full tour.
- **The source sizes in the thesis table are these exact files.** See
  [Thesis numbers](#thesis-numbers) below.
- **The Ada-to-C translator and the object loader are both on the tape.**
  The translator, `cpp.c`, was Stephen's, and it was dropped from Arcturus as
  "didn't work and confused people". The loader, `object.c` (the "import
  laundry"), was finished and is linked into the January 1984 binary. With
  it, `load("k")` pulled the compiled C Knight's Tour into a running
  Arcturus. See [docs/laundries.md](docs/laundries.md).

On a 5x5 board from square 1 1, all four print:

```
  1  24  13  18   7
 14  19   8  23  12
  9   2  25   6  17
 20  15   4  11  22
  3  10  21  16   5
Path found
```

The C benchmark copy measured in the thesis (`original/thesis/C`) always runs
6x6 from square 1 1:

```
  1  10  31  20   7  12
 32  19   8  11  30  21
  9   2  29  36  13   6
 18  33  16  27  22  25
  3  28  35  24   5  14
 34  17   4  15  26  23
Path found
```

## The versions on the tape

Paths are under `PhD Thesis - Interactive Programming Environments` on the
tapes. Everything listed is in [original/](original/), byte for byte.

| File here | What it is |
|---|---|
| `original/ada/t/knights` | **The thesis version.** Warnsdorff's rule, five terminal types, colour on the ColorScan 10. Printed in the thesis appendix |
| `original/ada/usr/knights` | The copy Arcturus saved in its `usr` directory, pretty-printed (lower case, reformatted) |
| `original/thesis/flisp` | Byte-identical to `t/knights`, despite the name |
| `original/thesis/trash.bin/knights` | Another pretty-printed copy, from the thesis drafts |
| `original/thesis/pac/knights.ada` | "This version is for the ICSC ADA compiler": the Irvine Computer Sciences Corporation compiler, later Irvine Compiler Corp. Adds `with text_io` |
| `original/ada/t/orig_knights` | The first Ada version, before Warnsdorff. It searches by backtracking, on boards up to 8x8 |
| `original/ada/t/hknights` | The same backtracking version for the Zenith terminal |
| `original/ada/t/nknights` | The first Warnsdorff version, three terminals |
| `original/ada/t/macro_knights` | The program rewritten with Arcturus's macro facility (Castor): `macro {move cursor to row(r) column(c)}` |
| `original/ada/t/cut.up.knights` | The thesis version cut into separate top-level declarations |
| `original/ada/lib/k.c` | **The C version**: `cpp.c`'s output, edited by hand. Shaped as a package for the object loader. Start square wired to 1 1 |
| `original/ada/lib/k.s` | Its Ada spec for the loader: `package k is procedure knights; end k;` |
| `original/ada/lib/k.o` | Its compiled VAX object |
| `original/thesis/C` | The C benchmark copy measured in the thesis. Terminal, size and start wired in (ColorScan 10, 6x6, 1 1) |
| `original/thesis/pascal` | **The Pascal version**, for Berkeley Pascal |
| `original/bin/knights` | A VAX 4.2BSD executable of the C version, from the Unix tools directory (`Unix Tools and Utilities/bin`) |
| `original/ada/adamacs`, `original/ada/lib/adamacs` | The header `cpp.c` output included ("macro definitions make Ada go down easy") |
| `original/ada/compile` | The script that made a loadable `.O` file |
| `original/ada/object.c` | The object loader (import laundry), rev 1.6, Nov 1983 |
| `original/ada/_Bcpptest.c` | The Ada-to-C translator, `cpp.c` rev 1.1, Dec 1982 |
| `original/ada/changes` | Arcturus change notes, including the removal of `cpp.c` |
| `original/ada/profile.data/` | `gprof` profiles of Arcturus running the 5x5 tour (`knights_5x5a` to `h`; `f` is empty) and a general one (`ada_prof`) |
| `original/thesis/trash.bin/knights.*`, `backup/knights.ms` | The thesis appendix: the listing and the memory table, in troff |

`object.c` and `_Bcpptest.c` carry the project's 1983 notice, "Copyright
1983 Thomas A. Standish". They are kept as they were. See
[CREDITS.md](CREDITS.md).

## Thesis numbers

The thesis (chapter 2, "A Difference in Kind", `tex-ch/kind.tex`) has a memory table
for the Knight's Tour. Here it is next to what we measured.

**Source sizes.** These match exactly, so we know which files were measured.

| | Thesis (bytes) | File | Size |
|---|---|---|---|
| Arcturus | 6,656 | `ada/t/knights` | 6,656 |
| ICSC compiler | 6,869 | `thesis/pac/knights.ada` | 6,869 |
| Pascal | 6,524 | `thesis/pascal` | 6,524 |
| C | 7,943 | `thesis/C` | 7,943 |

**Arcturus internal form.** Measured with `treesize(knights'sym);` and
`memreport;` in the Linux port of Arcturus 1.6-A. The port is a 32-bit
build, so ints and pointers are the same size as on the VAX.

| | Thesis | Measured |
|---|---|---|
| Internal form (BIF) | 25,100 bytes, 1,155 nodes | **25,100 bytes, 1,155 nodes** |
| Added by `include`, all mallocs | | 27,429 bytes |
| Runtime structures added by a run | 32,204 bytes | 14,776 bytes (5x5 run, malloc total) |

The node count is exact. The runtime figure is not. The thesis doesn't say
which board size, or how it counted, so we can't tell why it differs.

**Object code.** The thesis's column is 1984 VAX code. Ours is x86-64 code
from GCC 13.3, GNAT 13.3 and Free Pascal 3.2.2, counting only the program's
own object file (text + data + bss).

| | Thesis | Measured |
|---|---|---|
| Arcturus (interpreted) | 37,104 | |
| ICSC compiler | 13,656 | |
| Pascal | 22,524 | 7,370 (Free Pascal) |
| C | 4,632 | 4,977 (`thesis/C`, GCC). The 1984 VAX `k.o` is 4,524 |
| Ada | | 4,384 (GNAT) |

**Speed.** The thesis has no timings, only the `gprof` profiles. In them,
`malloc` takes 41% to 69% of Arcturus's time on the 5x5 tour. On the 2026
machine (x86-64 Linux), Arcturus takes about 12 ms for a 16x16 tour. The
compiled C does the whole run, including starting the process, in about
1.3 ms.

## In a browser

[web/index.html](web/index.html) is one standalone page that runs both
algorithms side by side, one step at a time or flat out. On the left is
the brute-force (recursive) search from `orig_knights`, Stephen Willson's Ada
translation of the Basic program. On the right is Warnsdorff's rule from
`knights`, Frank Tadman's version. The brute force can run as written in
1981, or with its two bugs fixed. The Warnsdorff board shows each square
the knight could jump to next, and how many ways out each one has.

`web/knights.js` holds both algorithms, ported step for step from the
Ada. `node web/test.js gnat/knights` checks it against the originals:
- The 1981 search makes 47,448 steps on 4x4 and 32,049,396 on 5x5, then
  fails. That is the same count of "Working on number" updates as the
  original (`hknights`) printed under the Arcturus 1.6-A port.
- The Warnsdorff tours match the GNAT build on all 190 start squares from
  4x4 to 8x8.

The 1981 search can't succeed below 8x8. It starts on row 2, column 1
without marking that square, and it stops only at move 64. On 5x5 it
tried every path, which took Arcturus six minutes.

`python3 web/make_page.py` rebuilds `index.html` from `page.html` and
`knights.js`.

## Running it

You need GNAT, GCC and Free Pascal. On Debian or Ubuntu, install them with
`sudo apt install gnat gcc fp-compiler`.

```
make -C gnat                # gnat/knights
make -C c                   # c/knights, c/knights_any, c/thesis_knights
make -C pascal              # pascal/knights
./gnat/knights
```

Each program asks for a terminal, a board size and a start square. Pick
`d` (VT100) for any modern terminal. `tools/board.py SIZE` turns a VT100
run into a plain board:

```
printf 'd\n8\n1 1\n' | ./pascal/knights | python3 tools/board.py 8
```

To run the original in Arcturus, build the
[ada-interpreter-1984](https://github.com/DrStephenCW/ada-interpreter-1984)
port and type:

```
> include("knights.ada");
> knights;
```

`tools/compare.sh` runs any set of the programs on every start square and
reports where they differ. Give it one command per program, each reading
the answers on stdin:

```
SIZES="4 5 6 7 8" tools/compare.sh ./gnat/knights ./c/knights_any ./pascal/knights
```

## What had to change

**Ada under GNAT** (`gnat/knights.adb`). It has two changes from
`original/ada/t/knights`, plus a `with` line:

1. `Terminal := Askterminal();` becomes `Terminal := Askterminal;`. Empty
   parentheses on a call are not legal Ada, but Arcturus accepted them.
2. `C: Board;` becomes `C: Board := (Others => (Others => 0));`. The program
   assumes the board starts out zeroed. Arcturus zeroed it, and C
   and Pascal zero globals. Ada doesn't. Without this fix, the GNAT build
   gives "No path found" on the 5x5 board from square 1 1, after 19 moves at
   `-O2` and after 3 at `-O0`.

The `with` is for `gnat/arcturus_io`, a small package that gives the
program the I/O that Arcturus provided without one. `Put` of an integer
prints no padding, and `Get` of a character returns the end of a line too,
as it did in Arcturus. That is why the program reads a `Dummy` after the
terminal letter.

GNAT also warns that `Askterminal` can reach its end without a `return`. It
can't, because the loop never exits.

**C** (`c/`). `k.c`, `thesis_knights.c` and `adamacs` are the 1984 files,
unchanged. `runtime.c` does the job of Arcturus and its loader: it provides
`putchr`, `putstr`, `putint`, `new_line`, `getchr` and `getint`, runs the
package's `main()` (renamed `k_init`), and then calls `knights()`. The
Makefile builds the K&R C with `-std=gnu89`. `k.c` always starts at square
1 1, because the two `getint` calls for the start square were commented out
in 1984. `knights_any` puts them back, on a copy, for testing. `arr.h` comes
from the Arcturus port.

**Pascal** (`pascal/`). `knights.pas` is unchanged. It is built with
`fpc -Miso`, because Free Pascal's default mode has 16-bit integers and the
program needs 32 (`minexits := 999999`).

**Arcturus port.** The 1984 Ada needs no changes. Older builds of the port
crashed when they read two blank lines in a row, and the Knight's Tour
leaves blank input behind it. The cause was `enter_list`, which saves each
command and was handed a null one for a blank line. This is fixed in
[ada-interpreter-1984 PR 4](https://github.com/DrStephenCW/ada-interpreter-1984/pull/4).

## Related

- [ada-interpreter-1984](https://github.com/DrStephenCW/ada-interpreter-1984):
  Arcturus 1.6-A itself, rebuilt and ported.
- [ada-parser-1981](https://github.com/DrStephenCW/ada-parser-1981): the 1981
  Lisp Ada parser that came before Arcturus.
