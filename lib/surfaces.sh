# The port "surface": how a new conversation of an agent is opened in one software, its prompt written
# and not sent. One file for each, lib/surfaces/<agent>/<name>.sh, that defines link <prompt> <folder>.
# Only a software that documents such a link has one.

# encoded <text>: every byte percent-encoded, which any part of a link accepts.
encoded() {
  printf %s "$1" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g'
}

# link_on <agent> <surface> <prompt> <folder>: false for a surface that the agent does not have.
link_on() (
  is_id "$2" && [ -f "$LIB/surfaces/$1/$2.sh" ] || return
  . "$LIB/surfaces/$1/$2.sh"
  link "$3" "$4"
)

open_link() {
  case $(uname) in
    Darwin) open "$1" ;;
    *) xdg-open "$1" ;;
  esac
}
