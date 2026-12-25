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

# starts <bytes> <after>: for each file named on stdin, its path and at most that many bytes of its text on
# one line, from what follows <after>, else from its start. A cut leaves no half of a character, one of
# two to four bytes, nor of an escape of JSON.
starts() {
  LC_ALL=C awk -v most="$1" -v after="$2" '
    function whole(cut,   run, escaped) {
      if (match(cut, /([\300-\337]|[\340-\357][\200-\277]?|[\360-\367][\200-\277]?[\200-\277]?)$/))
        cut = substr(cut, 1, RSTART - 1)
      # A backslash that no other one escapes, alone or before a u that lacks some of its four digits.
      if (match(cut, /\\+(u[0-9a-fA-F]*)?$/)) {
        run = substr(cut, RSTART)
        match(run, /^\\+/)
        escaped = length(run) - RLENGTH
        if (RLENGTH % 2 && escaped < 5) cut = substr(cut, 1, length(cut) - escaped - 1)
      }
      return cut
    }
    {
      path = $0
      text = ""
      while ((getline line < path) > 0) text = text (text == "" ? "" : " ") line
      close(path)
      at = index(text, after)
      if (at) text = substr(text, at + length(after))
      if (length(text) > most) text = whole(substr(text, 1, most))
      print path ": " text
    }' | plain
}

one_line() {
  tr -d '\n' | plain
}
