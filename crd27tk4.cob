       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRD27TK4.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXTRA-MSG                PIC X(32) VALUE SPACES.
       01 FAV-NUM                  PIC 9(2).
       01 TMP-VAL                  PIC 9(2).
       01 GATHER-DIGITS.
          05 G-DIGIT               PIC 9 OCCURS 3 TIMES.
       01 ROUND-NUM                PIC 9.
       01 USER-ROW                 PIC 9.
       01 DECK.
          05 CARD                  PIC 99 OCCURS 27 TIMES.
       01 PILES.
          05 PILE-ROW OCCURS 3 TIMES.
             10 PILE-CARD          PIC 99 OCCURS 9 TIMES.
       01 FULL-DECK.
          05 FDECK                 PIC 99 OCCURS 52 TIMES.
       01 I                        PIC 9(2).
       01 J                        PIC 9(2).
       01 P                        PIC 99.
       01 C                        PIC 99.
       01 POS                      PIC 99.
       01 O                        PIC 99.
       01 PILE-NUM                 PIC 99.
       01 CARD-POS                 PIC 99.
       01 DISP-ROW                 PIC X(78).
       01 FILLER REDEFINES DISP-ROW.
          03 DISP-CARD             PIC X(6) OCCURS 13 TIMES.
       01 WS-RVL-CARD-OUT          PIC X(7).
       01 FILLER REDEFINES WS-RVL-CARD-OUT.
          03 FILLER                PIC X(1).
          03 WS-RVL-ORIG-CARD-OUT  PIC X(4).
          03 FILLER                PIC X(1).

       01 RVL-DISP-ROW             PIC X(70).
       01 FILLER REDEFINES RVL-DISP-ROW.
          03 RVL-CARD              PIC X(7) OCCURS 10 TIMES.

       01 PTR                      PIC 9(2).
       01 G-VAL                    PIC 9.
       01 G-VAL1                   PIC 9.
       01 GATHER-ORDER.
          05 ORD                   PIC 9 OCCURS 3 TIMES.
       01 SRC-PILE                 PIC 9.
       01 TMP-CARD                 PIC 99.
       01 PLAY-AGAIN               PIC X(1)  VALUE 'Y'.
       01 DUMMY-F                  PIC 9(2).
       01  WS-TIME     PIC X(08).
       01  FILLER REDEFINES WS-TIME.
           03  WS-HH   PIC 99.
           03  WS-MM   PIC 99.
           03  WS-SS   PIC 99.
           03  WS-CC   PIC 99.
       01 TSTAMP                   PIC 9(8).

      * --- New variables for card face/suit conversion ---
       01 WS-CARD-NUM              PIC 99.
       01 WS-CARD-OUT              PIC X(4)  VALUE '  - '.
       01 FILLER REDEFINES WS-CARD-OUT.
          03 WS-CARD-RANK          PIC X(2).
          03 FILLER                PIC X(1).
          03 WS-CARD-SUIT          PIC X(1).

       01 TBL-RANK-CHAR-DEF.
          03 FILLER                PIC X(26) VALUE
                ' A 2 3 4 5 6 7 8 910 J Q K'.
       01 FILLER REDEFINES TBL-RANK-CHAR-DEF.
          03 TBL-RANK-CHAR         PIC X(2) OCCURS 13 TIMES.
       01 WS-RANK                  PIC 99.
       01 WS-RAND                  PIC 9V9(5) VALUE 0.
       01 WS-RAND-TEMP             PIC  9(8).
       01 WS-RANDOM-SEED           PIC 9(8)  VALUE 12345.
       01 WS-SUIT                  PIC 9.
       01 WS-RANK-CHAR             PIC X(2).
       01 TBL-SUIT-DEF.
          03 HEART-SYM             PIC X(1)  VALUE 'h'.
          03 DIAMOND-SYM           PIC X(1)  VALUE 'd'.
          03 CLUB-SYM              PIC X(1)  VALUE 'c'.
          03 SPADE-SYM             PIC X(1)  VALUE 's'.
       01 FILLER REDEFINES TBL-SUIT-DEF.
          03 TBL-SUIT              PIC X(1) OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       0000-MAIN.
      * Seed the random number generator with the current time
      *    ACCEPT TSTAMP FROM TIME-OF-DAY.
           MOVE TIME-OF-DAY TO TSTAMP.
           PERFORM 9000-RANDOM.
      *    MOVE FUNCTION RANDOM(TSTAMP) TO DUMMY-F.
           PERFORM 1010-PLAY-GAME
               UNTIL PLAY-AGAIN = 'N'.
           STOP RUN.

       1010-PLAY-GAME.
           DISPLAY '====================================='.
           DISPLAY '      The 27-Card Magic Trick'.
           DISPLAY '====================================='.
           MOVE 0 TO FAV-NUM.
           DISPLAY 'Enter your favorite number (1-27): '.
           ACCEPT FAV-NUM.
           PERFORM 1005-GET-FAV-NUM
               UNTIL FAV-NUM > 0 AND FAV-NUM < 28.
      *    Convert (FAV-NUM - 1) to base 3 (ternary)
           COMPUTE TMP-VAL = FAV-NUM - 1.
           PERFORM 1010-CVT-TO-TERNARY
               VARYING J FROM 1 BY 1 UNTIL J > 3.

      *    Build and shuffle a 52-card deck marked 1 to 52
           PERFORM 1020-LOAD-DECK
               VARYING I FROM 1 BY 1 UNTIL I > 52.

           PERFORM 1030-SHUFFLE-DECK
               VARYING I FROM 52 BY -1 UNTIL I < 2.


      *    Take the first 27 numbers for the game
           PERFORM 1040-GET-WORK-DECK
               VARYING I FROM 1 BY 1 UNTIL I > 27.


      *    Play 3 rounds of deal, memorize, and gather
           PERFORM 2010-PLAY-ROUND
               VARYING ROUND-NUM FROM 1 BY 1 UNTIL ROUND-NUM > 3.

      *    Reveal the final deck (10, 10, 7 layout) (with suits!)
           DISPLAY ' '.
           DISPLAY '======= THE REVEAL ======='.
           MOVE SPACES TO RVL-DISP-ROW.
           MOVE 1 TO J.
           PERFORM 5010-LOAD-CARD-TO-REVEAL
               VARYING I FROM 1 BY 1 UNTIL I > 10.
           DISPLAY '( 1-10): ' RVL-DISP-ROW.

           MOVE SPACES TO RVL-DISP-ROW.
           MOVE 1 TO J.
           PERFORM 5010-LOAD-CARD-TO-REVEAL
               VARYING I FROM 11 BY 1 UNTIL I > 20.
           DISPLAY '(11-20): ' RVL-DISP-ROW.

           MOVE SPACES TO RVL-DISP-ROW.
           MOVE 1 TO J.
           PERFORM 5010-LOAD-CARD-TO-REVEAL
               VARYING I FROM 21 BY 1 UNTIL I > 27.
           DISPLAY '(21-27): ' RVL-DISP-ROW.

           DISPLAY ' '.
           MOVE CARD (FAV-NUM) TO WS-CARD-NUM.
           PERFORM CONVERT-CARD.
           DISPLAY 'Your CARD is located at position '
               FAV-NUM
               ': '
               WS-CARD-OUT.
           DISPLAY 'It matches your favorite number exactly!'.

           DISPLAY ' '.
           DISPLAY 'Would you like to play again? (Y/N)'.
           ACCEPT PLAY-AGAIN.
           IF PLAY-AGAIN = 'N' OR PLAY-AGAIN = 'n'
               MOVE 'N' TO PLAY-AGAIN
           ELSE
               MOVE 'Y' TO PLAY-AGAIN.


       1005-GET-FAV-NUM.

           IF FAV-NUM < 1 OR FAV-NUM > 27
               DISPLAY 'Please enter a number from 1 to 27.'.
           ACCEPT FAV-NUM.

       1010-CVT-TO-TERNARY.
           DIVIDE TMP-VAL BY 3 GIVING TALLY
               REMAINDER G-DIGIT (J).

           COMPUTE TMP-VAL = TMP-VAL / 3.

       1020-LOAD-DECK.
           MOVE I TO FDECK (I).

       1030-SHUFFLE-DECK.

           PERFORM 9000-RANDOM.
           COMPUTE J = WS-RAND * I + 1.
           MOVE FDECK (I) TO TMP-CARD.
           MOVE FDECK (J) TO FDECK (I).
           MOVE TMP-CARD TO FDECK (J).
       1040-GET-WORK-DECK.
           MOVE FDECK (I) TO CARD (I).

       2010-PLAY-ROUND.
      *        Deal 27 numbers round-robin into 3 piles of 9
           PERFORM 2020-LOAD-WORK
               VARYING I FROM 1 BY 1 UNTIL I > 27.

      *        Display the 3 piles as numbered rows (with suits!)
           DISPLAY ' '.
           IF ROUND-NUM = 1 THEN
               MOVE ' (Memorize one CARD below)' TO EXTRA-MSG
           ELSE
               MOVE SPACES TO EXTRA-MSG.


           DISPLAY '--- Round ' ROUND-NUM ' ---' EXTRA-MSG.
           PERFORM 3010-BUILD-ROW
               VARYING P FROM 1 BY 1 UNTIL P > 3.

      *        Get user's row choice
           DISPLAY ' '.

           DISPLAY
               'enter the row (1-3) where your CARD is located: '.
           ACCEPT USER-ROW.
           PERFORM 3030-GET-USER-ROW
               UNTIL USER-ROW > 0 AND USER-ROW < 4.

      *        Secret gather logic based on base-3 digits
           MOVE 0 TO ORD (1) ORD (2) ORD (3).
           MOVE G-DIGIT (ROUND-NUM) TO G-VAL.
           ADD 1 TO G-VAL GIVING G-VAL1.
           MOVE USER-ROW TO ORD (G-VAL1).
           PERFORM 4010-GET-GPOS
               VARYING P FROM 1 BY 1 UNTIL P > 3.

      *        Re-assemble the 27-card deck in the new order
           MOVE 1 TO I.
           PERFORM 5020-REBUILD-NEW-ORDER
               VARYING O FROM 1 BY 1 UNTIL O > 3.
       5020-REBUILD-NEW-ORDER.
           MOVE ORD (O) TO SRC-PILE.
           PERFORM 5030-MOVE-CARD
               VARYING C FROM 1 BY 1 UNTIL C > 9.
       5030-MOVE-CARD.
           MOVE PILE-CARD (SRC-PILE, C) TO CARD (I).
           ADD 1 TO I.
       2020-LOAD-WORK.

           SUBTRACT 1 FROM I GIVING TALLY.
           DIVIDE TALLY BY 3 GIVING TALLY REMAINDER PILE-NUM.
           ADD 1 TO PILE-NUM.
           COMPUTE CARD-POS = (I - 1) / 3 + 1.
           MOVE CARD (I) TO PILE-CARD (PILE-NUM, CARD-POS).

       3010-BUILD-ROW.
           MOVE SPACES TO DISP-ROW.
           MOVE 1 TO PTR.
           PERFORM 3020-LOAD-DISP-CARD
               VARYING C FROM 1 BY 1 UNTIL C > 9.
           DISPLAY P ': ' DISP-ROW.
       3020-LOAD-DISP-CARD.
           MOVE PILE-CARD (P, C) TO WS-CARD-NUM.
           PERFORM CONVERT-CARD.
           MOVE WS-CARD-OUT TO DISP-CARD (C).

       3030-GET-USER-ROW.
           DISPLAY 'Enter 1, 2, or 3:'.
           ACCEPT USER-ROW.

       4010-GET-GPOS.
           IF P NOT = USER-ROW
               PERFORM 4020-FIND-GPOS
                   VARYING POS FROM 1 BY 1 UNTIL POS > 3.
       4020-FIND-GPOS.
           IF ORD (POS) = 0
               MOVE P TO ORD (POS)
                MOVE 3 TO POS.

       5010-LOAD-CARD-TO-REVEAL.
           MOVE CARD (I) TO WS-CARD-NUM.
           PERFORM CONVERT-CARD.
           IF I = FAV-NUM
               MOVE '<     >' TO WS-RVL-CARD-OUT
           ELSE
               MOVE '       ' TO WS-RVL-CARD-OUT.

           MOVE WS-CARD-OUT TO WS-RVL-ORIG-CARD-OUT.
           MOVE WS-RVL-CARD-OUT TO RVL-CARD (J).

           MOVE WS-CARD-OUT TO WS-RVL-ORIG-CARD-OUT.
           MOVE WS-RVL-CARD-OUT TO RVL-CARD (J).

           ADD 1 TO J.
      * ==========================================================
      * CONVERT-CARD: Translates a number (1-52) into a card face
      * Maps: 1-13=Clubs, 14-26=Hearts, 27-39=Spades, 40-52=Diamonds
      * ==========================================================
       CONVERT-CARD.
           COMPUTE TALLY = WS-CARD-NUM - 1.
           DIVIDE TALLY BY 13 GIVING TALLY REMAINDER WS-RANK.
           ADD 1 TO WS-RANK.
           MOVE TBL-RANK-CHAR (WS-RANK) TO WS-RANK-CHAR.

           COMPUTE TALLY = WS-CARD-NUM - 1.
           DIVIDE TALLY BY 4 GIVING TALLY REMAINDER WS-SUIT.
           ADD 1 TO WS-SUIT.
           MOVE TBL-SUIT (WS-SUIT) TO WS-CARD-SUIT.
           MOVE WS-RANK-CHAR TO WS-CARD-RANK.
       9000-RANDOM.
           COMPUTE WS-RANDOM-SEED = WS-RANDOM-SEED * 517 + 997.
           DIVIDE WS-RANDOM-SEED BY 100000 GIVING WS-RAND-TEMP
               REMAINDER WS-RANDOM-SEED.
           COMPUTE WS-RAND = WS-RANDOM-SEED / 100000.

