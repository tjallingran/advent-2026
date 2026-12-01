#!/usr/bin/env bash
# Advent of Code 2026 helper.
#   ./advent.sh                guided: pick a day, set it up step by step, then run it as often as you like
#   ./advent.sh create [day]   scaffold src/main/kotlin/dayNN/DayNN.kt, fetch the input, view the puzzle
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

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

# Today's puzzle number during December (US Eastern time), empty otherwise.
today() {
  if [[ "$(TZ=America/New_York date +%Y%m)" == "${YEAR}12" ]]; then
    echo $((10#$(TZ=America/New_York date +%d)))
  fi
}

set_day() {
  day=$((10#$1)); dd=$(printf '%02d' "$day")
  src="src/main/kotlin/day$dd/Day$dd.kt"; input="inputs/day$dd.txt"
  url="https://adventofcode.com/$YEAR/day/$day"
}

lines() { wc -l < "$1" | tr -d ' '; }

session() {
  local s="${AOC_SESSION:-}"
  [[ -z "$s" && -f .aoc-session ]] && s=$(tr -d '[:space:]' < .aoc-session)
  echo "$s"
}

# ── Steps (shared by the guided flow and the subcommands) ──────────────────────────────

create_file() {
  mkdir -p "$(dirname "$src")"
  sed -e "s/dayXX/day$dd/" -e "s/DAY = N/DAY = $day/" template/DayXX.kt > "$src"
  echo "✓ Created $src"
}

open_url() {
  if [[ "$(uname)" == Darwin ]]; then open "$1"
  elif command -v xdg-open >/dev/null; then xdg-open "$1" >/dev/null 2>&1
  else echo "Open $1 in your browser."
  fi
}

clipboard() {
  if command -v pbpaste >/dev/null; then pbpaste
  elif command -v wl-paste >/dev/null; then wl-paste --no-newline
  elif command -v xclip >/dev/null; then xclip -selection clipboard -o
  elif command -v xsel >/dev/null; then xsel --clipboard --output
  else return 1
  fi
}

# How to launch IntelliJ here: the `idea` command, a JetBrains Toolbox script, or the macOS app. Empty if none.
find_intellij() {
  local c
  for c in "$(command -v idea || true)" \
           "$HOME/Library/Application Support/JetBrains/Toolbox/scripts/idea" \
           "$HOME/.local/share/JetBrains/Toolbox/scripts/idea"; do
    [[ -n "$c" && -x "$c" ]] && { echo "$c"; return; }
  done
  for c in "/Applications/IntelliJ IDEA"*.app "$HOME/Applications/IntelliJ IDEA"*.app; do
    [[ -d "$c" ]] && { echo "$c"; return; }
  done
  return 0
}

# Opens the project in IntelliJ, plus any files given.
open_intellij() {
  local ij; ij=$(find_intellij)
  [[ -n "$ij" ]] || { echo "✗ Couldn't find IntelliJ IDEA."; return 1; }
  if [[ "$ij" == *.app ]]; then open -na "$ij" --args "$PWD" "$@"
  else nohup "$ij" "$PWD" "$@" >/dev/null 2>&1 &
  fi
  echo "✓ Opening in IntelliJ"
}

do_fetch() {
  local s; s=$(session)
  if [[ -z "$s" ]]; then
    if [[ -s "$input" ]]; then
      echo "No session cookie, but $input already has your input ($(lines "$input") lines) — left it alone."
    elif [[ -e "$input" ]]; then
      echo "No session cookie — $input exists but is still empty, paste your input there."
    else
      touch "$input"
      echo "No session cookie (.aoc-session or \$AOC_SESSION) — created empty $input, paste your input there."
    fi
    return 0
  fi
  local tmp status; tmp=$(mktemp)
  status=$(curl -sS -o "$tmp" -w '%{http_code}' \
    -A "${AOC_USER_AGENT:-personal advent-of-code input fetcher (curl)}" \
    -b "session=$s" "$url/input")
  if [[ "$status" == 200 ]]; then
    mv "$tmp" "$input"; echo "✓ Saved $input ($(lines "$input") lines)"
  else
    echo "✗ Could not download the input (HTTP $status): $(head -c 200 "$tmp")"; rm -f "$tmp"; return 1
  fi
}

do_paste() {
  local text
  text=$(clipboard) || { echo "✗ No clipboard tool found (pbpaste, wl-paste, xclip or xsel) — paste your input into $input yourself."; return 1; }
  if [[ -z "$text" ]]; then echo "✗ Your clipboard is empty — copy the input page first."; return 1; fi
  printf '%s\n' "$text" > "$input"
  echo "✓ Saved your clipboard to $input ($(lines "$input") lines)"
}

do_run() {
  [[ -e "$src" ]] || { echo "✗ Day $day doesn't exist yet — run ./advent.sh create $day first."; return 1; }
  # Show the program's output (and compile errors / exceptions), but not Gradle's FAILURE boilerplate.
  ./gradlew -q --console=plain run -Pday="$day" 2>&1 | sed -u '/^FAILURE: Build failed/,$d'
}

do_create() {
  if [[ -e "$src" ]]; then echo "$src already exists"; else create_file; fi
  if [[ -s "$input" ]]; then echo "$input already present"; else do_fetch; fi
  open_url "$url"
}

# ── Guided flow ────────────────────────────────────────────────────────────────────────

# confirm "Question?" — Enter means yes.
confirm() {
  local a; read -rp "$1 [Y/n] " a || { echo; exit 0; }
  [[ -z "$a" || "$a" =~ ^[Yy] ]]
}

ask_day() {
  local a=""
  until [[ "$a" =~ ^[0-9]+$ ]] && (( 10#$a >= 1 && 10#$a <= 25 )); do
    read -rp "Which day do you want to work on? (1-25) " a || { echo; exit 0; }
  done
  set_day "$a"
}

choose_day() {
  local t a; t=$(today)
  [[ -n "$t" ]] || { ask_day; return; }
  while true; do
    read -rp "Work on today's puzzle (day $t)? [Y/n, or type another day's number] " a || { echo; exit 0; }
    case "$a" in
      "" | [Yy]*) set_day "$t"; return ;;
      [Nn]*)      ask_day; return ;;
      *) if [[ "$a" =~ ^[0-9]+$ ]] && (( 10#$a >= 1 && 10#$a <= 25 )); then set_day "$a"; return; fi
         echo "Type y, n, or a day number from 1 to 25." ;;
    esac
  done
}

step_solution_file() {
  if [[ -e "$src" ]]; then echo "✓ Solution file: $src"; return; fi
  if confirm "Create your solution file $src?"; then
    create_file
    if [[ -n "$(find_intellij)" ]] && confirm "Open it in IntelliJ?"; then open_intellij "$PWD/$src"; fi
    if confirm "View the puzzle in your browser?"; then open_url "$url"; fi
  else
    echo "OK — come back when you want to start day $day."; exit 0
  fi
}

paste_input() {
  if confirm "Open your input page ($url/input) in the browser?"; then open_url "$url/input"; fi
  local a
  while true; do
    read -rp "Select all on that page and copy it, then press Enter to save it — or type s to skip: " a || { echo; exit 0; }
    [[ "$a" == [Ss]* ]] && { echo "Skipped — press p later to paste it."; return; }
    do_paste && return || true
  done
}

step_input() {
  if [[ -s "$input" ]]; then echo "✓ Puzzle input: $input ($(lines "$input") lines)"; return; fi

  local has_session=""; [[ -n "$(session)" ]] && has_session=1
  echo
  echo "Every player gets their own puzzle input. How do you want to get yours?"
  if [[ -n "$has_session" ]]; then
    echo "  [Enter]  download it (uses your session cookie)"
    echo "  [p]      paste it from the website yourself"
  else
    echo "  [Enter]  paste it from the website yourself"
  fi
  echo "  [s]      skip for now"
  [[ -n "$has_session" ]] || echo "  (Tip: put your adventofcode.com session cookie in .aoc-session to enable downloading.)"

  local a
  while true; do
    read -rp "> " a || { echo; exit 0; }
    case "$a" in
      "")    if [[ -n "$has_session" ]]; then do_fetch && return; echo "Let's paste it instead."; fi
             paste_input; return ;;
      [Pp]*) paste_input; return ;;
      [Ss]*) echo "Skipped — press p later to paste it."; return ;;
      *)     echo "Press Enter, p or s." ;;
    esac
  done
}

run_loop() {
  echo
  echo "Ready! Write your solution in $src, then:"
  echo "  [Enter]  run day $day (again)"
  echo "  [v]      view the puzzle (part 2 appears there once you've solved part 1)"
  echo "  [p]      paste your puzzle input from the clipboard"
  [[ -n "$(find_intellij)" ]] && echo "  [i]      open day $day in IntelliJ"
  echo "  [q]      quit"
  local a
  while read -rp "> " a; do
    case "$a" in
      "")    do_run || true ;;
      [Vv]*) open_url "$url" ;;
      [Pp]*) do_paste || true ;;
      [Ii]*) open_intellij "$PWD/$src" || true ;;
      [Qq]*) exit 0 ;;
      *)     echo "Press Enter to run, or one of the letters above." ;;
    esac
  done
  echo
}

guided() {
  echo "🎄 Advent of Code $YEAR"
  choose_day
  echo
  echo "── Day $day ──"
  step_solution_file
  step_input
  run_loop
}

# ── Entry point ────────────────────────────────────────────────────────────────────────

cmd=${1:-}
if [[ -z "$cmd" ]]; then guided; exit 0; fi
d=${2:-$(today)}
[[ "$d" =~ ^[0-9]+$ ]] || usage
set_day "$d"

case "$cmd" in
  create) do_create ;;
  fetch)  do_fetch ;;
  paste)  do_paste ;;
  run)    do_run ;;
  *)      echo "Unknown command: $cmd"; usage ;;
esac
