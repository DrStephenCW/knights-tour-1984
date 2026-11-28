#!/bin/sh
# compare.sh ARCTURUS GNAT C PASCAL
# Runs all four Knight's Tour programs on every board size from 4 to 8 and
# every starting square, and reports any square where their tours differ.
# Each argument is a command that reads the three answers on stdin.
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
total=0; same=0; found=0
for n in ${SIZES:-4 5 6 7 8}; do
  i=1; while [ $i -le $n ]; do
    j=1; while [ $j -le $n ]; do
      k=0
      for prog in "$@"; do
        k=$((k+1))
        printf 'd\n%s\n%s %s\n' $n $i $j | sh -c "$prog" 2>/dev/null |
          python3 "$here/board.py" $n > "$tmp/$k"
      done
      total=$((total+1))
      ok=1; k=2; while [ $k -le $# ]; do cmp -s "$tmp/1" "$tmp/$k" || ok=0; k=$((k+1)); done
      if [ $ok = 1 ]; then same=$((same+1)); else echo "DIFFER: ${n}x$n start $i $j"; fi
      grep -q '^Path found' "$tmp/1" && found=$((found+1))
      j=$((j+1)); done
    i=$((i+1)); done
done
echo "$same of $total runs agree; $found of $total found a full tour"
