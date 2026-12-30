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

# What an awk program knows of a message, as JSON writes it: its text without its blank start, and whether that
# begins with one of <starts>, as a relay does.
AWK_MESSAGE='
  function unblanked(text) { sub(/^( |\\[nrt])+/, "", text); return text }
  function relayed(text, start,   one) {
    text = unblanked(text)
    for (one in start) if (index(text, start[one]) == 1) return 1
    return 0
  }'

# A filter that writes its lines as the inside of a JSON string.
json_text() {
  sed 's/\\/\\\\/g; s/"/\\"/g'
}

# ends <head> <tail> <after> [mark [unblank]]: of each line, a name, ": " and a text, it keeps the name and of the text
# the inside of the JSON string that follows <after>, else all of it, written so. Of one longer than the two bounds, its head and its tail of that many bytes,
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
      } else {
        gsub(/\\/, "\\\\", text)
        gsub(/"/, "\\\"", text)
      }
      if (unblank != "") text = unblanked(text)
      if (length(text) > head + tail)
        text = substr(text, 1, whole(head)) mark substr(text, whole(length(text) - tail) + 1)
      print name text
    }'
}

# picked <room> <starts>: of the messages of a work, what a successor is told. It reads lines that begin "O " then a
# name, in the order that names the work, "F " a name said finished, "N " a name written after the note, and "M " then a
# name, ": " and the inside of a JSON string, the oldest first. A text that begins with one of <starts>, words parted by
# spaces, is a relay, and only counted. The first of the others and then the newest that fit make the first line, in
# the order of time. The second counts what it leaves out, empty when nothing; each next one, a folder with relays
# written after the note.
picked() {
  LC_ALL=C awk -v room="$1" -v starts="$2" "$AWK_MESSAGE"'
    function folder_of(name) { sub(/[^\/]*$/, "", name); return name }
    # The folders that hold what is left out: a few, then that there are more.
    function left_in(name,   dir) {
      dir = folder_of(name)
      if (dir in under) return
      under[dir] = 1
      if (++dirs <= 6) list = list (dirs == 1 ? "" : ",") "\"" dir "\""
    }
    function joined(   i, out) {
      for (i = 1; i <= n; i++) if (i in taken) out = out (out == "" ? "" : ",") item[i]
      return out
    }
    BEGIN { split(starts, start, " "); used = length("messages: []") }
    /^O / { rank[substr($0, 3)] = NR; next }
    /^F / { finished++; left_in(substr($0, 3)); next }
    /^N / { after[substr($0, 3)] = 1; next }
    /^M / {
      at = index($0, ": ")
      name = substr($0, 3, at - 3)
      text = substr($0, at + 2)
      if (relayed(text, start)) {
        relays++
        left_in(name)
        if (name in after) late[folder_of(name)]++
        next
      }
      item[++n] = "[\"" name "\",\"" text "\"]"
      named[n] = name
      if (!first || rank[name] < rank[named[first]]) first = n
    }
    END {
      if (first) { taken[first] = 1; used += length(item[first]) }
      for (i = n; i; i--) {
        if (i == first) continue
        # The first that does not fit leaves no room for an older one.
        if (used + length(item[i]) + 1 > room) break
        taken[i] = 1
        used += length(item[i]) + 1
      }
      for (j = 1; j <= n; j++) if (!(j in taken)) { older++; left_in(named[j]) }
      print "messages: [" joined() "]"
      if (relays + older + finished)
        printf "messages not shown: {\"of agents and jobs\":%d,\"older\":%d,\"said finished\":%d,\"under\":[%s%s]}\n", \
          relays, older, finished, list, (dirs > 6 ? ",\"and more\"" : "")
      else print ""
      for (dir in late) print dir " (" late[dir] " of agents and jobs)"
    }'
}

# listed <room>: of lines, each the inside of a JSON string, a JSON list of the first that fit, its last saying how many
# more there are. Nothing of no line.
listed() {
  LC_ALL=C awk -v room="$1" '
    { item = "\"" $0 "\"" }
    # Room is left for how many more there are.
    !more && used + length(item) + 1 <= room - 24 { out = out (out == "" ? "" : ",") item; used += length(item) + 1; next }
    { more++ }
    END {
      if (more) out = out (out == "" ? "" : ",") "\"and " more " more\""
      if (NR) print "[" out "]"
    }'
}

# value <key> <room>: of the JSON object read on one line, the value of that key, a list, an object or a string, whole.
# "+" when it is longer than <room>, nothing without it. A key inside a string is written with its quotes escaped, so it
# is not one.
value() {
  LC_ALL=C awk -v key="\"$1\":" -v room="$2" '
    (at = index($0, key)) {
      text = substr($0, at + length(key), room + 1)
      size = length(text)
      for (i = 1; i <= size; i++) {
        c = substr(text, i, 1)
        if (quoted) {
          if (c == "\\") i++
          else if (c == "\"") quoted = 0
        } else if (c == "\"") quoted = 1
        else if (c == "[" || c == "{") depth++
        else if (c == "]" || c == "}") depth--
        if (!quoted && !depth) break
      }
      print (i <= size && i <= room ? substr(text, 1, i) : "+")
      exit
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

one_line() {
  tr -d '\n' | plain
}
