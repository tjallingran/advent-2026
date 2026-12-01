# Advent of Code 2026 — Kotlin

```bash
./advent.sh new       # creates today's src/main/kotlin/dayNN/DayNN.kt, gets the input, opens the puzzle
./advent.sh paste     # no session cookie? copy the input page, then this saves the clipboard as the input
./advent.sh run       # runs today's solution
./advent.sh run 3     # every command also takes an explicit day
```

- Each day is its own package with its own `main()`, so in IntelliJ you can also click the ▶ next to `main`.
- Helpers live in `src/main/kotlin/util/Utils.kt`: `ints()`, `blocks()`, `Point`, `Grid`, …
- To download inputs automatically, save your adventofcode.com `session` cookie in `.aoc-session` (gitignored).
  Inputs are gitignored because AoC asks people not to publish them.
