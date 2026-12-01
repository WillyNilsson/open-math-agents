# Sam Loyd, “Spelling bee”: minimum turns in the cell-centre model

## Result and scope

For the triangular array of 45 cell centres on page 286 of Sam Loyd's 1914
*Cyclopedia of 5000 Puzzles, Tricks, and Conundrums*, the minimum is **nine
turns**, under either of these precise conventions:

1. Travel between adjacent cell centres in the six directions of the triangular
   lattice, starting at any centre in the bottom row and finishing at the apex.
2. Travel in arbitrary straight segments, with every turning point a cell
   centre, starting at any bottom-row centre and finishing at the apex.

In both cases the result holds whether revisiting centres is permitted or
forbidden. The nine-turn construction visits every centre exactly once. The
lower bounds permit revisits.

The first convention has an elementary proof below. The second has a small,
fully reproducible exhaustive check after an elementary geometric reduction.
This does not settle a convention in which merely touching a hexagonal cell
counts as visiting it, turns can occur at arbitrary points of cells, or the bee
may leave the array. Historical novelty has not been established.

## Coordinates and construction

Let

    T_n = {(x,y) in Z^2 : x>=0, y>=0, x+y<=n-1}.

Use n=9. The apex is (0,0); the bottom row has x+y=8. To draw an equilateral
triangle, use screen coordinates proportional to ((x-y)/2, sqrt(3)(x+y)/2).
Adjacent centres differ by one of ±(1,0), ±(0,1), ±(1,-1).

The ten straight segments are specified by these eleven endpoints, in order:

    (0,8), (0,1), (6,1), (2,5), (2,3), (3,3),
    (4,2), (1,2), (1,7), (8,0), (0,0).

Their lengths in adjacent steps are **7,6,4,2,1,1,3,5,7,8**, totaling **44**.
The expanded route visits 45 distinct centres.
The verifier checks distinctness and complete coverage, rather than relying
on the length count alone. The direction changes at all nine internal
endpoints, so there are nine turns.

`hamiltonian-9-best.json` also contains the fully expanded route.

## Elementary lower bound for the six lattice directions

### Lemma 1: covering T_n requires at least n straight lines

This holds even for arbitrary line directions. Induct on n. The bottom row
contains n collinear points. If at most n-1 lines covered T_n, one of those
lines would have to be the bottom-row line, because every other line meets
it at at most one point. Removing that line and row would leave T_(n-1)
covered by at most n-2 lines, contradicting induction. The n=1 case is
immediate.

Consequently, a route with at most eight turns must have exactly nine
segments on nine distinct supporting lines.

### Lemma 2: classify all minimum covers by lattice-direction lines

Every cover of T_n by exactly n lines in the three lattice directions has the
following form, for nonnegative integers a,b,c with a+b+c=n:

    A: x=0,1,...,a-1;
    B: y=0,1,...,b-1;
    C: x+y=a+b,a+b+1,...,n-1.

Proof by induction. If x=0 is selected, remove it and shift the remaining
T_(n-1) one unit in x; Lemma 1 makes the remaining cover minimum and the
inductive form gives the stated form. The case where y=0 is selected is
symmetric. If neither is selected, covering the apex requires x+y=0. For
each k=1,...,n-1, the points (k,0) and (0,k) require either the one line
x+y=k, or both lines x=k and y=k. There are only n-1 lines left, so all
x+y=k must be selected. This is the case a=b=0,c=n.

### Lemma 3: a minimum-segment route must cycle through the three families

In the cover above, each A-line x=i has uniquely covered points

    (i,y), b<=y<=a+b-i-1.

These points lie strictly between all its intersections with B-lines and
all its intersections with C-lines. Thus an internal segment supported by
an A-line must connect a B-line to a C-line: connecting two B-lines or two
C-lines would miss its uniquely covered points. Similarly, an internal
B-segment must connect A to C, and an internal C-segment must connect A to B.
Consecutive segments cannot use two different lines of the same family,
because those lines are parallel and do not meet.
This remains true when a line has just one uniquely covered point. If one
family is empty, the same observation already rules out such a chain.

