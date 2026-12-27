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

# The headings of a page as the address of each, the way GitHub writes them, between bars.
# Letters with an accent are left out on both sides: tr reads bytes.
address() { LC_ALL=C tr '[:upper:] ' '[:lower:]-' | LC_ALL=C tr -cd 'a-z0-9_\n-'; }
headings() { sed -n 's/^##* //p' "$1" | address | tr '\n' '|'; }

# What an address of another site begins with.
scheme='[a-z]*:'
en=$(printf '\342\200\223') em=$(printf '\342\200\224')
for page in $pages; do
  for link in $(grep -oE '\]\([^)#]*|(href|src)="[^"#]*' "$page" | sed 's/^[^("]*[("]//' | grep -v "^$scheme"); do
    check "$page leads to a file: $link" [ -e "$(dirname "$page")/$link" ]
  done
  for link in $(grep -oE '\]\([^)]*#[^)]*' "$page" | cut -c3- | grep -v "^$scheme"); do
    target=${link%%#*}
    check "$page leads to a heading: $link" holds "|$(headings "$(dirname "$page")/${target:-$(basename "$page")}")|" "|$(printf '%s\n' "${link#*#}" | address)|"
  done
  check "$page asks no picture of another site" is "$(grep -cE "(src|srcset)=\"$scheme|!\\[[^]]*\\]\\($scheme" "$page")" 0
  check "$page holds no long dash" is "$(LC_ALL=C grep -cF -e "$en" -e "$em" "$page")" 0
done

said=$(sed -n 's/^ *"description": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)
check 'the plugin says what it is' [ -n "$said" ]
check 'the README says it under its title' holds "$(sed '1,/<h1/d; /^$/d; s/<br>//' README.md | head -2 | tr '\n' ' ')" "$said"
check 'the changelog begins with the version of the plugin' is \
  "$(sed -n 's/^## //p' CHANGELOG.md | head -1)" "$(sed -n 's/^ *"version": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)"
done_testing
