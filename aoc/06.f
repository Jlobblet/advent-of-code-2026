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
VARIABLE HEAD
VARIABLE TAIL
: ENQUEUE ( n -- )  QUEUE TAIL @ CELLS + !  1 TAIL +! ;
: DEQUEUE ( -- n )  QUEUE HEAD @ CELLS + @  1 HEAD +! ;
: EMPTY?  ( -- f )  HEAD @ TAIL @ = ;
: ?ENQUEUE ( n -- )
  DUP QUEUED C@ IF DROP
  ELSE DUP QUEUED 1 SWAP C! ENQUEUE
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
[:
  MAX-ID @ 1+ 0 DO
    I ORD DUP 2 = SWAP 3 = OR IF I ?ENQUEUE THEN
  LOOP
  BEGIN EMPTY? INVERT WHILE
    DEQUEUE NEIGHBOURS 0 DO
      DUP I NEIGHBOUR ?ENQUEUE
    LOOP
    DROP
  REPEAT
;]

." PART 1: " QUEUE TAIL @ 1- CELLS + @ . CR

