# The 27-Card Trick in COBOL (Ternary Magic)

An interactive COBOL program that performs a classic mathematical card trick (the 27-card trick) using a standard 52-card deck. The deck is built with card faces (A, 2-10, J, Q, K) and Unicode suit symbols (♣ ♥ ♠ ♦).  (Tk4 version available - see below)

## 🎩 How It Works

1. The user enters a "favorite number" from 1 to 27.
2. The program builds and shuffles a deck of 52 cards, then takes the first 27.
3. It deals the 27 cards round-robin into 3 piles of 9 (displayed as 3 rows).
4. The user memorizes a card and tells the program which row (1, 2, or 3) it is in.
5. This is repeated for 3 rounds. After each round, the program secretly gathers the piles.
6. **The Secret:** The favorite number minus 1 is converted to base-3 (ternary). The digits (reversed) dictate the gathering order so the memorized card always ends up exactly at the favorite number's position in the final deck!
7. The final deck is revealed (in a 10/10/7 row layout), and the memorized card is highlighted with `<` and `>` at the exact position chosen at the start.

## 💻 Requirements

- A COBOL compiler (tested with GnuCOBOL).
- The code is written using COBOL-II (COBOL 85) style conventions, utilizing structured inline `PERFORM` statements and `COMPUTE` math.
- **Terminal UTF-8 Support:** The program outputs UTF-8 Unicode bytes for the suit symbols (♣ ♥ ♠ ♦). Ensure your terminal is set to display UTF-8 (see Usage section for Windows notes).

## 🛠 Compilation & Usage

Compile the program using GnuCOBOL:

```bash
cobc -x cards27.cob 
```

*(Note: If your source uses free-format spacing, add the `-free` flag. The provided source uses fixed-format column spacing.)*

### Running on Windows (Important!)

The suit symbols are written as UTF-8 hexadecimal literals (e.g., `X"E299A3"`). 
**Windows Command Prompt (cmd.exe) defaults to a legacy code page (like 437 or 850), which will show garbled characters instead of the suits.**

To fix this, you must type the following command **once** at the start of your terminal session (before running the program) to switch the active console code page to UTF-8:

```bash
chcp 65001
```

After running that, start the game normally:

```bash
./cards27
```

*(Note: Linux and macOS terminals default to UTF-8, so the `chcp` step is not needed on those systems.)*

## 🕰 Version 2: TK4 / Hercules (COBOL 74 Retro Port)

I decided to convert the game to COBOL 74 so retro computing enthusiasts on TK4 (MVS) could enjoy it too!

- What a trip! I had to recode `EVALUATE` statements, remove inline `PERFORM` loops (using paragraph `THRU` instead), and ensure all statements ended with periods.

- Because the TK4 environment cannot display Unicode, I gave up the suit icons. Instead of `K♥`, you will see `K-h` (King of Hearts), `A-s` (Ace of Spades), etc.

- The source is provided as **`crd27tk4.cob`**.

### Transfer & Compile on TK4

After transferring crd27tk4.cob to TK4 via IND$FILE, use the following JCL (stored as HERC02.RUN.JCL(CRD27TK4)) to compile and link the module:

```jcl
//HERC02C  JOB (COB),                                                   
//             'CRD27TK4',                                              
//             CLASS=A,                                                 
//             MSGCLASS=C,                                              
//             REGION=0M,TIME=1440,                                     
//             MSGLEVEL=(1,1)                                           
//COBUCL  PROC CPARM1='LOAD,SUPMAP',                                   
//             CPARM2='SIZE=2048K,BUF=1024K'                            
//COB  EXEC  PGM=IKFCBL00,REGION=4096K,                                 
//           PARM='&CPARM1,&CPARM2'                                     
//STEPLIB  DD DSN=SYSC.LINKLIB,DISP=SHR                                 
//SYSPRINT  DD SYSOUT=*                                                 
//SYSUT1 DD UNIT=SYSDA,SPACE=(460,(700,100))                            
//SYSUT2 DD UNIT=SYSDA,SPACE=(460,(700,100))                            
//SYSUT3 DD UNIT=SYSDA,SPACE=(460,(700,100))                            
//SYSUT4 DD UNIT=SYSDA,SPACE=(460,(700,100))                            
//SYSLIN DD DSN=&LOADSET,DISP=(MOD,PASS),UNIT=SYSDA,                    
//             SPACE=(80,(500,100))                                     
//LKED EXEC PGM=IEWL,PARM='LIST,XREF,LET',COND=(5,LT,COB),REGION=96K    
//SYSLIN  DD DSN=&LOADSET,DISP=(OLD,DELETE)                             
//  DD  DDNAME=SYSIN                                                    
//SYSLMOD DD DISP=SHR,DSN=HERC02.RUN.LOAD(CRD27TK4)                     
//SYSLIB DD   DSN=SYSC.COBLIB,DISP=SHR                                  
//SYSUT1 DD UNIT=SYSDA,SPACE=(1024,(50,20))                             
//SYSPRINT DD SYSOUT=*                                                  
// PEND                                                                 
//STP1 EXEC COBUCL                                                      
//COB.SYSIN  DD *    
. . . (crd27tk4.cob source goes here) . . .          
```

This creates the executable module CRD27TK4 in HERC02.RUN.LOAD.

### Execution Clist

Create a clist (HERC02.RUN.CLIST(CRD27TK4)) to run the game:

```text
ALLOC FILE(SYSOUT) DA(*)        
ALLOC FILE(SYSIN) DA(*)         
CALL 'HERC02.RUN.LOAD(CRD27TK4)'  
```

### How to Run CRD27TK4

Leave the ISPF environment until you get the READY prompt, then type:

