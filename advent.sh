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

# Colours: plain ANSI codes, which macOS/Linux terminals, Windows Terminal and Git Bash all understand.
# Switched off when the output isn't a terminal, when NO_COLOR is set (no-color.org) or TERM=dumb.
if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-}" != dumb ]]; then
  BOLD=$'\e[1m' DIM=$'\e[2m' RED=$'\e[31m' GREEN=$'\e[32m' YELLOW=$'\e[33m' CYAN=$'\e[36m' RESET=$'\e[0m'
else
  BOLD="" DIM="" RED="" GREEN="" YELLOW="" CYAN="" RESET=""
fi
ok()     { echo "${GREEN}✓${RESET} $*"; }
fail()   { echo "${RED}✗${RESET} $*"; }
hint()   { echo "${DIM}$*${RESET}"; }
# option KEY "description" — one menu line; OPTION_WIDTH pads the keys so descriptions line up.
option() { printf "  %s%-${OPTION_WIDTH:-7}s%s  %s\n" "$CYAN$BOLD" "[$1]" "$RESET" "$2"; }
# choice "run your solution" — a one-key menu line, with the key (first letter) inline: [r]un your solution
choice() { printf '  %s[%s]%s%s\n' "$CYAN$BOLD" "${1:0:1}" "$RESET" "${1:1}"; }
# ask VAR "Question" "[choices]" — read an answer, showing the question in bold. Exits on Ctrl-D.
ask() {
  local prompt="${BOLD}$2${RESET}"; [[ -n "${3:-}" ]] && prompt+=" ${DIM}$3${RESET}"
  read -rp "$prompt " "$1" || { echo; exit 0; }
}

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

# "1 line" / "2012 lines": the number of lines readInput() gives you (trailing blank lines don't count)
lines() { local n; n=$(awk 'length { last = NR } END { print last + 0 }' "$1"); [[ "$n" == 1 ]] && echo "1 line" || echo "$n lines"; }

session() {
  local s="${AOC_SESSION:-}"
  [[ -z "$s" && -f .aoc-session ]] && s=$(tr -d '[:space:]' < .aoc-session)
  echo "$s"
}

# ── Steps (shared by the guided flow and the subcommands) ──────────────────────────────

create_file() {
  mkdir -p "$(dirname "$src")"
  sed -e "s/dayXX/day$dd/" -e "s/DAY = N/DAY = $day/" template/DayXX.kt > "$src"
  ok "Created $src"
}

open_url() {
  if [[ "$(uname)" == Darwin ]]; then open "$1"
  elif command -v xdg-open >/dev/null; then xdg-open "$1" >/dev/null 2>&1
  else hint "Open $1 in your browser."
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
  [[ -n "$ij" ]] || { fail "Couldn't find IntelliJ IDEA."; return 1; }
  if [[ "$ij" == *.app ]]; then open -na "$ij" --args "$PWD" "$@"
  else nohup "$ij" "$PWD" "$@" >/dev/null 2>&1 &
  fi
  ok "Opening in IntelliJ"
}

do_fetch() {
  local s; s=$(session)
  if [[ -z "$s" ]]; then
    if [[ -s "$input" ]]; then
      echo "No session cookie, but $input already has the puzzle input ($(lines "$input")) — left it alone."
    elif [[ -e "$input" ]]; then
      echo "No session cookie — $input exists but is still empty, paste the puzzle input there."
    else
      touch "$input"
      echo "No session cookie (.aoc-session or \$AOC_SESSION) — created empty $input, paste the puzzle input there."
    fi
    return 0
  fi
  local tmp status; tmp=$(mktemp)
  status=$(curl -sS -o "$tmp" -w '%{http_code}' \
    -A "${AOC_USER_AGENT:-personal advent-of-code input fetcher (curl)}" \
    -b "session=$s" "$url/input")
  if [[ "$status" == 200 ]]; then
    mv "$tmp" "$input"; ok "Saved $input ($(lines "$input"))"
  else
    fail "Could not download the input (HTTP $status): $(head -c 200 "$tmp")"; rm -f "$tmp"; return 1
  fi
}

do_paste() {
  local text
  text=$(clipboard) || { fail "No clipboard tool found (pbpaste, wl-paste, xclip or xsel) — paste the puzzle input into $input yourself."; return 1; }
  if [[ -z "$text" ]]; then fail "Your clipboard is empty — copy the input page first."; return 1; fi
  printf '%s\n' "$text" > "$input"
  ok "Saved your clipboard to $input ($(lines "$input"))"
}

do_run() {
  [[ -e "$src" ]] || { fail "Day $day doesn't exist yet — run ./advent.sh create $day first."; return 1; }
  # Show the program's output (and compile errors / exceptions), but not Gradle's FAILURE boilerplate.
  # Answers are highlighted, errors shown in red.
  ./gradlew -q --console=plain run -Pday="$day" 2>&1 | sed -u -E \
    -e '/^FAILURE: Build failed/,$d' \
    -e "s/^⭐.*/${BOLD}${YELLOW}&${RESET}/" \
    -e "s/^(e: |Exception in thread ).*/${RED}&${RESET}/"
}

