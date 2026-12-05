INCLUDE aoc/aoclib.f

(
  Approach for part 1

  The basic algorithm we will use is to sweep every position
  within the grid at every size to test whether it is the
  upper-left corner of a square. However, there are two clear
  optimisations we can make immediately:

  1. We have no need to check for squares of a given size if
     they will not fit in the remaining space near the right
     or lower edges.
  2. We only need to check locations where the upper-left
     corner contains a tree.

  Following this, we have two access patterns for the location
  of a tree: a grid of true/false addressed by coordinates, and
  a list of coordinates of trees to start from. The grid provides
  efficient lookup by position, and the list provides efficient
  iteration of starting points.

  However, we don't actually need to store coordinates. If the
  input file is loaded as a single array, we can simply store
  offsets into it instead. This saves on handling more stack
  values that absolutely necessary.

  For part 2, we need to handle rotation. The easiest thing to note
  here is that the maximum offset for a given side length is that
  side length minus one. The "top left" corner then needs to add
  this offset to the other three corners when computing their positions.
)

S" actuals/03.txt" OPEN-INPUT CONSTANT FILEID

(
  Parsing

  The input is a grid consisting of h lines of length w+1
  (to account for the newline character). This means that
  to calculate the total size of the array we need, we can
  safely just use the number of bytes in the file and accept
  some leftovers in the form of interstitial LFs.
)

\ Start by reading the whole grid into an array
FILEID FILE-SIZE ?IOR
CONSTANT SIZE
SIZE CARRAY INPUT
0 INPUT SIZE FILEID READ-FILE ?IOR DROP

: LINE-LENGTH ( c-addr u -- n )
  TUCK 10 -ROT CHAR-INDEX IF NIP THEN ;

0 INPUT SIZE LINE-LENGTH CONSTANT WIDTH
\ How much we need to advance by to get to the next line
\ 1+ for LFs.
WIDTH 1+ CONSTANT STRIDE
SIZE 1+ STRIDE / CONSTANT HEIGHT

\ Grid access utilities
: GRID ( x y -- c-addr ) STRIDE * + INPUT ;
CHAR # CONSTANT TREE
: TREE-AT? ( c-addr -- ? ) C@ TREE = ;
: TREE? ( x y -- ? ) GRID TREE-AT? ;
: XY> ( x y -- o ) STRIDE * + ;
: >XY ( o -- x y ) DUP STRIDE MOD SWAP STRIDE / ;

\ Now store the list of trees as offsets
SIZE ARRAY TREES
0 VARIABLE! #TREES

: ADD-TREE ( o -- )
  #TREES @ TREES !
  1 #TREES +! ;

\ Since we are storing offsets, we don't need any
\ special handling for the stride here: the LF is
\ never a tree.
[: SIZE 0 DO I INPUT TREE-AT? IF I ADD-TREE THEN LOOP ;]

\ How much space is there to the nearest right or bottom
\ edge?
: ROOM ( o -- n )
  >XY                  ( x y )
  HEIGHT SWAP -        ( x h-y )
  SWAP WIDTH SWAP -    ( h-y w-x )
  MIN ;                ( n )

\ Check o+dv, o+dw, o+dv+dw
: CORNERS? ( dv dw o -- ? )
  INPUT >R                    ( dv dw )   (R: a )
  OVER R@ + TREE-AT?          ( dv dw ? ) (R: a )
  OVER R@ + TREE-AT? AND      ( dv dw ? ) (R: a )
  -ROT + R> + TREE-AT? AND ;  ( ? )

\ v = (a, b) rotated a right angle becomes w = (-b, a)
: TURN> ( a b -- dw ) SWAP STRIDE * SWAP - ;

\ Square with side vector (a, b)?
: SQUARE? ( a b o -- ? )
  >R 2DUP        ( a b a b ) (R: o )
  XY>            ( a b dv )  (R: o )
  -ROT TURN>     ( dv dw )   (R: o )
  R> CORNERS? ;  ( ? )

\ Special case of SQUARE? with b=0
: OTHER-CORNERS? ( s o -- ? ) 0 SWAP SQUARE? ;

\ Now, we can solve part both parts: sweeping every tree in the
\ list of offsets by size and rotation
0 VARIABLE! #SQUARES1
0 VARIABLE! #SQUARES2

\ We need to avoid double counting for part 2
\ Fortunately, by limiting a>=1 b>=0, we avoid rotating
\ so much that we count a square twice. We also need to avoid
\ out-of-bounds access; to do this, note that
\ (x-b, y+a), (x+a, y+b), (x+a-b, y+a+b)
\ being in the grid requires b<=x, a<WIDTH-x, a<HEIGHT-y-b

: A-LIMIT ( b o -- n )
  >XY ROT +              ( x y+b )
  HEIGHT SWAP -          ( x h-y-b )
  SWAP WIDTH SWAP -      ( h-y-b w-x )
  MIN 1 MAX ;            ( n )

\ All of the squares at a position for part 1
: SQUARES1-FROM ( o -- )
  DUP ROOM ( o n )
  1 ?DO
    I OVER OTHER-CORNERS? IF 1 #SQUARES1 +! THEN
  LOOP DROP ;

\ All the squares from a position for part 2
: SQUARES2-FROM ( o -- )
  DUP >XY DROP 1+ 0 DO
    I OVER A-LIMIT 1 ?DO
      DUP I J ROT SQUARE? IF 1 #SQUARES2 +! THEN
    LOOP
  LOOP DROP ;

: SQUARES-FROM ( o -- )
  DUP SQUARES1-FROM SQUARES2-FROM ;

[: #TREES @ 0 ?DO I TREES @ SQUARES-FROM LOOP ;]

." PART 1: " #SQUARES1 ? CR
." PART 2: " #SQUARES2 ? CR