```text
ex run(crd27tk4)
```

## 🧠 The Math Behind the Magic

The trick relies on ternary (base-3) positional logic:

- If you pick number **20**, the program calculates **19** (`20 - 1`).
- 19 in base-3 is **201**.
- Reversed, the digits are **1, 0, 2**.
- In Round 1, digit `1` means the chosen pile goes in the **middle**.
- In Round 2, digit `0` means the chosen pile goes on **top**.
- In Round 3, digit `2` means the chosen pile goes on the **bottom**.
- This precise stacking forces the card to index `20` in the final deck!

## 📝 Code Structure

- **Deck Generation:** Builds and Fisher-Yates shuffles 52 cards using `FUNCTION RANDOM` and UTF-8 suit literals.
- **Base-3 Logic:** `COMPUTE TMP-VAL = FAV-NUM - 1` followed by `FUNCTION MOD` to extract ternary digits.
- **Gathering Logic:** Maps user row input and ternary digits to a pile assembly order array.
- **Reveal:** Displays the final 27 cards and highlights the target card based on user input.

## 📸 Sample Runs

### GnuCOBOL (Modern / COBOL 85)

*Favorite number: 20, Memorized: K♠ (King of Spades)*

```
=====================================
      The 27-Card Magic Trick
=====================================
Enter your favorite number (1-27):
20

--- Round 1 --- (Memorize one CARD below)
01:  5♠    8♠    9♥    8♦    3♥    6♦    9♦    K♠    A♠
02: 10♠    3♣   10♥    Q♠    7♥    6♣    6♠    Q♣   10♣
03:  A♥    J♥    2♠    K♦    2♦    J♦    7♦    4♠    3♦

enter the row (1-3) where your CARD is located:
1

--- Round 2 ---
01: 10♠    Q♠    6♠    5♠    8♦    9♦    A♥    K♦    7♦
02:  3♣    7♥    Q♣    8♠    3♥    K♠    J♥    2♦    4♠
03: 10♥    6♣   10♣    9♥    6♦    A♠    2♠    J♦    3♦

enter the row (1-3) where your CARD is located:
2

--- Round 3 ---
01:  3♣    8♠    J♥   10♠    5♠    A♥   10♥    9♥    2♠
02:  7♥    3♥    2♦    Q♠    8♦    K♦    6♣    6♦    J♦
03:  Q♣    K♠    4♠    6♠    9♦    7♦   10♣    A♠    3♦

enter the row (1-3) where your CARD is located:
3

======= THE REVEAL =======
Row 1:   3♣    8♠    J♥   10♠    5♠    A♥   10♥    9♥    2♠    7♥
Row 2:   3♥    2♦    Q♠    8♦    K♦    6♣    6♦    J♦    Q♣  < K♠>
Row 3:   4♠    6♠    9♦    7♦   10♣    A♠    3♦

Your CARD is located at position 20:  K♠
It matches your favorite number exactly!
```

### TK4 / Hercules (Retro COBOL 74)

*Note: Suits shown as letters (s=Spades, h=Hearts, d=Diamonds, c=Clubs). Favorite number: 20, Memorized: 9-c  (Nine of Clubs)*

```
 READY                                                                          
ex run(crd27tk4)                                                                
 =====================================                                          
       The 27-Card Magic Trick                                                  
 =====================================                                          
 Enter your favorite number (1-27):                                             
20                                                                              

 --- Round 1 --- (Memorize one CARD below)                                      
 01:  2-c   A-d   2-h   A-s  10-d   3-s  10-s   9-c   J-d                       
 02: 10-h   5-c   2-d   7-d   Q-h   9-h   K-c  10-c   Q-s                       
 03:  J-s   6-d   7-s   K-d   7-c   4-c   K-h   9-s   4-h                       

 enter the row (1-3) where your CARD is located:                                
1                                                                               

 --- Round 2 ---                                                                
 01: 10-h   7-d   K-c   2-c   A-s  10-s   J-s   K-d   K-h                       
 02:  5-c   Q-h  10-c   A-d  10-d   9-c   6-d   7-c   9-s                       
 03:  2-d   9-h   Q-s   2-h   3-s   J-d   7-s   4-c   4-h                       

 enter the row (1-3) where your CARD is located:                                
2                                                                               

 --- Round 3 ---                                                                
 01:  5-c   A-d   6-d  10-h   2-c   J-s   2-d   2-h   7-s                       
 02:  Q-h  10-d   7-c   7-d   A-s   K-d   9-h   3-s   4-c                       
 03: 10-c   9-c   9-s   K-c  10-s   K-h   Q-s   J-d   4-h                       

 enter the row (1-3) where your CARD is located:                                
3                                                                               

 ======= THE REVEAL =======                                                     
 ( 1-10):   5-c    A-d    6-d   10-h    2-c    J-s    2-d    2-h    7-s    Q-h  
 (11-20):  10-d    7-c    7-d    A-s    K-d    9-h    3-s    4-c   10-c  < 9-c >
 (21-27):   9-s    K-c   10-s    K-h    Q-s    J-d    4-h                       

 Your CARD is located at position 20:  9-c                                      
 It matches your favorite number exactly!                                       

 Would you like to play again? (Y/N)                    
```

---

## 🛠 Historical Info

I first learned about this trick from this very informative You Tube video
[Beautiful Card Trick - Numberphile](https://youtu.be/l7lP9y7Bb5g)

## 🚀 Notes & Retro Credits

- The COBOL 85 version keeps the code highly readable with structured programming.

- The COBOL 74 TK4 version proves the logic works even on 1970s-style architectures (sans Unicode)!

- Future idea: Add ANSI escape codes for colored terminal highlighting instead of < and > brackets on modern terminals.
