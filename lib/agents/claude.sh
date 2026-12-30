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

claude_wakes() {
  has_key "$1" '"background_tasks":[{' || has_key "$1" '"session_crons":[{'
}

# No field of a hook input says who sent a message, and it was only seen that these tags begin the prompt of one that
# Claude Code writes itself. So they rank what is shown and prove nothing: a person can paste one, a tag can change,
# and a message of an unknown shape ranks as the words of a person.
claude_relayed() {
  printf '%s ' '<agent-message' '<cross-session-message' '<task-notification'
}

# https://code.claude.com/docs/en/sessions#resume-by-session-id-or-name: from any folder.
claude_resume() {
  printf 'claude --resume %s%s\n' "$1" "${2:+ \"$2\"}"
}

claude_link() {
  case $1 in
    # https://code.claude.com/docs/en/vs-code-settings: a conversation of the folder open in that window, else a
    # fresh one starts.
    vscode) printf 'vscode://anthropic.claude-code/open?session=%s&prompt=%s\n' "$2" "$(encoded "$3")" ;;
    *) return 1 ;;
  esac
}
