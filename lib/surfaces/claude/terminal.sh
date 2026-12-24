# https://code.claude.com/docs/en/deep-links
link() {
  printf 'claude-cli://open?cwd=%s&q=%s\n' "$(encoded "$2")" "$(encoded "$1")"
}
