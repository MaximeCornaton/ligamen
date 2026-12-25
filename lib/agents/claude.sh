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
