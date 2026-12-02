INCLUDE aoc/aoclib.f

S" actuals/02.txt" OPEN-INPUT CONSTANT FILEID

: CHAR-TO-POS ( roygbv -- n true | false )
  S" roygbv" CHAR-INDEX ;

: READ-NEXT-CHAR ( -- n true | false )
  HERE @ 1 FILEID READ-FILE ?IOR
  IF HERE @ C@ CHAR-TO-POS ELSE F THEN ;

0 VARIABLE! TRAVELED

\ For part 2, need to record the initial r/0 here too
1 VARIABLE! LEN
6 ARRAY CNTS
1 0 CNTS !
[: 6 1 DO 0 I CNTS ! LOOP ;]

: DIST ( cur next -- d )
  SWAP - 1- 6 POSMOD 1+ ;

[:
  0 FILEID FILE-REPOSITION ?IOR
  \ Start at the first red
  0                 ( start )
  BEGIN
    READ-NEXT-CHAR  ( cur next true | cur false )
  WHILE
    \ Store how many times we have seen this character
    \ and increment length
    DUP CNTS 1 SWAP +!
    1 LEN +!

    \ Count how far we traveled for part 1
    TUCK DIST TRAVELED +!
  REPEAT DROP
  ." PART 1: " TRAVELED ? CR

  (
    Now for part 2
    The furthest we can travel is when we make two adjacent
    destinations the same, giving us 6 distance. Therefore,
    we want to make those adjacent as much as possible. This
    then lets us decompose the problem into two parts: the
    runs of identical characters, and transitioning between them.

    Within each run, each additional character adds another 6
    distance. So, the total distance added will be 6 times the
    length of the input, less one for each unique input.

    Between runs, since we start on red, we want to order in
    rvbgyo - 054321. How much does each transition add to the
    total?

    The first non-r character takes us to the max of the present
    characters. However, if we think about the symmetry of the
    problem, what we gain in one step is paid for in another.

    Inductively:
    dist(0, offset_1)        = offset_1 - 0 mod 6 
                             = offset_1
    
    dist(offset_2, offset_1) = offset_2 - offset_1 mod 6

    However, offset_2 < offset_1 due to us ordering the list, so
    offset_2 - offset_1 is negative. This means the mod 6 can be
    rewritten
    dist(offset_2, offset_1) = offset_2 - offset_1 + 6

    Continuing with more cases, we get
    dist(offset_{k+1}, offset_k) = offset_{k+1} - offset_{k} + 6

    Expanding this, each step adds its offset and then removes the
    previous, starting from 0, adding 6 as it goes. So, the amount
    added for these transitions is 6 * number of steps + min offset.
    (Min offset, excluding 0, because we're sorting in descending order)
    The number of steps is one less than k, and k is one less than
    the number of unique elements, since we always start on r/0.
    So, the total added here is 6 * (no. unique elts - 2) + min offset.

    Adding the two parts together, the total is now:
    6 * (len input - no. unique elts) + 6 * (no unique elts. - 2) + min offset
    = 6 * len input - 12 + min offset
  )
  
  \ Calculate the min offset, excluding 0 (we start on r/0), including 6 (all r/0)
  6
  6 1 DO I CNTS @ 0> IF I MIN THEN LOOP

  \ do the rest
  LEN @ 6 *
  12 -
  +

  ." PART 2: " . CR
;]
