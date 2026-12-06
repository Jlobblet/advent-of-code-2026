INCLUDE aoc/aoclib.f

(
  Day 4

  For repeating barcodes, observe that we can view
  the barcode as a two-dimensional array by cutting
  it into rows. Then, a program is valid if all of
  the columns of the array match.

  For example, with rgbrgbrgbr:
  rgb
  rgb
  rgb
  r

  so we can use rgb as the instruction.
  Similarly:

  ?r
  v

  and
  o??v?
  ??y

  both work.

  Now, how do we check a barcode with a given number of
  columns for validity?

  Note that stepping down a row is increasing position in
  the flattened array by the number of columns. As a result,
  the algorithm looks like this:
  1. Consider numbers of columns starting from 1 and ending
     at input length.
  2. For a number of columns, check initial position from 0
     to number of columns minus one.
  3. For each initial position, step through the rest of the
     string by the number of columns to check for agreement.

   The naïve way to check for agreement (every element equals
   the first element) doesn't work here, as we have the ?
   wildcards. Instead, we will mark off each colour that appears
   in a bitmask and then check that the number of set bits
   at the end is < 2. (< 2 to account for all ?s.)

   For part 2, we simply use the whole file, ignoring newlines.
   The same general strategy works. We can also show off some
   Forth tricks here by redefining our BUF and BARCODE-LENGTH
   words to have two modes: part 1 and part 2. As we read in
   each word for part 1, we will append it to the part 2 buffer.
   Then, for solving part 2, we will swap a global flag to make
   all of our existing words use the part 2 buffer and length
   with no redefinitions needed.

)

S" examples/04.txt" OPEN-INPUT CONSTANT FILEID

32 CONSTANT LINE-LENGTH-1
0 VARIABLE! BARCODE-LENGTH-1
LINE-LENGTH-1 CARRAY BUF-1

FILEID FILE-SIZE ?IOR CONSTANT LINE-LENGTH-2
0 VARIABLE! BARCODE-LENGTH-2
LINE-LENGTH-2 CARRAY BUF-2

1 VARIABLE! PART
: PART1 1 PART ! ;
: PART2 2 PART ! ;

: BUF PART @ 1 = IF BUF-1 ELSE BUF-2 THEN ;
: BARCODE-LENGTH PART @ 1 = IF BARCODE-LENGTH-1 ELSE BARCODE-LENGTH-2 THEN ;

: MASK ( c -- mask )
   S" roygbv" CHAR-INDEX
   IF 1 SWAP LSHIFT ELSE 0 THEN ;

\ Check that every nth character in buf, starting from i
\ matches or is a wildcard
: CHECK-COL ( n i -- ? )
   0                                    ( n i acc )
   BEGIN OVER BARCODE-LENGTH @ < WHILE
      OVER BUF C@ MASK OR               ( n i acc' )
      >R OVER + R>                      ( n i' acc' )
   REPEAT NIP NIP POPCNT 2 < ;

\ Check that every starting position from 0 to n-1 inclusive
\ passes CHECK-COL
: CHECK-COL-LEN ( n -- ? )
   DUP 0 DO
      DUP I CHECK-COL 0= IF DROP UNLOOP F EXIT THEN
   LOOP DROP T ;

: SMALLEST ( -- n ) 1 BEGIN DUP CHECK-COL-LEN 0= WHILE 1+ REPEAT ;

0 VARIABLE! TOTAL

[: 
BEGIN 0 BUF LINE-LENGTH FILEID READ-LINE ?IOR WHILE
   BARCODE-LENGTH !
   \ Copy into the part 2 buffer
   0 BUF-1 BARCODE-LENGTH-2 @ BUF-2 BARCODE-LENGTH @ CMOVE
   \ and increment the length of the part 2 buffer
   BARCODE-LENGTH @ BARCODE-LENGTH-2 +!
   SMALLEST TOTAL +!
REPEAT DROP
;]

." PART 1: " TOTAL ? CR 
PART2 ." PART 2: " SMALLEST . CR
