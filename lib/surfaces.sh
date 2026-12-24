# Where a conversation can be opened with its prompt written and not sent. One link for each
# surface that documents one: a new surface is a new line of link_on, and nothing else.
# https://code.claude.com/docs/en/deep-links and /vs-code-settings
SURFACES='vscode or terminal'

# encoded <text>: every byte percent-encoded, which any part of a link accepts.
encoded() {
  printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g'
}

# link_on <surface> <prompt> <folder>: the link that opens it there. False for a surface not known.
# A tab of VS Code opens in the focused window, whose folder it takes: its link names none.
link_on() {
  case $1 in
    vscode) printf 'vscode://anthropic.claude-code/open?prompt=%s\n' "$(encoded "$2")" ;;
    terminal) printf 'claude-cli://open?cwd=%s&q=%s\n' "$(encoded "$3")" "$(encoded "$2")" ;;
    *) return 1 ;;
  esac
}

# The command of this system that opens a link.
open_link() {
  case $(uname) in
    Darwin) open "$1" ;;
    *) xdg-open "$1" ;;
  esac
}
