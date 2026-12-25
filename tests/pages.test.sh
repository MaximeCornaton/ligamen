#!/bin/sh
# What the pages say of the code, and of each other.
. "$(dirname "$0")/lib.sh"

cd "$root" || exit 1
pages=$(git ls-files -co --exclude-standard '*.md')
check 'there are pages to read' [ -n "$pages" ]

known=$(sed -n 's/^  \(hook .*\))$/\1/p' bin/ligamen | tr -d ' ')
for act in $(printf '%s\n' "$pages" | tr '\n' '\0' | xargs -0 grep -oh '`ligamen [a-z]*\|Bash(ligamen [a-z]*\|^ *ligamen [a-z]*' | sed 's/.*ligamen //' | sort -u); do
  check "an act that is named exists: $act" holds "|$known|" "|$act|"
done

for name in $(printf '%s\n' "$pages" | tr '\n' '\0' | xargs -0 grep -oh '/ligamen:[a-z]*' | sed 's/.*://' | sort -u); do
  check "a skill that is named exists: $name" [ -f "skills/$name/SKILL.md" ]
done

en=$(printf '\342\200\223') em=$(printf '\342\200\224')
for page in $pages; do
  for link in $(grep -oE '\]\([^)#]*|(href|src)="[^"#]*' "$page" | sed 's/^[^("]*[("]//' | grep -v '^[a-z]*:'); do
    check "$page leads to a file: $link" [ -e "$(dirname "$page")/$link" ]
  done
  check "$page holds no long dash" is "$(LC_ALL=C grep -cF -e "$en" -e "$em" "$page")" 0
done

check 'the changelog begins with the version of the plugin' is \
  "$(sed -n 's/^## //p' CHANGELOG.md | head -1)" "$(sed -n 's/^ *"version": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)"
done_testing
