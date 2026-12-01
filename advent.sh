#!/usr/bin/env bash
# Advent of Code 2026 helper.
#   ./advent.sh create [day]   scaffold src/main/kotlin/dayNN/DayNN.kt, fetch the input, open the puzzle
#   ./advent.sh fetch [day]    (re)download inputs/dayNN.txt
#   ./advent.sh paste [day]    save the clipboard as inputs/dayNN.txt
#   ./advent.sh run [day]      run that day's main()
#   [day] defaults to today's puzzle (they unlock at midnight US Eastern).
#
# Fetching inputs needs your session cookie: put it in .aoc-session (gitignored) or $AOC_SESSION.
# (Browser dev tools → adventofcode.com → Cookies → "session".)
set -euo pipefail
cd "$(dirname "$0")"

YEAR=2026
usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
cmd=${1:-}; day=${2:-}
if [[ -z "$day" && "$(TZ=America/New_York date +%Y%m)" == "${YEAR}12" ]]; then
  day=$(TZ=America/New_York date +%d)
fi
[[ -n "$cmd" && "$day" =~ ^[0-9]+$ ]] || usage
day=$((10#$day)); dd=$(printf '%02d' "$day")

fetch_input() {
  local out="inputs/day$dd.txt" session="${AOC_SESSION:-}"
  [[ -z "$session" && -f .aoc-session ]] && session=$(tr -d '[:space:]' < .aoc-session)
  if [[ -z "$session" ]]; then
    if [[ -s "$out" ]]; then
      echo "No session cookie, but $out already has your input ($(wc -l < "$out" | tr -d ' ') lines) — left it alone."
    elif [[ -e "$out" ]]; then
      echo "No session cookie — $out exists but is still empty, paste your input there."
    else
      touch "$out"
      echo "No session cookie (.aoc-session or \$AOC_SESSION) — created empty $out, paste your input there."
    fi
    return 0
  fi
  local tmp; tmp=$(mktemp)
  local status; status=$(curl -sS -o "$tmp" -w '%{http_code}' \
    -A "${AOC_USER_AGENT:-personal advent-of-code input fetcher (curl)}" \
    -b "session=$session" "https://adventofcode.com/$YEAR/day/$day/input")
  if [[ "$status" == 200 ]]; then
    mv "$tmp" "$out"; echo "Saved $out ($(wc -l < "$out" | tr -d ' ') lines)"
  else
    echo "Could not fetch input (HTTP $status): $(head -c 200 "$tmp")"; rm -f "$tmp"; return 1
  fi
}

case "$cmd" in
  create)
    src="src/main/kotlin/day$dd/Day$dd.kt"
    if [[ -e "$src" ]]; then echo "$src already exists"; else
      mkdir -p "$(dirname "$src")"
      sed -e "s/dayXX/day$dd/" -e "s/DAY = N/DAY = $day/" template/DayXX.kt > "$src"
      echo "Created $src"
    fi
    [[ -s "inputs/day$dd.txt" ]] && echo "inputs/day$dd.txt already present" || fetch_input
    open "https://adventofcode.com/$YEAR/day/$day" 2>/dev/null || true
    ;;
  paste)
    pbpaste > "inputs/day$dd.txt"
    echo "Saved clipboard to inputs/day$dd.txt ($(wc -l < "inputs/day$dd.txt" | tr -d ' ') lines)"
    ;;
  fetch) fetch_input ;;
  run)
    [[ -e "src/main/kotlin/day$dd/Day$dd.kt" ]] || { echo "Day $day doesn't exist yet — run ./advent.sh create $day"; exit 1; }
    exec ./gradlew -q run -Pday="$day" ;;
  *)     echo "Unknown command: $cmd"; exit 1 ;;
esac
