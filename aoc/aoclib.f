: OPEN-INPUT ( c-addr u -- fileid )
  2DUP R/O OPEN-FILE >R -ROT R> ?IO-ERROR ;

: ?IOR ( ior -- ) S" " ROT ?IO-ERROR ;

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
