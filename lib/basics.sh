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

# ends <head> <tail> <after>: of each line, a name, ": " and a text, it keeps the name and of the text the JSON string
# that follows <after>, else all of it. Of one longer than the two bounds, its head and its tail of that many bytes,
# give or take eleven: a cut leaves no half of a character, one of two to four bytes, nor of an escape of JSON, of
# which a character can take two.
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
      # The first of a pair of escapes that make one character.
      if (cut ~ /(^|[^\\])(\\\\)*\\u[dD][89abAB][0-9a-fA-F][0-9a-fA-F]$/) cut = substr(cut, 1, length(cut) - 6)
      return length(cut)
    }
    {
      name = substr($0, 1, index($0, ": ") + 1)
      text = substr($0, length(name) + 1)
      if (at = index(text, after)) {
        text = substr(text, at + length(after))
        match(text, /^([^"\\]|\\.)*/)
        text = substr(text, 1, RLENGTH)
      }
      if (length(text) > head + tail)
        text = substr(text, 1, whole(head)) " [cut: read the file] " substr(text, whole(length(text) - tail) + 1)
      print name text
    }'
}

# newest <bytes> [starts]: of lines, each a name, ": " and a text, those that fit, in their order. A text that begins
# with one of <starts>, words parted by spaces, only takes the room that the others leave; of each of the two kinds the
# last lines are taken. They come after a line that counts those left out: of those that begin so, then of the others.
newest() {
  LC_ALL=C awk -v room="$1" -v starts="${2:-}" '
    BEGIN { split(starts, start, " ") }
    {
      line[NR] = $0
      text = substr($0, index($0, ": ") + 2)
      for (one in start) if (index(text, start[one]) == 1) later[NR] = 1
    }
    END {
      for (kind = 0; kind <= 1; kind++)
        for (at = NR; at; at--) {
          if ((at in later) != kind) continue
          # One that does not fit ends its kind: what is left out of it is older than what is taken.
          if (!(kind in out) && length(line[at]) < room) { room -= length(line[at]) + 1; taken[at] = 1 }
          else out[kind]++
        }
      print out[1] + 0, out[0] + 0
      for (at = 1; at <= NR; at++) if (at in taken) print line[at]
    }'
}

one_line() {
  tr -d '\n' | plain
}
