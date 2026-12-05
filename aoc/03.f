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
HEIGHT WIDTH MIN CONSTANT MAX-SQUARE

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

: OTHER-CORNERS? ( s o -- ? )
  INPUT >R                    ( s )       (R: o )
  DUP STRIDE *                ( dx dy )   (R: o )
  OVER R@ + TREE-AT?          ( dx dy ? ) (R: o )
  OVER R@ + TREE-AT? AND      ( dx dy ? ) (R: o )
  -ROT + R> + TREE-AT? AND ;  ( ? )

\ Now, we can solve part 1: sweeping every tree in the
\ list of offsets by size
0 VARIABLE! #SQUARES
[:
  #TREES @ 0 ?DO
    MAX-SQUARE 1 ?DO
      J TREES @ ROOM I > IF
        I J TREES @ OTHER-CORNERS? IF 1 #SQUARES +! THEN
      THEN
    LOOP
  LOOP
;]

." PART 1: " #SQUARES ? CR
