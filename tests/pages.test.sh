#!/bin/sh
# What the pages say of the code, and of each other.
. "$(dirname "$0")/lib.sh"

cd "$root" || exit 1
pages=$(git ls-files -co --exclude-standard '*.md')
check 'there are pages to read' [ -n "$pages" ]

known=$(sed -n 's/^  \(hook .*\))$/\1/p' bin/ligamen | tr -d ' ')
# The changelog is history: it names the acts of each release, those gone since too.
acts=$(printf '%s\n' "$pages" | grep -vx CHANGELOG.md | tr '\n' '\0' | xargs -0 grep -oh '`ligamen [a-z]*\|Bash(ligamen [a-z]*\|^ *ligamen [a-z]*' | sed 's/.*ligamen //' | sort -u)
check 'the pages name acts' [ -n "$acts" ]
for act in $acts; do
  check "an act that is named exists: $act" holds "|$known|" "|$act|"
done

skills=$(printf '%s\n' "$pages" | tr '\n' '\0' | xargs -0 grep -oh '/ligamen:[a-z]*' | sed 's/.*://' | sort -u)
check 'and skills' [ -n "$skills" ]
for name in $skills; do
  check "a skill that is named exists: $name" [ -f "skills/$name/SKILL.md" ]
done

# The headings of a page as the address of each, the way GitHub writes them, between bars.
# Letters with an accent are left out on both sides: tr reads bytes.
address() { LC_ALL=C tr '[:upper:] ' '[:lower:]-' | LC_ALL=C tr -cd 'a-z0-9_\n-'; }
headings() { sed -n 's/^##* //p' "$1" | address | tr '\n' '|'; }

# What a person reads who types a wrong act.
check 'the usage line gives pause its note' holds "$("$root/bin/ligamen" nothing 2>&1)" 'ligamen pause < note |'

