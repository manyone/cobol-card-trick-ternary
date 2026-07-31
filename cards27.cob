       IDENTIFICATION DIVISION.
       PROGRAM-ID. CARDTRICK.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXTRA-MSG PIC X(32) VALUE SPACES.
       01  FAV-NUM        PIC 9(2).
       01  TMP-VAL        PIC 9(2).
       01  GATHER-DIGITS.
           05  G-DIGIT    PIC 9 OCCURS 3 TIMES.
       01  ROUND-NUM     PIC 9.
       01  USER-ROW       PIC 9.
       01  DECK.
           05  CARD       PIC 99 OCCURS 27 TIMES.
       01  PILES.
           05  PILE-ROW   OCCURS 3 TIMES.
               10  PILE-CARD PIC 99 OCCURS 9 TIMES.
       01  FULL-DECK.
           05  FDECK      PIC Z9 OCCURS 52 TIMES.
       01  I              PIC 9(2).
       01  J              PIC 9(2).
       01  P              PIC 99.
       01  C              PIC 99.
       01  POS            PIC 99.
       01  O              PIC 99.
       01  PILE-NUM       PIC 99.
       01  CARD-POS       PIC 99.
       01  DISP-ROW       PIC X(80).
       01  PTR            PIC 9(2).
       01  G-VAL          PIC 9.
       01  GATHER-ORDER.
           05  ORD        PIC 9 OCCURS 3 TIMES.
       01  SRC-PILE       PIC 9.
       01  TMP-CARD       PIC Z9.
       01  PLAY-AGAIN     PIC X(1) VALUE 'Y'.
       01  DUMMY-F        PIC 9(2).
       01  TSTAMP         PIC 9(8).

      * --- New variables for card face/suit conversion ---
       01  WS-CARD-NUM    PIC 99.
       01  WS-CARD-OUT    PIC X(5).


       01  WS-RANK        PIC 99.
       01  WS-SUIT        PIC 9.
       01  WS-RANK-CHAR   PIC X(2).
       01  HEART-SYM      PIC X(3) VALUE X'E299A5'.
       01  DIAMOND-SYM    PIC X(3) VALUE X'E299A6'.
       01  CLUB-SYM       PIC X(3) VALUE X'E299A3'.
       01  SPADE-SYM      PIC X(3) VALUE X'E299A0'.

       PROCEDURE DIVISION.
      * Seed the random number generator with the current time
           ACCEPT TSTAMP FROM TIME.
           MOVE FUNCTION RANDOM(TSTAMP) TO DUMMY-F.

           PERFORM UNTIL PLAY-AGAIN = 'N'
               DISPLAY "====================================="
               DISPLAY "      The 27-Card Magic Trick"
               DISPLAY "====================================="
               MOVE 0 TO FAV-NUM

               PERFORM UNTIL FAV-NUM >= 1 AND FAV-NUM <= 27
                   DISPLAY "Enter your favorite number (1-27): "
                   ACCEPT FAV-NUM
                   IF FAV-NUM < 1 OR FAV-NUM > 27
                       DISPLAY "Please enter a number from 1 to 27."
                   END-IF
               END-PERFORM

      *    Convert (FAV-NUM - 1) to base 3 (ternary)
               COMPUTE TMP-VAL = FAV-NUM - 1
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                   COMPUTE G-DIGIT(J) = FUNCTION MOD(TMP-VAL, 3)
                   COMPUTE TMP-VAL = TMP-VAL / 3
               END-PERFORM

      *    Build and shuffle a 52-card deck marked 1 to 52
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 52
                   MOVE I TO FDECK(I)
               END-PERFORM

               PERFORM VARYING I FROM 52 BY -1 UNTIL I < 2
                   COMPUTE J = FUNCTION RANDOM * I + 1
                   MOVE FDECK(I) TO TMP-CARD
                   MOVE FDECK(J) TO FDECK(I)
                   MOVE TMP-CARD TO FDECK(J)
               END-PERFORM

      *    Take the first 27 numbers for the game
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 27
                   MOVE FDECK(I) TO CARD(I)
               END-PERFORM

      *    Play 3 rounds of deal, memorize, and gather
               PERFORM VARYING ROUND-NUM FROM 1 BY 1 UNTIL ROUND-NUM > 3
      *        Deal 27 numbers round-robin into 3 piles of 9
                   PERFORM VARYING I FROM 1 BY 1 UNTIL I > 27
                       COMPUTE PILE-NUM = FUNCTION MOD(I - 1, 3) + 1
                       COMPUTE CARD-POS = (I - 1) / 3 + 1
                       MOVE CARD(I) TO PILE-CARD(PILE-NUM, CARD-POS)
                   END-PERFORM

      *        Display the 3 piles as numbered rows (with suits!)
                   DISPLAY " "
                   IF ROUND-NUM = 1 THEN
                       MOVE " (Memorize one CARD below)" TO EXTRA-MSG
                   ELSE           
                       MOVE SPACES TO EXTRA-MSG
                   END-IF

                   DISPLAY "--- Round " ROUND-NUM " ---" EXTRA-MSG
                   PERFORM VARYING P FROM 1 BY 1 UNTIL P > 3
                       MOVE SPACES TO DISP-ROW
                       MOVE 1 TO PTR
                       PERFORM VARYING C FROM 1 BY 1 UNTIL C > 9
                           MOVE PILE-CARD(P, C) TO WS-CARD-NUM
                           PERFORM CONVERT-CARD
                           STRING WS-CARD-OUT "   " 
                                  DELIMITED BY SIZE
                                  INTO DISP-ROW WITH POINTER PTR
                       END-PERFORM
                       DISPLAY P ": " DISP-ROW
                   END-PERFORM

      *        Get user's row choice
                   DISPLAY " "
                   
                   DISPLAY 
                   "enter the row (1-3) where your CARD is located: "
                   ACCEPT USER-ROW
                   PERFORM UNTIL USER-ROW >= 1 AND USER-ROW <= 3
                       DISPLAY "Enter 1, 2, or 3:"
                       ACCEPT USER-ROW
                   END-PERFORM

      *        Secret gather logic based on base-3 digits
                   MOVE 0 TO ORD(1) ORD(2) ORD(3)
                   MOVE G-DIGIT(ROUND-NUM) TO G-VAL
                   MOVE USER-ROW TO ORD(G-VAL + 1)
                   PERFORM VARYING P FROM 1 BY 1 UNTIL P > 3
                       IF P NOT = USER-ROW
                           PERFORM VARYING POS FROM 1 BY 1 UNTIL POS > 3
                               IF ORD(POS) = 0
                                   MOVE P TO ORD(POS)
                                   MOVE 3 TO POS
                               END-IF
                           END-PERFORM
                       END-IF
                   END-PERFORM

      *        Re-assemble the 27-card deck in the new order
                   MOVE 1 TO I
                   PERFORM VARYING O FROM 1 BY 1 UNTIL O > 3
                       MOVE ORD(O) TO SRC-PILE
                       PERFORM VARYING C FROM 1 BY 1 UNTIL C > 9
                           MOVE PILE-CARD(SRC-PILE, C) TO CARD(I)
                           ADD 1 TO I
                       END-PERFORM
                   END-PERFORM
               END-PERFORM

      *    Reveal the final deck (10, 10, 7 layout) (with suits!)
               DISPLAY " "
               DISPLAY "======= THE REVEAL ======="
               MOVE SPACES TO DISP-ROW
               MOVE 1 TO PTR
    
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
                   MOVE CARD(I) TO WS-CARD-NUM
                   PERFORM CONVERT-CARD
                   if i=FAV-NUM  
                       STRING "<" delimited by size
                       WS-CARD-OUT "> " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                   else
                      STRING " " DELIMITED by size
                       WS-CARD-OUT "  " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                  end-if
               END-PERFORM
               DISPLAY "Row 1: " DISP-ROW

               MOVE SPACES TO DISP-ROW
               MOVE 1 TO PTR
               PERFORM VARYING I FROM 11 BY 1 UNTIL I > 20
                   MOVE CARD(I) TO WS-CARD-NUM
                   PERFORM CONVERT-CARD
                   if i=FAV-NUM  
                       STRING "<" delimited by size
                       WS-CARD-OUT "> " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                   else
                      STRING " " DELIMITED by size
                       WS-CARD-OUT "  " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                  end-if
                   END-PERFORM
               DISPLAY "Row 2: " DISP-ROW

               MOVE SPACES TO DISP-ROW
               MOVE 1 TO PTR
               PERFORM VARYING I FROM 21 BY 1 UNTIL I > 27
                   MOVE CARD(I) TO WS-CARD-NUM
                   PERFORM CONVERT-CARD
                   if i=FAV-NUM  
                       STRING "<" delimited by size
                       WS-CARD-OUT "> " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                   else
                      STRING " " DELIMITED by size
                       WS-CARD-OUT "  " DELIMITED BY SIZE
                          INTO DISP-ROW WITH POINTER PTR
                  end-if
                    END-PERFORM
               DISPLAY "Row 3: " DISP-ROW

               DISPLAY " "
               MOVE CARD(FAV-NUM) TO WS-CARD-NUM
               PERFORM CONVERT-CARD
               DISPLAY "Your CARD is located at position " 
                       FAV-NUM ": " WS-CARD-OUT
               DISPLAY "It matches your favorite number exactly!"

               DISPLAY " "
               DISPLAY "Would you like to play again? (Y/N)"
               ACCEPT PLAY-AGAIN
               IF PLAY-AGAIN = 'N' OR PLAY-AGAIN = 'n'
                   MOVE 'N' TO PLAY-AGAIN
               ELSE
                   MOVE 'Y' TO PLAY-AGAIN
               END-IF
           END-PERFORM.

           STOP RUN.

      * ==========================================================
      * CONVERT-CARD: Translates a number (1-52) into a card face
      * Maps: 1-13=Clubs, 14-26=Hearts, 27-39=Spades, 40-52=Diamonds
      * ==========================================================
       CONVERT-CARD.
           MOVE SPACES TO WS-CARD-OUT
           COMPUTE WS-RANK = FUNCTION MOD(WS-CARD-NUM - 1, 13) + 1
           COMPUTE WS-SUIT = FUNCTION MOD(WS-CARD-NUM - 1, 4) + 1
           
           EVALUATE WS-RANK
               WHEN 1  MOVE " A" TO WS-RANK-CHAR
               WHEN 2  MOVE " 2" TO WS-RANK-CHAR
               WHEN 3  MOVE " 3" TO WS-RANK-CHAR
               WHEN 4  MOVE " 4" TO WS-RANK-CHAR
               WHEN 5  MOVE " 5" TO WS-RANK-CHAR
               WHEN 6  MOVE " 6" TO WS-RANK-CHAR
               WHEN 7  MOVE " 7" TO WS-RANK-CHAR
               WHEN 8  MOVE " 8" TO WS-RANK-CHAR
               WHEN 9  MOVE " 9" TO WS-RANK-CHAR
               WHEN 10 MOVE "10" TO WS-RANK-CHAR
               WHEN 11 MOVE " J" TO WS-RANK-CHAR
               WHEN 12 MOVE " Q" TO WS-RANK-CHAR
               WHEN 13 MOVE " K" TO WS-RANK-CHAR
           END-EVALUATE
           
           EVALUATE WS-SUIT
               WHEN 1 
                   STRING WS-RANK-CHAR CLUB-SYM 
                          DELIMITED BY SIZE INTO WS-CARD-OUT
               WHEN 2 
                   STRING WS-RANK-CHAR HEART-SYM 
                          DELIMITED BY SIZE INTO WS-CARD-OUT
               WHEN 3 
                   STRING WS-RANK-CHAR SPADE-SYM 
                          DELIMITED BY SIZE INTO WS-CARD-OUT
               WHEN 4 
                   STRING WS-RANK-CHAR DIAMOND-SYM 
                          DELIMITED BY SIZE INTO WS-CARD-OUT
           END-EVALUATE.
