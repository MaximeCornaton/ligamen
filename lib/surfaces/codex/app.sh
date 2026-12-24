# The ChatGPT desktop app. https://learn.chatgpt.com/docs/reference/commands.md
link() {
  printf 'codex://threads/new?prompt=%s&path=%s\n' "$(encoded "$1")" "$(encoded "$2")"
}
