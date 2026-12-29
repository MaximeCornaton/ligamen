# Claude Code. https://code.claude.com/docs/en/hooks
claude_here() {
  [ -n "${CLAUDE_CODE_SESSION_ID:-}" ]
}

# The environment says it all, in a hook too. Nothing is kept for a person who keeps no history.
claude_me() {
  ME=${CLAUDE_CODE_SESSION_ID:-}
  [ -z "${CLAUDE_CODE_SKIP_PROMPT_HISTORY:-}" ] || ME=
  MY_PROCESS=${CLAUDE_PID:-$MY_PROCESS}
  MY_FOLDER=${CLAUDE_PROJECT_DIR:-$MY_FOLDER}
}

claude_marks() {
  printf 'CLAUDE_CODE_SESSION_ID=%s\n' "$1"
}

# A task that only waits for the others to pause does not count: it reads and says, and the note stands. One task
# more than it has such waits, told by what parts two of them, and it will wake.
claude_wakes() {
  ! has_key "$1" '"session_crons":[{' || return 0
  has_key "$1" '"background_tasks":[{' || return 1
  tasks=${1#*'"background_tasks":['}
  [ "$(($(times_in "$tasks" '},{"') + 1))" -gt "$(times_in "$tasks" '"command":"ligamen wait"')" ]
}

# No field of a hook input says who sent a message, and it was only seen that these tags begin the prompt of one that
# Claude Code writes itself. So they rank what is shown and prove nothing: a person can paste one, a tag can change,
# and a message of an unknown shape ranks as the words of a person.
claude_relayed() {
  printf '%s ' '<agent-message' '<cross-session-message' '<task-notification'
}

# The matcher of the hook has kept the command of the pause only.
claude_typed_all() {
  has_key "$1" '"command_args":"all"'
}

claude_child_mark() {
  echo CLAUDE_CODE_CHILD_SESSION
}

# The word of who started it: the window's client gives it, or Claude Code sets it for its hooks, `cli` in a
# terminal and `sdk-cli` under -p. No page names it: an unknown word asks nobody. One started by an agent can hold
# the word of its parent, so the mark of a child is looked for, in what the process was given: its hooks always
# have it. Read in 2.1.290.
claude_typed_by_a_person() {
  case ${CLAUDE_CODE_ENTRYPOINT:-} in
    cli | claude-vscode | claude-desktop | claude-desktop-3p) started_by_no_agent "$MY_PROCESS" ;;
    *) return 1 ;;
  esac
}

claude_watch() {
  printf '"watchPaths":["%s"]' "$(json_text "$1")"
}

claude_call() {
  printf '/ligamen:%s %s\n' "$1" "$2"
}

claude_link() {
  case $1 in
    # https://code.claude.com/docs/en/vs-code-settings
    vscode) printf 'vscode://anthropic.claude-code/open?prompt=%s\n' "$(encoded "$2")" ;;
    # https://code.claude.com/docs/en/deep-links
    terminal) printf 'claude-cli://open?cwd=%s&q=%s\n' "$(encoded "$3")" "$(encoded "$2")" ;;
    *) return 1 ;;
  esac
}
