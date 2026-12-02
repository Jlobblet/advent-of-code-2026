INCLUDE aoc/aoclib.f

S" actuals/02.txt" OPEN-INPUT CONSTANT FILEID
VARIABLE NEXT-CHAR
: READ-NEXT-CHAR ( -- n )
  NEXT-CHAR 1 FILEID READ-FILE ?IOR ;

: CHAR-TO-POS ( roygbv -- n true | false )
  S" roygbv" CHAR-INDEX ;

0 VARIABLE! TRAVELED

: DIST ( cur next -- d )
  SWAP - 1- 6 POSMOD 1+ ;

: PART-1
  0 FILEID FILE-REPOSITION ?IOR
  \ Start at the first red
  0                                 ( start )
  BEGIN
    READ-NEXT-CHAR 0= IF EXIT THEN
    NEXT-CHAR @ CHAR-TO-POS         ( cur next true | cur false )
  WHILE
    TUCK DIST TRAVELED +!
  REPEAT
  TRAVELED ?
  ;
