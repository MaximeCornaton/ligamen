# Where a new conversation can be opened with its prompt written and not sent: one link for each
# surface that documents one. Another surface is another line of link_on, and nothing else.
# https://code.claude.com/docs/en/deep-links and https://code.claude.com/docs/en/vs-code-settings

# encoded <text>: every byte percent-encoded, which any part of a link accepts.
encoded() {
  printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g'
}

# link_on <surface> <prompt> <folder>: false for a surface not known. VS Code opens a tab in its
# focused window, so that link names no folder.
link_on() {
  case $1 in
    vscode) printf 'vscode://anthropic.claude-code/open?prompt=%s\n' "$(encoded "$2")" ;;
    terminal) printf 'claude-cli://open?cwd=%s&q=%s\n' "$(encoded "$3")" "$(encoded "$2")" ;;
    *) return 1 ;;
  esac
}

open_link() {
  case $(uname) in
    Darwin) open "$1" ;;
    *) xdg-open "$1" ;;
  esac
}
