# What every layer uses.

# fail <why>: says it and is false.
fail() {
  printf 'Ligamen: %s\n' "$1" >&2
  return 1
}

# has_key <input> <text>: whether the input holds that text as JSON. A quote inside a string is
# escaped, so a text that starts with a key is never one that somebody wrote. Assumed, since no page
# says it: an agent writes its inputs without spaces, as every one that was looked at.
has_key() {
  case $1 in *"$2"*) return 0 ;; esac
  return 1
}

# A filter that keeps the lines of a text and takes from each what moves a cursor or makes a column: the
# control characters, those of two bytes too, U+0080 to U+009F.
plain() {
  LC_ALL=C tr -d '\000-\011\013-\037\177' |
    LC_ALL=C sed -e :again -e "s/$(printf '\302')[$(printf '\200')-$(printf '\237')]//" -e 't again'
}

one_line() {
  tr -d '\n' | plain
}