en=$(printf '\342\200\223') em=$(printf '\342\200\224')
for page in $pages; do
  for link in $(grep -oE '\]\([^)#]*|(href|src)="[^"#]*' "$page" | sed 's/^[^("]*[("]//' | grep -v '^[a-z]*:'); do
    check "$page leads to a file: $link" [ -e "$(dirname "$page")/$link" ]
  done
  for link in $(grep -oE '\]\([^)]*#[^)]*' "$page" | cut -c3- | grep -v '^[a-z]*:'); do
    target=${link%%#*}
    check "$page leads to a heading: $link" holds "|$(headings "$(dirname "$page")/${target:-$(basename "$page")}")|" "|$(printf '%s\n' "${link#*#}" | address)|"
  done
  check "$page holds no long dash" is "$(LC_ALL=C grep -cF -e "$en" -e "$em" "$page")" 0
done

said=$(sed -n 's/^ *"description": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)
check 'the plugin says what it is' [ -n "$said" ]
check 'the README says it under its title' holds "$(sed '1,/<h1/d; /^$/d; s/<br>//' README.md | head -2 | tr '\n' ' ')" "$said"
check 'the changelog begins with the version of the plugin' is \
  "$(sed -n 's/^## //p' CHANGELOG.md | sed '1{/^Unreleased$/d;}' | head -1)" "$(sed -n 's/^ *"version": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)"
check 'what is not released yet stands first, or nowhere' is \
  "$(sed -n 's/^## //p' CHANGELOG.md | sed 1d | grep -cx Unreleased)" 0
# Each value of the code, written as each page says it.
. lib/basics.sh
. lib/store.sh
. lib/hooks.sh
. lib/acts.sh
# grouped <number> <separator>: its thousands apart, for one under a million.
grouped() { printf '%s' "$1" | sed "s/[0-9]\{3\}\$/$2&/"; }
said_in() { tr '\n' ' ' <"$1" | tr -s ' ' | grep -qF -e "$2"; }
while IFS='|' read -r page words; do
  check "$page says what the code does: $words" said_in "$page" "$words"
done <<TABLE
docs/usage.md|Once, whatever the number of projects: 1. Sign in to the other account
docs/usage.fr.md|Une seule fois, quel que soit le nombre de projets : 1. Connectez-vous à l’autre compte
docs/usage.md|2. Quit VS Code, or close the old conversations ("Close All Editors" closes the tabs of a window at once). Then for each project, leaving the windows of the others open: 1. Open one new window on it. 2. Type \`/ligamen:reopen new\` there. 3. Press Enter in each tab that opens.
docs/usage.fr.md|2. Quittez VS Code, ou fermez les anciennes conversations (« Close All Editors » ferme d’un coup les onglets d’une fenêtre). Puis pour chaque projet, en laissant ouvertes les fenêtres des autres : 1. Ouvrez-y une seule nouvelle fenêtre. 2. Tapez-y \`/ligamen:reopen new\`. 3. Appuyez sur Entrée dans chaque onglet qui s’ouvre.
docs/usage.md|is written there and not sent
docs/usage.fr.md|y est écrit et pas envoyé
docs/usage.md|is opened too, and said so: close it before you press Enter
docs/usage.fr.md|est ouverte aussi, et c’est dit : fermez-la avant d’appuyer sur Entrée
docs/usage.md|Any other one that is open and holds unfinished work is not moved
docs/usage.fr.md|Toute autre conversation ouverte dont le travail n’est pas fini n’est pas déplacée
docs/usage.md|One whose earlier work another conversation took has no new one
docs/usage.fr.md|Celle dont une autre conversation a repris le travail précédent n’en a pas de neuve
docs/usage.md|For what the first did since, type \`/ligamen:continue\` with its own id
docs/usage.fr.md|Pour ce que la première a fait depuis, tapez \`/ligamen:continue\` avec son propre identifiant
docs/usage.md|A conversation of Codex gets its own line only
docs/usage.fr.md|Une conversation de Codex n’a que sa propre ligne
docs/usage.md|$KEPT_DAYS days after its last write
docs/usage.md|nothing wrote to for $KEPT_DAYS days
docs/usage.fr.md|$KEPT_DAYS jours après sa dernière écriture
docs/usage.fr.md|rien n’a été écrit depuis $KEPT_DAYS jours
docs/architecture.md|after $KEPT_DAYS days without a word
docs/architecture.fr.md|après $KEPT_DAYS jours sans un mot
docs/usage.md|$(grouped "$LARGE_TOKENS" ,) tokens or more
docs/usage.fr.md|$(grouped "$LARGE_TOKENS" ' ') tokens ou plus
docs/usage.md|a brief of $((BRIEF_BYTES / 1000)) KB at most
docs/usage.fr.md|une fiche de $((BRIEF_BYTES / 1000)) Ko au plus
docs/usage.md|up to $((MESSAGES_BYTES / 1000)) KB of messages
docs/usage.fr.md|jusqu’à $((MESSAGES_BYTES / 1000)) Ko de messages
docs/usage.md|whole up to $((NOTE_BYTES / 1000)) KB
docs/usage.fr.md|entière jusqu’à $((NOTE_BYTES / 1000)) Ko
docs/usage.md|since $((NOTE_WRITING_SECONDS / 60)) minutes before its note
docs/usage.fr.md|depuis $((NOTE_WRITING_SECONDS / 60)) minutes avant sa note
docs/usage.md|among its first $NAME_TRIES,
docs/usage.fr.md|parmi ses $NAME_TRIES premiers
docs/usage.md|one line of $NAME_BYTES bytes
docs/usage.md|up to $TAG_LINES lines that are only an opening tag
docs/usage.fr.md|balise ouvrante, $TAG_LINES au plus
docs/usage.fr.md|une ligne de $NAME_BYTES octets
docs/usage.md|the $LISTED_FINISHED last written
docs/usage.fr.md|les $LISTED_FINISHED écrites en dernier
docs/usage.md|the $NAMED_ANSWERED last written
docs/usage.fr.md|les $NAMED_ANSWERED écrites en dernier
README.md|quit VS Code or close the old conversations, once for all projects,
README.fr.md|quittez VS Code ou fermez les anciennes conversations, une seule fois pour tous les projets,
docs/recover.md|quit VS Code or close the conversations, once for all projects,
docs/recover.fr.md|quittez VS Code ou fermez les conversations, une seule fois pour tous les projets,
README.md|type \`/ligamen:reopen new\` there
README.fr.md|tapez-y \`/ligamen:reopen new\`
docs/usage.md|claude --resume <id> "$GO_ON"
docs/usage.md|with \`$GO_ON\` written
docs/usage.fr.md|claude --resume <id> "$GO_ON"
docs/usage.fr.md|\`$GO_ON\` déjà écrit
README.md|Say "$GO_ON"
README.md|say "$GO_ON"
README.md|You send "$GO_ON" in each
README.md|On “${GO_ON}” it takes
README.fr.md|Vous envoyez « $GO_ON » dans chacune
README.fr.md|Sur « $GO_ON », elle reprend
site/text/en.ts|const GO = "$GO_ON";
skills/continue/SKILL.md|a clear "$GO_ON"
TABLE
done_testing
