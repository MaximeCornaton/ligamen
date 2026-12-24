# What every link that opens a conversation shares. Each agent writes its own, see lib/agents.sh.

# encoded <text>: every byte percent-encoded, which any part of a link accepts.
encoded() {
  printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g'
}

open_link() {
  case $(uname) in
    Darwin) open "$1" ;;
    *) xdg-open "$1" ;;
  esac
}
