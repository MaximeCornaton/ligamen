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

# No page says them: read in the VS Code extension 2.1.358, which writes such a block with the message for the file it
# shows, the lines selected there, a terminal or a page that the message mentions, and a browser that is connected.
claude_editor_tags() {
  printf '%s ' ide_opened_file ide_selection terminal browser browser_instruction
}

# https://code.claude.com/docs/en/sessions#resume-by-session-id-or-name: from any folder.
claude_resume() {
  printf 'claude%s%s\n' "${1:+ --resume $1}" "${2:+ \"$2\"}"
}

# https://code.claude.com/docs/en/skills: that of a plugin is named after it.
claude_typed() { printf '/ligamen:%s\n' "$1"; }

# The skill that takes that work, with the word of the person that it has stopped.
claude_successor() {
  printf '%s %s stopped\n' "$(claude_typed continue)" "$1"
}

claude_link() {
  case $1 in
    # https://code.claude.com/docs/en/vs-code-settings: a conversation of the folder open in that window, else a
    # fresh one starts.
    vscode) printf 'vscode://anthropic.claude-code/open?%sprompt=%s\n' "${2:+session=$2&}" "$(encoded "$3")" ;;
    *) return 1 ;;
  esac
}
