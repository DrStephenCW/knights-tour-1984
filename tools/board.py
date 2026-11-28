#!/usr/bin/env python3
"""board.py SIZE < run-output

Turns a Knight's Tour run made with the VT100 terminal setting into a
plain board.  The 1984 programs draw the tour by moving the cursor
(ESC [ row ; col H) to a square and printing the move number there.
Squares are 2 rows by 3 columns apart on boards smaller than 10, and
1 row by 4 columns apart otherwise (procedure Movetosquare).  Prints the
board, then "Path found" or "No path found"."""
import re, sys

size = int(sys.argv[1])
text = sys.stdin.read()
board, row, col, result = {}, 0, 0, "?"
for t in re.finditer(r"\x1b\[(\d+);(\d+)H|\x1b\[[0-9;]*[A-Za-z]|\x1b#\d"
                     r"|(No path found|Path found)|(\d+)", text):
    if t.group(1):
        row, col = int(t.group(1)), int(t.group(2))
    elif t.group(3):
        result = t.group(3)
    elif t.group(4) and row < 20:
        sq = (row // 2, col // 3) if size < 10 else (row, col // 4)
        board[sq] = int(t.group(4))
for i in range(1, size + 1):
    print(" ".join("%3s" % board.get((i, j), ".") for j in range(1, size + 1)))
print(result)
