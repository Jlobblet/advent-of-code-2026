(
  Day 6

  We have a grid and need to find the centre. Unfortunately,
  we only receive adjacency information with which to find it.
  What can we do?

  Two observations:
  1. Each node's order depends on its location in the grid:
     corners have order 2, edges order 3, and interior cells
     order 4.
  2. We can use a BFS approach, starting from the edges and
     working inwards, where each step enqueues each neighbour
     which hasn't yet been enqueued. Since the input is a dense
     square grid, when the BFS finishes, the final position
     must be the innermost node, our answer.

  To make this work, we will need to store an lookup of node id
  to order and neighbours. The order will be used to locate the
  starting point, and the neighbours will be enqueued when visited.

  We also need to handle the queue itself. This is easy enough:
  we allocate a block of memory and move the head and tail forwards
  along with each dequeue and enqueue operation, respectively. The
  queue is empty when the head and tail are the same.
)

INCLUDE aoc/aoclib.f
S" actuals/06.txt" OPEN-INPUT
DUP SLURP-STRING INPUT
CLOSE-FILE ?IOR

2048 CONSTANT MAX-NODES
MAX-NODES CARRAY QUEUED

CREATE QUEUE  MAX-NODES CELLS ALLOT
0 VARIABLE! HEAD
0 VARIABLE! TAIL
: ENQUEUE ( n -- )  QUEUE TAIL @ CELLS + !  1 TAIL +! ;
: DEQUEUE ( -- n )  QUEUE HEAD @ CELLS + @  1 HEAD +! ;
: EMPTY?  ( -- f )  HEAD @ TAIL @ = ;
: ?ENQUEUE ( n -- ? )
  DUP QUEUED C@ IF DROP F
  ELSE DUP QUEUED 1 SWAP C! ENQUEUE T
  THEN ;

\ We should only enqueue unique items so hide for safety
HIDE ENQUEUE

4 CONSTANT MAX-ORD              \ square grid
MAX-ORD 1+ CONSTANT VALUE-SIZE  \ order and neighbours
0 VARIABLE! MAX-ID
MAX-NODES VALUE-SIZE * ARRAY EDGES
: NODE ( id -- addr )         VALUE-SIZE * EDGES ;
: ORD ( id -- n )             NODE @ ;
: NEIGHBOURS ( id -- addr n ) NODE DUP CELL + SWAP @ ;
: NEIGHBOUR ( addr n -- id )  CELLS + @ ;
: +NEIGHBOUR ( id_n id -- )
  NODE ( id_n addr )
  DUP 1 SWAP +! ( id_n addr )
  \ guard against a fifth neighbour
  DUP @ DUP MAX-ORD > IF ABORT THEN
  CELLS + ! ;
: +EDGE ( a b -- )
  2DUP MAX MAX-ID @ MAX MAX-ID !
  2DUP +NEIGHBOUR SWAP +NEIGHBOUR ;

\ Parsing
: PARSE-LINE ( a u -- a' u' )
  NUM >R CONSUME [CHAR] - <> IF ABORT THEN
  BEGIN
    NUM R@ +EDGE
    CONSUME
    DUP [CHAR] , <> OVER 0XA <> AND IF ABORT THEN
  0XA = UNTIL R> DROP ;

[: INPUT BEGIN DUP WHILE PARSE-LINE REPEAT 2DROP ;]

\ BFS time
: BFS ( -- )
  BEGIN EMPTY? INVERT WHILE
    DEQUEUE NEIGHBOURS 0 DO
      DUP I NEIGHBOUR ?ENQUEUE DROP
    LOOP
    DROP
  REPEAT ;

\ Populate the starting positions
[:
  MAX-ID @ 1+ 0 DO
    I ORD DUP 2 = SWAP 3 = OR IF I ?ENQUEUE DROP THEN
  LOOP
;]
BFS

." PART 1: " QUEUE TAIL @ 1- CELLS + @ . CR

