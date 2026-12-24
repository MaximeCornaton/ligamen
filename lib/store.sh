# Where things are kept, and the only code that writes or removes there.
# One folder per conversation, one file per fact.
umask 077
STORE=${HOME:?}/.ligamen

# A conversation id becomes a path: nothing but letters, digits and dashes.
is_id() {
  case $1 in
    '' | *[!A-Za-z0-9-]*) return 1 ;;
  esac
}

# The id of the conversation that runs this, empty outside of one.
own_id() {
  if is_id "${CLAUDE_CODE_SESSION_ID:-}"; then printf '%s\n' "$CLAUDE_CODE_SESSION_ID"; fi
}

# False for a person who keeps no history: then nothing is written.
keeps_history() {
  [ -z "${CLAUDE_CODE_SKIP_PROMPT_HISTORY:-}" ]
}

# put <folder> <name>: stdin becomes the file, whole or not at all.
put() {
  mkdir -p "$1" && part=$(mktemp "$1/.part.XXXXXX") || return 1
  cat >"$part" && mv "$part" "$1/$2" || {
    rm -f "${part:?}"
    return 1
  }
}

# drop <folder> <name>: that fact is over. No process is started when there is nothing to drop.
drop() {
  [ ! -f "$1/$2" ] || rm -f "${1:?}/${2:?}"
}

# once <file> <line>: writes the file if nobody did before. Of two callers, one wins.
once() {
  (set -C && printf '%s\n' "$2" >"$1") 2>/dev/null
}

# first_line <file>: its first line in LINE, empty without the file. No process is started.
first_line() {
  LINE=
  [ -f "$1" ] && IFS= read -r LINE <"$1"
  return 0
}

# The project of a folder: the git directory its worktrees share, else the folder itself.
project_of() (
  cd "$1" 2>/dev/null || return 1
  if shared=$(git rev-parse --git-common-dir 2>/dev/null); then cd "$shared" || return 1; fi
  pwd -P
)

here() {
  printf '%s\n' "${CLAUDE_PROJECT_DIR:-$PWD}"
}

# The start of a process, empty when it has ended or the system does not say.
start_of() {
  LC_ALL=C ps -o lstart= -p "$1" 2>/dev/null
}

# record <folder>: where this conversation is, and which process runs it.
record() {
  here | put "$1" folder
  project_of "$(here)" | put "$1" project
  case ${CLAUDE_PID:-} in
    '' | *[!0-9]*) return 0 ;;
  esac
  started=$(start_of "$CLAUDE_PID")
  [ -z "$started" ] || printf '%s\n%s\n' "$CLAUDE_PID" "$started" | put "$1" process
}

# Records only what is not known yet, and costs nothing when it is. A new process always starts
# with SessionStart, which records; this covers a plugin loaded while a conversation was open.
ensure_recorded() {
  first_line "$1/process"
  [ -f "$1/project" ] && [ "$LINE" = "${CLAUDE_PID:-}" ] || record "$1"
}

# process_of <folder>: sets PID, and RUNS to yes, no or unknown. A pid is given again to
# another process, so it counts only with the same start.
process_of() {
  PID= RUNS=unknown born=
  if [ -f "$1/process" ]; then
    { IFS= read -r PID && IFS= read -r born; } <"$1/process"
  fi
  [ -n "$born" ] || return 0
  RUNS=no
  [ "$(start_of "$PID")" != "$born" ] || RUNS=yes
}

# Folders that nothing wrote to for KEPT_DAYS go.
sweep() {
  [ -d "$STORE" ] || return 0
  find "${STORE:?}"/* -prune -type d -mtime +"${KEPT_DAYS:?}" -exec rm -rf {} + 2>/dev/null
}
