// knights.js -- the two Knight's Tour algorithms from the 1981-84 tapes,
// transliterated from the Ada so a web page can run them one step at a time.
//
//   BruteForce  original/ada/t/orig_knights (and hknights): Stephen
//               Willson's Ada translation of an Applesoft Basic program.
//               It tries the eight moves in order and backs up when stuck.
//   Warnsdorff  original/ada/t/knights: Frank Tadman's rewrite, which always
//               moves to the square with the fewest onward moves.
//
// Both keep the variable names and arithmetic of the Ada so that each step
// here is one trip around the Ada program's main loop.

(function (root) {
  "use strict";

  // ---------------------------------------------------------------------
  // Brute force, as in orig_knights.
  //
  // a(p,1), a(p,2) are the column and row of move p; a(p,3) is which of the
  // eight moves b(1..8) it is trying.  c(col,row) holds the move number on
  // each square, 0 if empty.  Two things in the 1981 program are worth
  // knowing, and fix: true changes them:
  //   - The knight starts on a(0), always column 1, row 2 in 1981, but that
  //     square is never marked in c, so the tour may land on it again.
  //     (Here the start square can be chosen; it defaults to row 2, col 1.)
  //   - Success is "p = 64", the move count of an 8x8 board.  On a smaller
  //     board it can never succeed: it tries every path and then reports
  //     failure.
  // With fix: true, the start square is marked as move 1 and
  // success comes when every square is covered.
  function BruteForce(size, opts) {
    opts = opts || {};
    this.size = size;
    this.fix = !!opts.fix;
    var startRow = opts.row || 2, startCol = opts.col || 1;
    this.b = [null, [1, -2], [2, -1], [2, 1], [1, 2], [-1, 2], [-2, 1], [-2, -1], [-1, -2]];
    this.a = [];
    for (var i = 0; i <= 64; i++) this.a.push([0, 0, 0, 0]);
    this.c = [];
    for (var x = 0; x <= 8; x++) { this.c.push([0, 0, 0, 0, 0, 0, 0, 0, 0]); }
    // placedAt(col,row): the step on which the square got its current move,
    // for the page's age colouring.  Not part of the 1981 program.
    this.placedAt = [];
    for (var y = 0; y <= 8; y++) this.placedAt.push([0, 0, 0, 0, 0, 0, 0, 0, 0]);
    this.a[0][1] = startCol;
    this.a[0][2] = startRow;
    this.goal = this.fix ? size * size - 1 : 64;
    if (this.fix) this.c[startCol][startRow] = -1;   // marked, shown as move 1
    this.p = 1;
    this.iterations = 0;     // trips around the loop ("Working on number")
    this.placed = 0;         // moves made
    this.backtracks = 0;     // moves taken back
    this.deepest = 0;
    this.done = false;
    this.result = null;      // "found" or "failed"
    this.last = null;        // what the last step did, for the page
  }

  BruteForce.prototype.step = function () {
    if (this.done) return false;
    var a = this.a, b = this.b, c = this.c, p = this.p, size = this.size;
    this.iterations++;
    a[p][3] = a[p][3] + 1;
    if (a[p][3] < 9) {
      a[p][1] = a[p - 1][1] + b[a[p][3]][0];
      a[p][2] = a[p - 1][2] + b[a[p][3]][1];
      var col = a[p][1], row = a[p][2];
      if (row > size || col > size || col < 1 || row < 1 || c[col][row] !== 0) {
        this.last = { kind: "blocked", col: col, row: row, p: p };
      } else {
        c[col][row] = p;
        this.placedAt[col][row] = this.iterations;
        this.placed++;
        if (p > this.deepest) this.deepest = p;
        this.last = { kind: "move", col: col, row: row, p: p };
        if (p === this.goal) { this.done = true; this.result = "found"; return false; }
        this.p = p + 1;
      }
    } else {
      for (var x = 1; x <= 3; x++) a[p][x] = 0;
      p = p - 1;
      this.p = p;
      var bc = a[p][1], br = a[p][2];
      this.backtracks++;
      this.last = { kind: "back", col: bc, row: br, p: p };
      if (p === 0) { this.done = true; this.result = "failed"; return false; }
      c[bc][br] = 0;
    }
    return true;
  };

  // The board as rows of move numbers (row 1 first), 0 for empty.  In fix
  // mode the start square is move 1 and every move is numbered one higher.
  BruteForce.prototype.board = function () {
    var out = [];
    for (var r = 1; r <= this.size; r++) {
      var line = [];
      for (var col = 1; col <= this.size; col++) {
        var v = this.c[col][r];
        line.push(v === -1 ? 1 : (v && this.fix ? v + 1 : v));
      }
      out.push(line);
    }
    return out;
  };

  // How many steps ago each occupied square got its move (row 1 first),
  // or -1 for an empty square.  The start square in fix mode counts from 0.
  BruteForce.prototype.ages = function () {
    var out = [];
    for (var r = 1; r <= this.size; r++) {
      var line = [];
      for (var col = 1; col <= this.size; col++)
        line.push(this.c[col][r] ? this.iterations - this.placedAt[col][r] : -1);
      out.push(line);
    }
    return out;
  };

  // The search's odometer: for every square on the current path (the start
  // square too), how many of its eight jumps have been tried, counting the
  // one being tried now.  The jumps before that one are used up: every path
  // through them has failed.
  BruteForce.prototype.progress = function () {
    var out = [], top = this.done && this.result === "found" ? this.p : this.p - 1;
    for (var q = 0; q <= top && q < 64; q++) {
      var tried = q + 1 <= this.p ? this.a[q + 1][3] : 0;
      if (this.done && this.result === "found" && q === this.p) tried = 0;
      out.push({ col: this.a[q][1], row: this.a[q][2], tried: tried });
    }
    return out;
  };

  BruteForce.prototype.current = function () {
    var q = this.done && this.result === "found" ? this.p : this.p - 1;
    if (q < 0) return null;
    return { row: this.a[q][2], col: this.a[q][1] };
  };

  // ---------------------------------------------------------------------
  // Warnsdorff's rule, as in knights (the thesis version).
  //
  // From square (I, J) it lists the legal moves in the order B(1..8), counts
  // each one's onward moves ("exits"), and takes the first with the fewest.
  function Warnsdorff(size, row, col) {
    this.size = size;
    this.B = [null, [1, -2], [2, -1], [2, 1], [1, 2], [-1, 2], [-2, 1], [-2, -1], [-1, -2]];
    this.C = [];
    for (var i = 0; i <= 16; i++) { var r = []; for (var j = 0; j <= 16; j++) r.push(0); this.C.push(r); }
    this.I = row; this.J = col;
    this.C[row][col] = 1;
    this.M = 2;
    this.done = false;
    this.result = null;
    this.candidates = this.look();
  }

  Warnsdorff.prototype.free = function (i, j) {
    return !(i > this.size || i < 1 || j > this.size || j < 1 || this.C[i][j] !== 0);
  };

  // The squares the knight could go to next, each with its exit count.
  Warnsdorff.prototype.look = function () {
    var list = [];
    for (var p = 1; p <= 8; p++) {
      var ni = this.I + this.B[p][0], nj = this.J + this.B[p][1];
      if (!this.free(ni, nj)) continue;
      var exits = 0;
      for (var k = 1; k <= 8; k++)
        if (this.free(ni + this.B[k][0], nj + this.B[k][1])) exits++;
      list.push({ row: ni, col: nj, exits: exits });
    }
    var min = 0, minexits = 999999;
    for (var q = 0; q < list.length; q++)
      if (minexits > list[q].exits) { minexits = list[q].exits; min = q; }
    if (list.length) list[min].chosen = true;
    return list;
  };

  Warnsdorff.prototype.step = function () {
    if (this.done) return false;
    var cand = this.candidates;
    if (cand.length === 0) { this.done = true; this.result = "failed"; return false; }
    var pick = cand.filter(function (s) { return s.chosen; })[0];
    this.I = pick.row; this.J = pick.col;
    this.C[this.I][this.J] = this.M;
    if (this.M === this.size * this.size) {
      this.done = true; this.result = "found"; this.candidates = []; return false;
    }
    this.M++;
    this.candidates = this.look();
    return true;
  };

  Warnsdorff.prototype.board = function () {
    var out = [];
    for (var i = 1; i <= this.size; i++) out.push(this.C[i].slice(1, this.size + 1));
    return out;
  };

  Warnsdorff.prototype.current = function () { return { row: this.I, col: this.J }; };

  var api = { BruteForce: BruteForce, Warnsdorff: Warnsdorff };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else root.Knights = api;
})(this);
