INCLUDE aoc/aoclib.f

S" actuals/01.txt" OPEN-INPUT CONSTANT FILEID

\ Parsing set-up
\ --------------

80 CONSTANT LINE-MAX
CREATE LINE-BUF LINE-MAX ALLOT

: NEXT-LINE ( -- c-addr u true | false )
  FILEID LINE-BUF LINE-MAX ROT READ-LINE ?IOR   ( u2 flag )
  IF LINE-BUF SWAP T ELSE DROP F THEN ;

: LINE>NUMBER ( c-addr u -- n )
  2DUP NUMBER? IF NIP NIP EXIT THEN
  ." Not a number: " TYPE CR ABORT ;

\ Logic set-up
\ ------------

\ Max number of numbers is one 1-digit number per line
\ So, half of the file would be LFs
FILEID FILE-SIZE ?IOR 2/
\ Save this capacity to a constant and create arrays for numbers seen so far and their counts
CONSTANT ARR-CAP
0 VARIABLE! ARR-LEN
ARR-CAP ARRAY VALS
ARR-CAP ARRAY CNTS
0 VALS CONSTANT VALS0
0 CNTS CONSTANT CNTS0

\ Add a number to the end of the array
: APPEND-NUMBER ( n -- )
  ARR-LEN @ VALS !
  1 ARR-LEN @ CNTS !
  1 ARR-LEN +! ;

\ Increment the count of the number at an index
: INCREMENT-COUNT ( i -- )
  CNTS 1 SWAP +! ;

\ Swap a number upwards in the array until it is first
\ or the next item would exceed its count
: SHIFT-UPWARDS ( i -- )
  BEGIN
    \ Stop when we reach 0
    DUP 0= IF DROP EXIT THEN
    DUP 1-                       ( i i-1 )
    2DUP CNTS @ SWAP CNTS @ SWAP ( i i-1 c_i c_{i-1} )
    \ Stop if the next number is more common
    < IF 2DROP EXIT THEN
    \ Swap both the values and the counts
    2DUP VALS0 -ROT ARR-SWAP          ( i i-1 )
    TUCK CNTS0 -ROT ARR-SWAP          ( i-1 )
  AGAIN
  ;

\ Handle the next number read: find if it is in the array already,
\ increment and shift upwards if yes, or append if no
: PROCESS-NUMBER ( n -- )
  DUP VALS0 ARR-LEN @ ROT INDEX-OF   ( n index true | n false )
  IF NIP DUP INCREMENT-COUNT SHIFT-UPWARDS
  ELSE APPEND-NUMBER THEN ;

\ Solutions
\ ---------

\ Now we can write the main loop:
\ 1. Parse a number from the stream until EOF
\ 2. Process the number
\ Finally, we then take the first three items and multiply them
[:
  BEGIN NEXT-LINE WHILE
    DUP IF LINE>NUMBER PROCESS-NUMBER ELSE 2DROP THEN
  REPEAT
;]

0 VALS @
1 VALS @
2 VALS @
* * ." PART 1: " . CR

ARR-LEN @ 1 - VALS @
ARR-LEN @ 2 - VALS @
ARR-LEN @ 3 - VALS @
* * ." PART 2: " . CR