(
  Part 2

  We have to place nodes at specific positions:
  
  - 1 at 47,30
  - 2 at 29,59
  - 3 at 56,35

  and then locate node 2026. The grid may need rotating,
  flipping. or translating. The best way to do this is to
  calculate the 1->2 vector in the grid and compare it to
  the reference 1->2 vector, which is -18,29. We only need
  one vector because 1->2 has distinct sizes for its two
  components; if they are not oriented correctly, the grid
  is not oriented correctly, either.

  This means we will need to establish a coordinate system
  to start from. How do we pick a basis? We have a few reference
  points we can use, but the easiest are the corners, since they
  are at known positions. Picking one corner arbitrarily and
  calling it A, and an adjacent corner B, we can establish the
  A->B direction as the x axis and the perpendicular as the y axis,
  with A as the origin 0,0. Since B is in the x direction by
  choice, we know its position is (n-1,0), where n is the side
  length of the grid (sqrt number of nodes). Finally, distance
  in the grid is L1 norm, so |dx|+|dy|.

  This means that we can express distance from A as dA = x+y and
  distance from be as dB = (n-1-x)+y. Rearranging, we get:

  x = dA-y

  y = dB-(n-1-x)
    = dB-n+1+x

  x  = dA-(dB-n+1+x)
     = dA-dB+n-1-x
  2x = dA-dB+n-2

  x = (dA-dB+n-1) / 2

  y = dA-x
    = dA - (dA-dB+n-1) / 2
  y = (dA+dB-n+1) / 2

  We can run BFS from A to calculate the first set of dA values
  for every node in the grid, select a node with dA = n - 1 and
  ord = 2 as point B, and re-run BFS from B to calculate dB for
  all values. Then, we can locate nodes 1 and 2 and transform
  their dA and dB values to coordinates in xy using the above
  formulae.

  That just leaves orientation. We can simply calculate the
  vector 1->2 and inspect its components.

  We know that the x direction should have magnitude 18. If it is
  not, we swap the axes. Now that the axes are the right way around,
  we can inspect and fix the signs, flipping them as needed to match
  the target vector. These three binary outcomes are how the eight
  degrees of freedom are reconstructed.

  Finally, with these corrections ready to go, we can calculate
  the vector 1->2026, apply the corrections, and then add the
  position of node 1 to the result to translate back to the problem's
  global coordinate system.

  Implementation of this algorithm is, mercifully, not too hard now.
  We just need to modify our BFS to keep track of distances in an
  index dictionary (array) and then convert the swap and sign
  corrections into data (e.g. T/F, and +-1 factors for each,
  respectively).
)

MAX-NODES CARRAY dAs
MAX-NODES CARRAY dBs
0 dAs MAX-NODES ERASE
0 dBs MAX-NODES ERASE

T VARIABLE! dAs?
: DIST ( n -- addr ) dAs? @ IF dAs ELSE dBs THEN ;
: RESET ( -- ) 0 HEAD ! 0 TAIL !
  0 QUEUED MAX-NODES ERASE ;

: BFS ( -- )
  BEGIN EMPTY? INVERT WHILE
    DEQUEUE DUP DIST C@ 1+ SWAP      ( d' id )
    NEIGHBOURS 0 DO                  ( d' addr )
      DUP I NEIGHBOUR DUP ?ENQUEUE   ( d' addr m f )
      IF >R OVER R> DIST C! ELSE DROP THEN
    LOOP
    2DROP
  REPEAT ;

\ Fill dAs and dBs
VARIABLE A VARIABLE B VARIABLE FAR
[: MAX-NODES 0 DO I ORD 2 = IF I A ! UNLOOP EXIT THEN LOOP ;]
RESET A @ ?ENQUEUE DROP
BFS
QUEUE TAIL @ 1- CELLS + @ FAR !  \ opposite corner, queued last
F dAs? ! RESET
[:
  MAX-NODES 0 DO
    I ORD 2 =
    I A @ <> AND
    I FAR @ <> AND
    IF I B ! UNLOOP EXIT THEN
  LOOP
;]
B @ ?ENQUEUE DROP
BFS

B @ dAs C@ 1+ CONSTANT n

: dAdB->xy ( dA dB -- x y )
  2DUP - n 1- + 2/    ( dA dB x )
  -ROT + n 1- - 2/ ;  ( x y )

: id->dAdB ( id -- dA dB ) DUP dAs C@ SWAP dBs C@ ;
: id->xy ( id -- x y ) id->dAdB dAdB->xy ;
: V- ( x1 y1 x2 y2 -- x2-x1 y2-y1 ) ROT - >R SWAP - R> ;
: V+ ( x1 y1 x2 y2 -- x1+x2 y1+y2 ) ROT + >R + R> ;

: REF1 47 30 ;
: REF2 29 59 ;
: REF1->2 REF1 REF2 V- ;

\ Now we can figure out the corrections that needs to be made
1 id->xy 2 id->xy V-  ( ux uy )
OVER ABS REF1->2 DROP ABS <> CONSTANT SWAP?
: AXES ( dx dy -- dx' dy' ) SWAP? IF SWAP THEN ;
AXES
REF1->2 ROT / -ROT SWAP / ( sy sx )
CONSTANT SX CONSTANT SY
: ORIENT ( dx dy -- dx' dy' ) AXES SY * SWAP SX * SWAP ;
: TRANSLATE ( dx dy -- x y ) REF1 V+ ;

\ Now apply them to the 1->2026 vector
1 id->xy 2026 id->xy V-
ORIENT TRANSLATE SWAP  \ print x before y
." PART 2: " . ." ," . CR
