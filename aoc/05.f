(
  Day 5

  Parsing time.

  First, we'll define a set of Forth words for the generic 
  versions of different buttons on the microwave. Then, we
  can write some code to parse all of the buttons on the
  microwave into an array of word instructions.

  For part 1, we need to find every distinct number we can
  find with up to three button presses. This is done easily
  enough by keeping a sorted list of the numbers we have seen
  so far, starting it at zero, and then iterating through the
  list, pressing each button in the button list, and inserting
  if not found yet. Finally, we add up all the inputs for the
  part 1 answer.

  To avoid clobbering the current state as we determine the next,
  we will need to insert the new display values into a copy of
  the list and then copying it into the current state between
  plies.

  I suspect part 2 might involve increasing the limit.
)

INCLUDE aoc/aoclib.f
S" actuals/05.txt" OPEN-INPUT
DUP SLURP-STRING INPUT
CLOSE-FILE ?IOR

\ Buffers for the numbers parsed
1024 1024 * CONSTANT MAX-DISPLAYS
MAX-DISPLAYS ARRAY CURR-DISPLAYS
MAX-DISPLAYS ARRAY NEXT-DISPLAYS
0 VARIABLE! #CURR
0 VARIABLE! #NEXT
0 CURR-DISPLAYS MAX-DISPLAYS CELLS ERASE
0 NEXT-DISPLAYS MAX-DISPLAYS CELLS ERASE

: UPDATE-CURR ( -- )
  0 NEXT-DISPLAYS 0 CURR-DISPLAYS #NEXT @ CELLS MOVE
  #NEXT @ #CURR ! ;

: TOTAL ( -- n ) 0 #CURR @ 0 ?DO I CURR-DISPLAYS @ + LOOP ;

\ Buffers for the buttons
16 CONSTANT MAX-BUTTONS
0 VARIABLE! #BUTTONS
MAX-BUTTONS ARRAY BUT-XT
MAX-BUTTONS ARRAY BUT-A
MAX-BUTTONS ARRAY BUT-B

: MAP-DIGIT ( rem a b -- digit )
  >R OVER = IF DROP R> ELSE R> DROP THEN ;

\ Base definitions for the buttons
\ All buttons have the same signature to make them easier to combine
: [A] ( d a b -- d' ) DROP SWAP 10 * + ;
: [*A] ( d a b -- d' ) DROP * ;
: [/A] ( d a b -- d' ) DROP / ;
: [A->B] ( d a b -- d' )
  >R >R 0 1 ROT                ( acc scale d )           (R: b a )
  BEGIN
    10 /MOD SWAP               ( acc scale quot rem )
    R> R@ OVER >R MAP-DIGIT    ( acc scale quot digit )
    SWAP >R                    ( acc scale digit )       (R: b a quot )
    OVER * ROT + SWAP 10 * R>  ( acc' scale' quot )      (R: b a )
  DUP 0= UNTIL
  2DROP R> R> 2DROP ;
: [oct] ( d a b -- d' )
  2DROP 0 1 ROT   ( acc scale d )
  BEGIN DUP 0 > WHILE
    8 /MOD        ( acc scale rem quot )
    >R            ( acc scale rem )      (R: quot )
    OVER * ROT +  ( scale acc' )         (R: quot )
    SWAP 10 *     ( acc' scale' )        (R: quot )
    R>            ( quot )
  REPEAT 2DROP ;
: [bksp] ( d a b -- d ) 2DROP 10 / ;

: ADD-BUTTON ( xt a b -- )
  #BUTTONS @ BUT-B !
  #BUTTONS @ BUT-A !
  #BUTTONS @ BUT-XT !
  1 #BUTTONS +! ;

\ And now parsing them
: OP-BUTTON ( c-addr u xt -- c-addr' u' )
  >R 1 /STRING NUM R> SWAP 0 ADD-BUTTON ;
: PARSE-NEXT ( c-addr u -- c-addr' u' )   \ cursor on a '['
  1 /STRING PEEK
  DUP [CHAR] * = IF DROP ['] [*A] OP-BUTTON EXIT THEN
  DUP [CHAR] / = IF DROP ['] [/A] OP-BUTTON EXIT THEN
  DUP [CHAR] o = IF DROP ['] [oct] 0 0 ADD-BUTTON EXIT THEN
  DUP [CHAR] b = IF DROP ['] [bksp] 0 0 ADD-BUTTON EXIT THEN
  DROP  \ In the number case now - either a number or a ->
  NUM >R PEEK [CHAR] - = IF     ( c-addr u )        (R: a )
    2 /STRING NUM R> SWAP       ( c-addr' u' a b )
    ['] [A->B] -ROT ADD-BUTTON
  ELSE
    ['] [A] R> 0 ADD-BUTTON
  THEN ;

: PARSE-ALL ( c-addr u -- )
  BEGIN [CHAR] [ SKIP-TO DUP WHILE PARSE-NEXT REPEAT 2DROP ;

INPUT PARSE-ALL
\ Add the initial zero
0 0 NEXT-DISPLAYS #NEXT FIND-OR-INSERT UPDATE-CURR

: PLY ( -- )
  \ Each display
  #CURR @ 0 DO
    \ Each button
    #BUTTONS @ 0 DO
      J CURR-DISPLAYS @               ( d )
      I BUT-A @ I BUT-B @ I BUT-XT @  ( d a b xt )
      EXECUTE ( d' )
      DUP 10000 < IF
        0 NEXT-DISPLAYS #NEXT FIND-OR-INSERT
      ELSE DROP THEN
    LOOP
  LOOP
  UPDATE-CURR
  ;

\ 3 plies
[: 3 0 DO PLY LOOP ;]
." PART 1: " TOTAL . CR

[:
  BEGIN
    #CURR @
    PLY
    #CURR @
  = UNTIL
;]
." PART 2: " TOTAL . CR
