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

# https://learn.chatgpt.com/docs/developer-commands.md
codex_resume() {
  printf 'codex resume %s\n' "$1"
}

# By its name, since no page of Codex says what is typed.
codex_typed() { printf 'the skill ligamen:%s\n' "$1"; }

# As our pages write it, on no page of Codex: a message written otherwise is read as work.
codex_skill() {
  case $1 in '$ligamen:'*) SKILL=${1#*:} ;; *) return 1 ;; esac
}

# None, by design: a conversation of Codex gets its own line only. A link of its app writes a prompt in a new chat,
# codex://threads/new?prompt= of https://learn.chatgpt.com/docs/reference/commands.md, but that a skill written there
# takes a work was never shown.
codex_successor() {
  return 1
}

codex_link() {
  case $1 in
    # https://learn.chatgpt.com/docs/reference/commands.md: the link of a chat takes no prompt.
    app) printf 'codex://threads/%s\n' "$2" ;;
    *) return 1 ;;
  esac
}
