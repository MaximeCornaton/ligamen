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

# ends <head> <tail> <after>: for each file named on stdin, its path and its text on one line: the JSON string that
# follows <after>, else all of it. Of one longer than the two bounds, its head and its tail of that many bytes, give
# or take five: a cut leaves no half of a character, one of two to four bytes, nor of an escape of JSON. False
# when a file cannot be read.
ends() {
  LC_ALL=C awk -v head="$1" -v tail="$2" -v after="$3" '
    # The bytes up to that place, short of a character or an escape that it would cut.
    function whole(place,   cut) {
      cut = substr(text, 1, place)
      if (match(cut, /([\300-\337]|[\340-\357][\200-\277]?|[\360-\367][\200-\277]?[\200-\277]?)$/))
        cut = substr(cut, 1, RSTART - 1)
      # A backslash that no other one escapes, alone or before a u that lacks some of its four digits.
      if (cut ~ /(^|[^\\])(\\\\)*\\(u[0-9a-fA-F]?[0-9a-fA-F]?[0-9a-fA-F]?)?$/) {
        match(cut, /\\(u[0-9a-fA-F]*)?$/)
        cut = substr(cut, 1, RSTART - 1)
      }
      return length(cut)
    }
    {
      path = $0
      text = ""
      while ((got = (getline line < path)) > 0) text = text (text == "" ? "" : " ") line
      close(path)
      if (got < 0) exit 1
      if (at = index(text, after)) {
        text = substr(text, at + length(after))
        match(text, /^([^"\\]|\\.)*/)
        text = substr(text, 1, RLENGTH)
      }
      if (length(text) > head + tail)
        text = substr(text, 1, whole(head)) " [cut: read the file] " substr(text, whole(length(text) - tail) + 1)
      print path ": " text
    }'
}

# newest <bytes>: the last lines of a text that fit.
newest() {
  LC_ALL=C awk -v most="$1" '
    { line[NR] = $0 }
    END {
      for (at = NR; at && (most -= length(line[at]) + 1) >= 0; at--);
      while (at < NR) print line[++at]
    }'
}

one_line() {
  tr -d '\n' | plain
}
