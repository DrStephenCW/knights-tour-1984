// node web/test.js [path to gnat/knights]
// Checks knights.js against the 1984 programs.
//  1. Brute force, 1981 mode: the number of trips around the loop on 4x4
//     and 5x5 must equal the "Working on number" updates that the original
//     hknights printed under Arcturus 1.6-A (47,448 and 32,049,396), and
//     both must fail.
//  2. Warnsdorff: on every board from 4x4 to 8x8 and every start square,
//     the board must match the GNAT build of the thesis Ada, if given.
"use strict";
const K = require("./knights.js");
const { execFileSync } = require("child_process");
let bad = 0;

for (const [n, want] of [[4, 47448], [5, 32049396]]) {
  const bf = new K.BruteForce(n);
  while (bf.step()) {}
  const ok = bf.iterations === want && bf.result === "failed";
  console.log(`brute force ${n}x${n}: ${bf.iterations} trips, ${bf.result}` + (ok ? "" : `  WANT ${want}, failed`));
  if (!ok) bad++;
}

const gnat = process.argv[2];
if (gnat) {
  let runs = 0;
  for (let n = 4; n <= 8; n++)
    for (let i = 1; i <= n; i++)
      for (let j = 1; j <= n; j++) {
        const w = new K.Warnsdorff(n, i, j);
        while (w.step()) {}
        const out = execFileSync(gnat, { input: `d\n${n}\n${i} ${j}\n` }).toString();
        const native = {};
        let row = 0, col = 0;
        for (const t of out.matchAll(/\x1b\[(\d+);(\d+)H|\x1b\[[0-9;]*[A-Za-z]|\x1b#\d|(\d+)/g)) {
          if (t[1]) { row = +t[1]; col = +t[2]; }
          else if (t[3] && row < 20) native[(row / 2) + "," + (col / 3)] = +t[3];
        }
        const b = w.board();
        let same = /Path found/.test(out) === (w.result === "found");
        for (let r = 1; r <= n; r++) for (let c = 1; c <= n; c++)
          if ((native[r + "," + c] || 0) !== b[r - 1][c - 1]) same = false;
        runs++;
        if (!same) { bad++; console.log(`Warnsdorff differs: ${n}x${n} from ${i} ${j}`); }
      }
  console.log(`Warnsdorff: ${runs} runs checked against ${gnat}`);
}

// Fix mode should find a tour on 5x5 from a corner.
const f = new K.BruteForce(5, { fix: true, row: 1, col: 1 });
while (f.step()) {}
console.log(`brute force fixed 5x5 from 1 1: ${f.result} after ${f.iterations} trips`);
if (f.result !== "found") bad++;
process.exit(bad ? 1 : 0);
