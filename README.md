# Advent of Code 2026 — Kotlin

```bash
./advent.sh
```

It walks you through the day: pick the day (Enter = today) → create your solution file and view the puzzle in your browser →
download or paste your input → then a one-key menu: [r] run, [o] open in IntelliJ, [v] view the puzzle, [p] paste input.
Steps that are already done are skipped, so once a day is set up it's Enter, then r to run.

The steps also work as one-off commands, with an optional day: `./advent.sh run 3`, `./advent.sh create`, `fetch`, `paste`.

- Each day is its own package with its own `main()`, so in IntelliJ you can also click the ▶ next to `main`.
- Helpers live in `src/main/kotlin/util/Utils.kt`: `ints()`, `blocks()`, `Point`, `Grid`, …
- To download inputs automatically, save your adventofcode.com `session` cookie in `.aoc-session` (gitignored).
  Inputs are gitignored because AoC asks people not to publish them.