do_create() {
  if [[ -e "$src" ]]; then echo "$src already exists"; else create_file; fi
  if [[ -s "$input" ]]; then echo "$input already present"; else do_fetch; fi
  open_url "$url"
}

# ── Guided flow ────────────────────────────────────────────────────────────────────────

# confirm "Question?" — Enter means yes.
confirm() {
  local a; ask a "$1" "[Y/n]"
  [[ -z "$a" || "$a" =~ ^[Yy] ]]
}

ask_day() {
  local a=""
  until [[ "$a" =~ ^[0-9]+$ ]] && (( 10#$a >= 1 && 10#$a <= 25 )); do
    ask a "Which day do you want to work on?" "(1-25)"
  done
  set_day "$a"
}

choose_day() {
  local t a; t=$(today)
  [[ -n "$t" ]] || { ask_day; return; }
  while true; do
    ask a "Work on today's puzzle (day $t)?" "[Y/n, or type another day's number]"
    case "$a" in
      "" | [Yy]*) set_day "$t"; return ;;
      [Nn]*)      ask_day; return ;;
      *) if [[ "$a" =~ ^[0-9]+$ ]] && (( 10#$a >= 1 && 10#$a <= 25 )); then set_day "$a"; return; fi
         hint "Type y, n, or a day number from 1 to 25." ;;
    esac
  done
}

step_solution_file() {
  if [[ -e "$src" ]]; then ok "Solution file: $src"; return; fi
  if confirm "Create your solution file $src?"; then
    create_file
  else
    hint "OK — come back when you want to start day $day."; exit 0
  fi
}

paste_input() {
  if confirm "Open the puzzle input page ($url/input) in your browser?"; then open_url "$url/input"; fi
  local a
  while true; do
    ask a "Select all on that page and copy it, then press Enter to save it" "(or s to skip)"
    [[ "$a" == [Ss]* ]] && { hint "Skipped — press f later to fetch it."; return; }
    do_paste && return || true
  done
}

# Gets the puzzle input on request: download it when there's a session cookie, otherwise paste it.
fetch_input() {
  if [[ -n "$(session)" ]]; then do_fetch && return; hint "Let's paste it instead."; fi
  paste_input
}

step_input() {
  if [[ -s "$input" ]]; then ok "Puzzle input: $input ($(lines "$input"))"; return; fi

  local has_session=""; [[ -n "$(session)" ]] && has_session=1
  echo
  echo "${BOLD}How do you want to get the puzzle input?${RESET}"
  if [[ -n "$has_session" ]]; then
    option Enter "download it (uses your session cookie)"
    option p     "paste it from the website yourself"
  else
    option Enter "paste it from the website yourself"
  fi
  option s "skip for now"
  [[ -n "$has_session" ]] || hint "  Tip: put your adventofcode.com session cookie in .aoc-session to enable downloading."

  local a
  while true; do
    ask a ">" ""
    case "$a" in
      "")    if [[ -n "$has_session" ]]; then do_fetch && return; hint "Let's paste it instead."; fi
             paste_input; return ;;
      [Pp]*) paste_input; return ;;
      [Ss]*) hint "Skipped — press f later to fetch it."; return ;;
      *)     hint "Press Enter, p or s." ;;
    esac
  done
}

run_loop() {
  local has_intellij="" key
  [[ -n "$(find_intellij)" ]] && has_intellij=1
  echo
  echo "${BOLD}Ready! What would you like to do?${RESET}"
  choice "run your solution"
  [[ -n "$has_intellij" ]] && choice "open your solution in IntelliJ"
  choice "view the puzzle in your web browser"
  choice "fetch the puzzle input"
  choice "quit"
  while true; do
    printf '%s ' "${BOLD}>${RESET}"
    IFS= read -rsn1 key || { echo; exit 0; }   # a single keypress, no Enter needed
    [[ -z "$key" ]] && { echo; continue; }      # Enter on its own: just a fresh prompt
    echo "$key"
    case "$key" in
      [Rr]) do_run || true ;;
      [Oo]) if [[ -n "$has_intellij" ]]; then open_intellij "$PWD/$src" || true
            else hint "IntelliJ isn't installed (or couldn't be found)."; fi ;;
      [Vv]) open_url "$url" ;;
      [Ff]) fetch_input ;;
      [Qq]) exit 0 ;;
      *)    hint "Press one of the keys above." ;;
    esac
  done
}

guided() {
  echo "🎄 ${BOLD}${GREEN}Advent of Code ${RED}$YEAR${RESET}"
  choose_day
  echo
  echo "${YELLOW}${BOLD}── Day $day ──${RESET}"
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
