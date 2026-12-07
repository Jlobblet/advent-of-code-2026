: OPEN-INPUT ( c-addr u -- fileid )
  2DUP R/O OPEN-FILE >R -ROT R> ?IO-ERROR ;

: ?IOR ( ior -- ) S" " ROT ?IO-ERROR ;

: SLURP ( fileid "buf" "len" -- )
  DUP FILE-SIZE ?IOR       ( fid size )
  DUP CARRAY               ( fid size )       \ parses "buf"
  HERE OVER -              ( fid size addr )  \ buf's body
  SWAP ROT READ-FILE ?IOR  ( u-read )
  CONSTANT ;                                  \ parses "len"

: SLURP-STRING ( fileid "name" -- ) ( name: -- addr u )
  DUP FILE-SIZE ?IOR         ( fid size )
  CREATE HERE 0 ,            ( fid size len-addr )  \ parses "name"
  OVER ALLOT                 ( fid size len-addr )
  DUP >R CELL + SWAP ROT     ( data size fid )      (R: len-addr )
  READ-FILE ?IOR R> !
  DOES> DUP CELL + SWAP @ ;

: READ-NEXT-CHAR ( fileid -- n true | false )
  HERE 1 ROT READ-FILE ?IOR
  IF HERE C@ T ELSE F THEN ;

\ Find the index of an item in an array, if present
: INDEX-OF ( addr u x -- index true | false )
  SWAP 0 ?DO                     ( addr x )
    OVER I                       ( addr x addr i )
    CELLS + @                    ( addr x v )
    OVER =                       ( addr x ? )
    IF 2DROP I UNLOOP T EXIT THEN
  LOOP 2DROP F ;

\ Remove the first n characters from the string
: /STRING ( a u n -- a+n u-n ) ROT OVER + -ROT - ;
\ Peek at the first character of the string
: PEEK ( a u -- a u c ) OVER C@ ;
\ Consume one char from the string
: CONSUME ( a u -- a+1 u-1 c ) PEEK >R 1 /STRING R> ;
\ Skip through the string until reaching char c
: SKIP-TO ( a u c -- a' u' )
  >R BEGIN DUP IF PEEK R@ <> ELSE F THEN WHILE 1 /STRING REPEAT R> DROP ;
\ Read a number from the string and skip past
: NUM ( a u -- a' u' n )
  0 -ROT >NUMBER ROT ;


\ Find the index of char c in a string, if present
: CHAR-INDEX ( c c-addr u -- n true | false )
  0 ?DO 2DUP I + C@ = IF 2DROP I UNLOOP T EXIT THEN LOOP 2DROP F ;

\ Swap the values at two addresses
: ADDR-SWAP ( addr-a addr-b )
  DUP @       ( addr-a addr-b val-b )
  ROT DUP @   ( addr-b val-b addr-a val-a )
  -ROT        ( addr-b val-a val-b addr-a )
  ! SWAP ! ;

\ Swap the values at two array offsets
: ARR-SWAP ( addr i j )
  ROT DUP -ROT        ( i addr j addr )
  SWAP CELLS +        ( i addr addr-j )
  -ROT SWAP CELLS +   ( addr-j addr-i )
  ADDR-SWAP ;

\ Positive modulo
: POSMOD ( x m -- r )
  TUCK MOD OVER + SWAP MOD ;

: MIN ( a b -- min ) 2DUP > IF SWAP THEN DROP ;
: MAX ( a b -- max ) 2DUP < IF SWAP THEN DROP ;

\ First cell in [lo, hi) >= x or hi if not found
: LOWER-BOUND ( lo hi x -- addr )
  >R                             ( lo hi ) (R: x )
  BEGIN 2DUP <> WHILE
    2DUP SWAP - CELL / 2/ CELLS  ( lo hi off )
    >R OVER R> +                 ( lo hi mid )
    DUP @ R@ < IF
      ROT DROP CELL + SWAP       ( mid lo )
    ELSE
      NIP                        ( lo mid )
    THEN
  REPEAT DROP R> DROP ;

\ We take the length of addr as a variable here so that it can
\ be updated if an insertion is performed. We'll assume that addr
\ has sufficient capacity to handle the insertion if needed.
: FIND-OR-INSERT ( x addr var -- )
  \ Stash length variable on the return stack
  DUP >R @ CELLS OVER +            ( x lo hi )           (R: var )
  \ Find the element or insertion point
  ROT >R TUCK R@ LOWER-BOUND       ( hi p )              (R: var x )
  \ Test for membership
  2DUP <> IF DUP @ R@ = ELSE F THEN
  IF 2DROP R> R> 2DROP EXIT THEN   \ already present
  TUCK -                           ( p bytes-to-shift )
  >R DUP DUP CELL + R> MOVE        ( p )
  R> SWAP !
  1 R> +! ;
