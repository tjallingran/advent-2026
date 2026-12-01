# Advent of Code 2026 — Kotlin

```bash
./aoc new 3     # creates src/main/kotlin/day03/Day03.kt from template/ and downloads inputs/day03.txt
./aoc run 3     # runs day 3 (same as ./gradlew -q run -Pday=3)
./aoc input 3   # (re)download the input
```

- Each day is its own package with its own `main()`, so in IntelliJ you can also just click the ▶ next to `main`.
- Paste the puzzle's example into `EXAMPLE` and put the expected answer in `verify(..., expected = ...)`.
  The day stops with an error if the example check fails.
- Helpers live in `src/main/kotlin/util/Utils.kt`: `ints()`, `blocks()`, `Point`, `Grid`, …
- To download inputs automatically, save your adventofcode.com `session` cookie in `.aoc-session` (gitignored).
  Inputs are gitignored because AoC asks people not to publish them.
