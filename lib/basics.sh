# What every layer uses.

# What the person is asked to say to go on, and what a conversation that is opened again is given to send.
GO_ON='go on'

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

# What an awk program knows of a message, as JSON writes it: its text without its blank start and without the blocks
# that an editor writes before it, whether it begins with one of <starts>, as a relay does, and where it can be cut.
AWK_MESSAGE='
  function unblanked(text) { sub(/^( |\\[nrt])+/, "", text); return text }
  # Without the blocks <tag>...</tag> at its start, every one of them, with attributes or not, and the blanks after
  # each. One that is not closed stays.
  function typed(text, tag,   one, end, at, cut) {
    do {
      cut = 0
      for (one in tag) {
        end = "</" tag[one] ">"
        if (text !~ ("^<" tag[one] "[ >]") || !(at = index(text, end))) continue
        text = unblanked(substr(text, at + length(end)))
        cut = 1
      }
    } while (cut)
    return text
  }
  function relayed(text, start,   one) {
    text = unblanked(text)
    for (one in start) if (index(text, start[one]) == 1) return 1
    return 0
  }
  # The JSON string that follows <after> in the text, else all of it.
  function string_of(text, after,   at) {
    if (!(at = index(text, after))) return text
    text = substr(text, at + length(after))
    match(text, /^([^"\\]|\\.)*/)
    return substr(text, 1, RLENGTH)
  }
  # How many bytes of the text stand up to that place, short of a character or an escape that it would cut.
  function whole(text, place,   cut) {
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
  }'

# The most lines that are only a tag that a name passes over: a paste is put under one, or a few.
TAG_LINES=5

# What a message, as the agent sent it, names a work by: the first line of the text after <field>, its blank start, the
# blocks of <tag> and, TAG_LINES at most, the lines that are only an opening tag apart, when more follows, cut to <bytes>.
# Empty without such a field, or when it begins with one of <start>, as a relay does. What JSON escapes is written back,
# but a character written by its number stays so: it cannot move a cursor. What turns a line around, U+061C, U+200E,
# U+200F, U+202A to U+202E and U+2066 to U+2069, is taken out.
AWK_NAME='
  function name_in(message, field, bytes, start, tag,   text, rest, passed, name, escaped) {
    if (!index(message, field)) return ""
    text = typed(unblanked(string_of(message, field)), tag)
    if (relayed(text, start)) return ""
    for (passed = 0; passed < '"$TAG_LINES"' && match(text, /^<[A-Za-z][A-Za-z0-9_-]*( ([^>\\]|\\[^nr])*)?>\\[nr]/); passed++) {
      rest = unblanked(substr(text, RLENGTH + 1))
      if (rest == "") break
      text = rest
    }
    if (length(text) > bytes) text = substr(text, 1, whole(text, bytes)) "..."
    while (match(text, /\\./)) {
      escaped = substr(text, RSTART + 1, 1)
      name = name substr(text, 1, RSTART - 1)
      text = escaped ~ /[nr]/ ? "" : substr(text, RSTART + 2)
      if (escaped == "t") name = name " "
      else if (escaped == "u") name = name "\\u"
      else if (escaped !~ /[nr]/) name = name escaped
    }
    name = name text
    gsub(/\330\234|\342\200[\216\217\252-\256]|\342\201[\246-\251]/, "", name)
    return name
  }'

# typed_in <input> <field> <tags, words parted by spaces>: the whole text that was typed, see typed. An input is one line.
typed_in() {
  printf '%s\n' "$1" | LC_ALL=C awk -v field="$2" -v tags="$3" "$AWK_MESSAGE"'
    BEGIN { split(tags, tag, " ") }
    { print typed(string_of($0, field), tag) }'
}

# ends <head> <tail> <after>: of each line, a name, ": " and a text, it keeps the name and of the text the JSON string
# that follows <after>, else all of it. Of one longer than the two bounds, its head and its tail of that many bytes,
# give or take eleven: a cut leaves no half of a character, one of two to four bytes, nor of an escape of JSON, of
# which a character can take two. A mark stands where it was cut.
ends() {
  LC_ALL=C awk -v head="$1" -v tail="$2" -v after="$3" "$AWK_MESSAGE"'
    {
      name = substr($0, 1, index($0, ": ") + 1)
      text = string_of(substr($0, length(name) + 1), after)
      if (length(text) > head + tail)
        text = substr(text, 1, whole(text, head)) " [cut: read the file] " substr(text, whole(text, length(text) - tail) + 1)
      print name text
    }'
}

# newest <bytes> <starts>: of lines, each a name, ": " and a text, the last ones that fit, in their order, none whose
# text begins with one of <starts>, words parted by spaces.
newest() {
  LC_ALL=C awk -v room="$1" -v starts="$2" "$AWK_MESSAGE"'
    BEGIN { split(starts, start, " ") }
    !relayed(substr($0, index($0, ": ") + 2), start) { line[++n] = $0 }
    END {
      # The first that does not fit leaves no room for another.
      for (first = n + 1; first > 1 && (room -= length(line[first - 1]) + 1) >= 0;) first--
      for (at = first; at <= n; at++) print line[at]
    }'
}

one_line() {
  tr -d '\n' | plain
}

# quoted <text>: as one word of a shell, whatever it holds.
quoted() {
  printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"
}

# grouped: of lines "heading<tab>line", each heading once, with a capital, then its lines, in the order first met.
grouped() {
  LC_ALL=C awk -F '\t' '
    !($1 in lines) { order[++n] = $1 }
    { lines[$1] = lines[$1] substr($0, length($1) + 2) "\n" }
    END { for (at = 1; at <= n; at++)
      printf "%s%s:\n%s", toupper(substr(order[at], 1, 1)), substr(order[at], 2), lines[order[at]] }'
}
