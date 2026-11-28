# The laundries: Ada to C, and back into Arcturus

The Knight's Tour was the test program for a round trip that the thesis
calls the *export laundry* and the *import laundry*. You write Ada
interactively in Arcturus. The export laundry turns it into C. The C is
compiled. Then the import laundry loads the machine code back into the
running interpreter, so that the same Ada procedure runs at compiled speed.
Both halves are on the tapes. Only one of them was finished.

## The Ada-to-C translator: `cpp.c`

**Where it is.** `original/ada/_Bcpptest.c`. The real `cpp.c` is gone from
the tape. This file is a full copy of it under another name. Its RCS header
reads:

    $Header: /usr/ics/darpa/ada/RCS/cpp.v  Revision 1.1  82/12/12  21:21:44  tadman  Rel1-3E$

Revision 1.1 by tadman is just the check-in of Arcturus release 1.3E, when
the project put its sources under RCS. It does not mean Frank Tadman wrote it.

**Who wrote it.** Stephen Willson. The routine that makes up names for
anonymous types says so:

```c
char *gensym()          /* generate a unique symbol name with my */
                        /* initials in it; result is upper case so */
                        /* that it can't conflict with any Ada names */
{
        ...
        sprintf(symbol,"SHW%d",symcount++);
```

That is where `typedef int SHW0[9];` in `k.c` comes from. The hand-edited
copy even marks it: `/* cpp.c generated name */`.

**What it does.** `compiler(f, filename, wantmain)` walks the internal
form tree of a procedure, function or package and writes C to the file. It
starts with `#include "adamacs"`, a header of macros that "make Ada go down
easy" (`integer`, `mod`, `not`, an `IN()` range test, Ada string constants).
It has one `comp_...` routine for each kind of node: if, case, loops,
records, arrays, enumerations, packages, subprogram calls, attributes, and
so on (1,146 lines).

**Was it part of Arcturus?** Yes. A 1983 list of the Arcturus sources (mail
folder `arcturus`, message 46) files it with the loader:

    (the laundries: cpp.c, object.c)

**What happened to it.** The change log in `original/ada/changes` says:

    5)  Removed ADA-to-C translator.  Didn't work and confused people.
        [cpp.c]
    6)  Removed files, cpp.c and office.c, which were worthless and out-
        of-date.  [Makefile].

The same list adds `procedure export; calls export laundry` and a dump
routine that is the "First step at making export laundry. Don't use it yet.
(You can't anyway, it's not implemented.)" The Arcturus 1.6-A binary of
January 1984 has no trace of `cpp.c`. The parser notes (`man/prsr_nts.ms`)
say: "The function *xcpp* (cpp.c) is an attempt to generate C code from an
internal form tree. I think that it's obsolete (ask Steve Willson)."

The thesis draft (`tex-ch/over.tex`) puts it this way: "The export laundry
is not presently implemented. Various versions of it have been implemented,
tested, and then rejected as not being suitable for the task."

**What survives of its output.** `original/ada/lib/k.c` is the Knight's
Tour as `cpp.c` translated it, then "manually hacked around on occasion".
`original/thesis/C` is the thesis benchmark copy. It has the terminal, board
size and start square wired in (ColorScan 10, 6x6, square 1 1). The
translator itself was not rerun for this repo.

## The object loader: `object.c`, the import laundry

**It was built, and it shipped.** `original/ada/object.c` is revision 1.6
(30 November 1983), and it is linked into the Arcturus 1.6-A binary. That
binary has its RCS id and its messages ("Object file %s not found in load
pragma", "Package specification went away in load pragma").

Its history, from the RCS log:

| Rev | Date | Who | Change |
|---|---|---|---|
| 1.1 | 1982-12-12 | tadman | Initial revision (Arcturus release 1.3E) |
| 1.2 | 1982-12-20 | willson | Fixed data segment offsets (strings work). Added references to internal Arcturus identifiers |
| 1.3 | 1983-01-04 | willson | Links objects in the global environment as well as subroutines. Patches objects into the loaded code |
| 1.4.2.1 | 1983-03-10 | willson | Expanded loader tables |
| 1.5.5.1 | 1983-11-29 | snider | Minor changes in hookup |

**How you used it.** At the Arcturus prompt, `load("k");` called
`ada_load` in `paraux.c`, which calls `load_object("k")`. It needs two
files:

- `k.S`, an Ada package specification that says what the code provides.
  For the Knight's Tour that is `package k is procedure knights; end k;`
  (`original/ada/lib/k.s`).
- `k.O`, the compiled C, made by the `compile` script:

      cc -c $1.c
      ld -N -r $1.o -o $1.O

The loader reads the a.out header and mallocs room for text, data and bss.
It reads the code in and relocates it. It resolves each external symbol
against Arcturus. Calls like `putstr` and `putint` go to the interpreter's
own I/O routines, through a table of internal addresses. Then it binds each
procedure in the spec to its machine code, and runs the C `main()` once as
the package's initialization. That is why `k.c` starts with

```c
main() {}	/* Package initialization code goes in here. */
```

The thesis (`over.tex`) describes it: "The import laundry is a specialized
object code loader ... very similar to the *cfasl* loader in Franz Lisp.
(Both make use of code in the 4.2BSD tool *ld*.) The import laundry as
implemented does not support calls from compiled code to interpreted forms."

**What is left on the tape.** In `ada/lib` there are loadable sets for the
Knight's Tour (`k.c`, `k.o`, `k.s`) and for `colorshow` (`.c`, `.O`, `.S`).
When the tapes were extracted, names were folded to one case, so `k.o` and
`k.O` (and `k.s`, the assembler file, and `k.S`, the spec) could not both
survive. The `k.s` here is the Ada spec. The `k.o` is a VAX object. Its
header gives text 2,808, data 324 and bss 1,392 bytes.

`ada/_btest.c` on the tape (not copied here) is an earlier test
copy of the same loader.

**In the 2026 port.** The Linux port of Arcturus 1.6-A
([ada-interpreter-1984](https://github.com/DrStephenCW/ada-interpreter-1984))
replaces `object.c` with a stub (`compat/object.c`) that reports "loading
object files is not supported in this port". The loader relocates VAX a.out
files, and a modern Linux process can't run those. The `a.out.h` there is
an empty stand-in for the same reason. A modern import laundry would use
`dlopen`. Building one is possible future work.

## So what was missing?

The automatic step. The loader worked, and Arcturus could run the Knight's
Tour at machine speed with `load("k")`. But the C it loaded had to be fixed
by hand, because `cpp.c` "didn't work and confused people". The plan in the
thesis was to replace it with a two-part export laundry. One part would
check for constructs that only the interpreter allows. The other would put
the definitions in an order an Ada compiler accepts. That export laundry was
never written.
