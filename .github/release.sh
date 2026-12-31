#!/bin/sh
# The release of the version that this commit of main carries, when it has none: the tag vX.Y.Z on it and, as notes,
# that version's section of CHANGELOG.md. Run by the job "release" of the workflow "check".
set -eu
version=$(sed -n 's/^ *"version": "\(.*\)",$/\1/p' .claude-plugin/plugin.json)
[ -n "$version" ] || { echo 'no version in .claude-plugin/plugin.json' >&2; exit 1; }
tag=v$version
! gh release view "$tag" >/dev/null 2>&1 || exit 0
# A release page is no folder of the repository: a relative link is given the address of the file at that tag.
notes=$(awk -v heading="## $version" '$0 == heading { on = 1; next } /^## / { on = 0 } on' CHANGELOG.md |
  sed "s~](\([^):]*\))~](https://github.com/$GITHUB_REPOSITORY/blob/$tag/\1)~g")
[ -n "$notes" ] || { echo "CHANGELOG.md has no section $version" >&2; exit 1; }
printf '%s\n' "$notes" | gh release create "$tag" --target "$GITHUB_SHA" --title "Ligamen $version" --notes-file -
