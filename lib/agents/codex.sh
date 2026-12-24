# Codex. https://learn.chatgpt.com/docs/hooks.md
# The id that its shell holds rests on its source alone, codex-rs/core/src/exec_env.rs of
# https://github.com/openai/codex: no page says it, so no page of ours promises what needs it.
codex_here() {
  [ -n "${CODEX_SESSION_ID:-}" ]
}

# A hook is told the id in its input, a shell in its environment. Nothing tells a process.
codex_me() {
  if [ -n "${1:-}" ]; then
    ME=${1#*'"session_id":"'}
    ME=${ME%%\"*}
  else
    ME=${CODEX_SESSION_ID:-}
  fi
}

# Nothing that Codex tells a hook says that something will wake the conversation.
codex_wakes() {
  return 1
}

codex_call() {
  printf "\$ligamen:%s %s\n" "$1" "$2"
}
