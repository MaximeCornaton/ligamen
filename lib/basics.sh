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

# times_in <text> <part>: how many times it holds it.
times_in() (
  rest=$1 found=0
  while :; do
    case $rest in *"$2"*) ;; *) break ;; esac
    rest=${rest#*"$2"} found=$((found + 1))
  done
  echo "$found"
)

# A filter that keeps the lines of a text and takes from each what moves a cursor or makes a column: the
# control characters, those of two bytes too, U+0080 to U+009F.
plain() {
  LC_ALL=C tr -d '\000-\011\013-\037\177' |
    LC_ALL=C sed -e :again -e "s/$(printf '\302')[$(printf '\200')-$(printf '\237')]//" -e 't again'
}

# What an awk program knows of a message, as JSON writes it: its text without its blank start, and whether that
# begins with one of <starts>, as a relay does.
AWK_MESSAGE='
  function unblanked(text) { sub(/^( |\\[nrt])+/, "", text); return text }
  function relayed(text, start,   one) {
    text = unblanked(text)
    for (one in start) if (index(text, start[one]) == 1) return 1
    return 0
  }'

# ends <head> <tail> <after> [mark [unblank]]: of each line, a name, ": " and a text, it keeps the name and of the text the JSON string
# that follows <after>, else all of it. Of one longer than the two bounds, its head and its tail of that many bytes,
# give or take eleven: a cut leaves no half of a character, one of two to four bytes, nor of an escape of JSON, of
# which a character can take two. The mark stands where it was cut. With <unblank>, the blank start goes before the cut.
ends() {
  LC_ALL=C awk -v head="$1" -v tail="$2" -v after="$3" -v mark="${4:- [cut: read the file] }" -v unblank="${5:-}" "$AWK_MESSAGE"'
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
      if (unblank != "") text = unblanked(text)
      if (length(text) > head + tail)
        text = substr(text, 1, whole(head)) mark substr(text, whole(length(text) - tail) + 1)
      print name text
    }'
}

# newest <bytes> [starts]: of lines, each a name, ": " and a text, the last ones that fit, in their order. Those whose
# text begins with one of <starts>, words parted by spaces, are taken only once all the others are.
newest() {
  LC_ALL=C awk -v room="$1" -v starts="${2:-}" "$AWK_MESSAGE"'
    BEGIN { split(starts, start, " ") }
    {
      line[NR] = $0
      text = substr($0, index($0, ": ") + 2)
      if (relayed(text, start)) later[NR] = 1
    }
    END {
      # The first that does not fit leaves no room for another.
      for (kind = 0; kind <= 1; kind++)
        for (at = NR; at && room >= 0; at--)
          if ((at in later) == kind && (room -= length(line[at]) + 1) >= 0) taken[at] = 1
      for (at = 1; at <= NR; at++) if (at in taken) print line[at]
    }'
}

# opening <starts>: of lines, each a name, ": " and the inside of a JSON string, the first line of the first text that
# begins with none of <starts>, words parted by spaces, its blank start apart. What JSON escapes is written back, but a
# character written by its number stays so: it cannot move a cursor. What turns a line around, U+061C, U+200E,
# U+200F, U+202A to U+202E and U+2066 to U+2069, is taken out.
opening() {
  LC_ALL=C awk -v starts="$1" "$AWK_MESSAGE"'
    BEGIN { split(starts, start, " ") }
    named != "" { next }
    {
      text = unblanked(substr($0, index($0, ": ") + 2))
      if (relayed(text, start)) next
      while (match(text, /\\./)) {
        escaped = substr(text, RSTART + 1, 1)
        named = named substr(text, 1, RSTART - 1)
        text = escaped ~ /[nr]/ ? "" : substr(text, RSTART + 2)
        if (escaped == "t") named = named " "
        else if (escaped == "u") named = named "\\u"
        else if (escaped !~ /[nr]/) named = named escaped
      }
      named = named text
    }
    END {
      gsub(/\330\234|\342\200[\216\217\252-\256]|\342\201[\246-\251]/, "", named)
      if (named != "") print named
    }'
}

# json_text <text>: as the inside of a JSON string, for one that holds no control character, as a path.
json_text() {
  case $1 in
    *[\\\"]*) printf %s "$1" | sed 's/[\\"]/\\&/g' ;;
    *) printf %s "$1" ;;
  esac
}

one_line() {
  tr -d '\n' | plain
}
