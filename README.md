# The 27-Card Trick in COBOL (Ternary Magic)

An interactive COBOL program that performs a classic mathematical card trick (the 27-card trick) using a standard 52-card deck. The deck is built with card faces (A, 2-10, J, Q, K) and Unicode suit symbols (♣ ♥ ♠ ♦).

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

## 📸 Sample Run

Here is an actual terminal screenshot of a game (where I memorized the King of Spades (K♠)):

```=====================================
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

Would you like to play again? (Y/N)
```

---

## 🛠 Historical Info

I first learned about this trick from this very informative You Tube video
[Beautiful Card Trick - Numberphile](https://youtu.be/l7lP9y7Bb5g)



## 🚀 Future Ideas

Add ANSI escape codes for colored terminal highlighting instead of `<` and `>` brackets. 
