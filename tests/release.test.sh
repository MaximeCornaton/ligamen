#!/bin/sh
# The release that a push to main makes, with a gh that only writes down what it is asked.
. "$(dirname "$0")/lib.sh"

# gh: "release view" finds the tags listed in released; "release create" keeps its words and its notes.
printf '#!/bin/sh
case $2 in
  view) grep -qx "$3" "%s" 2>/dev/null ;;
  create) printf "%%s\\n" "$*" >"%s"; cat >"%s" ;;
esac\n' "$base/released" "$base/made" "$base/notes" >"$base/bin/gh"
chmod +x "$base/bin/gh"
mkdir "$base/project/.claude-plugin"
printf '{\n  "version": "1.2.0",\n}\n' >"$base/project/.claude-plugin/plugin.json"
printf '# Changelog\n\n## 1.2.0\n\n- See [the guide](docs/usage.md#limits) and [a page](https://example.invalid/a).\n\n## 1.1.0\n\n- Older.\n' >"$base/project/CHANGELOG.md"
release() (cd "$base/project" && GITHUB_REPOSITORY=owner/name GITHUB_SHA=abc123 "$SH" "$root/.github/release.sh")

check 'a version without a release is released' release
check 'on that commit, under its tag and its name' is "$(cat "$base/made")" 'release create v1.2.0 --target abc123 --title Ligamen 1.2.0 --notes-file -'
check 'with its own section as notes, a relative link made absolute' is "$(cat "$base/notes")" '
- See [the guide](https://github.com/owner/name/blob/v1.2.0/docs/usage.md#limits) and [a page](https://example.invalid/a).'
rm "$base/made"
echo v1.2.0 >"$base/released"
check 'one that has its release is left alone' release
check 'nothing is made' [ ! -e "$base/made" ]
rm "$base/released"
sed -i.bak 's/1\.2\.0/1.3.0/' "$base/project/.claude-plugin/plugin.json"
check 'a version that the changelog lacks fails' not release 2>/dev/null
check 'and releases nothing' [ ! -e "$base/made" ]
# The job of the workflow that runs it, up to the next one.
job=$(sed -n '/^  release:$/,/^  [a-z]/p' "$root/.github/workflows/check.yml")
check 'the release waits for the tests' holds "$job" '
    needs: test
'
check 'and is made for a push to main only' holds "$job" "
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
"
done_testing
