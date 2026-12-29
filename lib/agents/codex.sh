# Codex. https://learn.chatgpt.com/docs/hooks.md
# What its shell holds rests on its source alone, codex-rs/core/src/exec_env.rs and
# codex-rs/protocol/src/shell_environment.rs of https://github.com/openai/codex: no page says it, so
# no page of ours promises what needs it. CODEX_THREAD_ID is there in every version read, from 0.100,
# and says that the shell is Codex's. CODEX_SESSION_ID, the id its hooks are told, starts at 0.148.0.
codex_here() {
  [ -n "${CODEX_THREAD_ID:-}" ]
}

# A hook is told the id in its input, a shell in its environment. Nothing tells a process.
codex_me() {
  case $1 in
    shell) ME=${CODEX_SESSION_ID:-} ;;
    hook)
      has_key "$2" '"session_id":"' || return 0
      ME=${2#*'"session_id":"'}
      ME=${ME%%\"*}
      ;;
  esac
}

# Whether its programs inherit which conversation started them was not tried on a real one.
codex_marks() {
  return 1
}

# Nothing that Codex tells a hook says that something will wake the conversation.
codex_wakes() {
  return 1
}

# Nothing is known of how Codex begins such a message.
codex_relayed() {
  :
}

# It tells no hook what was typed, and watches no file.
codex_typed_all() {
  return 1
}

codex_typed_by_a_person() {
  return 1
}

codex_child_mark() {
  echo CODEX_THREAD_ID
}

codex_watch() {
  return 1
}

codex_call() {
  printf "\$ligamen:%s %s\n" "$1" "$2"
}

codex_link() {
  case $1 in
    # https://learn.chatgpt.com/docs/reference/commands.md
    app) printf 'codex://threads/new?prompt=%s&path=%s\n' "$(encoded "$2")" "$(encoded "$3")" ;;
    *) return 1 ;;
  esac
}
