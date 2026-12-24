# https://code.claude.com/docs/en/vs-code-settings
# A tab in the focused window of VS Code, so the link names no folder.
link() {
  printf 'vscode://anthropic.claude-code/open?prompt=%s\n' "$(encoded "$1")"
}