The sequence of segment families must therefore repeat ABC or ACB, with a
possible cyclic shift. A nine-segment route uses each family exactly three
times; hence a=b=c=3. Its lines are x=0,1,2; y=0,1,2; and x+y=6,7,8.

### Endpoint contradiction

The apex lies on A_0 and B_0. Suppose the last segment uses A_0 (the other
case is symmetric). Its uniquely covered points are (0,3),(0,4),(0,5).
To reach them before ending at (0,0), its previous segment must be from
family C. The nine segment families must then be

    B,C,A,B,C,A,B,C,A.

But a first segment on B_j starts on the bottom row at (8-j,j), while its
next segment in family C meets B_j at x>=6-j. The uniquely covered points
of B_j have 3<=x<=5-j. They lie strictly beyond that whole first segment,
so this route cannot cover them. Contradiction.

Thus eight turns are impossible; the construction proves nine are optimal.

## Arbitrary directions, with turns at centres

`arbitrary_angle_search.py` uses only Python's standard library. It checks
the following finite reduction independently of the optimization software:

1. Lemma 1 means an eight-turn route must use exactly nine distinct lines.
2. The boundary of T_n has 3n-3 points. A line that is not one of its three
   boundary lines contains at most two boundary points. For n>3,
   3n-3>2n, so every n-line cover contains a boundary line.
3. Remove such a line and recurse. After six removals, what remains is a
   translated T_3. The removed lines are determined by three nonnegative
   counts a+b+c=6, giving 28 possible residual triangles.
4. Any nonzero segment whose endpoints are centres lies on a line through
   two of the original 45 centres. There are 459 distinct such lines.
5. For each of the 28 residual triangles, enumerate all triples of these
   lines covering its six points. Together with the six removed lines,
   these give **1,037 distinct nine-line covers** of the whole board.
6. For each cover, enumerate possible segment orders backward from the
   apex. Consecutive lines must meet at a board centre. The portion of each
   line used by the route must include all points that no other selected
   line covers. At a complete path, explicitly check full coverage and a
   bottom-row starting centre.

The complete search explores **37,995 states** and finds **zero** routes
with eight turns. It permits revisits and crossings; consequently its
negative result also applies to the visit-once version.

Run:

    python3 arbitrary_angle_search.py

Expected final output (excluding runtime):

    points 45 lines 459
    ...
    RESULT {"covers_examined":1037,"found":0,"nodes":37995,...}

Duplicate residual intersection masks can safely be excluded in step 5:
two lines covering the same residual points would make one redundant, so
the residual triangle would have a two-line cover, contrary to Lemma 1.
Lines meeting the residual triangle in a single point are included.

## Independent audit

A separate agent (the coordinating GPT-6 Astra Pro agent) wrote
`independent_verify.py` from scratch, using a point-first residual cover
enumeration and forward path search rather than the original mask-triple
enumeration and backward search. It independently obtained the same 1,037
covers, explored 223,837 forward search states, and found zero eight-turn
routes. Its separate witness check also confirmed all 45 centres and nine
turns. Results are saved in `independent-verification-result.json`.

## Solver discovery, separate from verification

The witness was first found by OR-Tools CP-SAT 9.15.6755, using a directed
Hamiltonian-circuit encoding with a dummy endpoint node and an objective
counting direction changes. It reported optimum nine in about 0.16 seconds.
That solver result is only discovery evidence: the elementary proof,
explicit route verifier, and reduced exhaustive check provide independently
checkable support.

## Sources and attribution

- Original public-domain page scan:
  https://www.mathpuzzle.com/loyd/cop286-287.jpg
- Donald Knuth's Loyd index:
  https://cs.stanford.edu/~knuth/loyd-cyc.txt
- A separate modern primary reference on covering triangular grids:
  https://cs.du.edu/~paulhorn/pap/grid.pdf

This result and its computational checks were developed by GPT-6 Astra Pro
AI agents (the coordinating root agent and the bee_solver research agent),
directed by Willy. Neither human authorship of the mathematical work nor
priority over existing unpublished or published solutions is asserted.
