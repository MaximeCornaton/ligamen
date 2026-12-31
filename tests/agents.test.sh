#!/bin/sh
# Codex through the facade, with the inputs its pages give, and work that goes between the two agents.
. "$(dirname "$0")/lib.sh"

# in_codex <id> <act...>: a command of the shell of a Codex conversation, which names no process.
in_codex() (
  export CODEX_THREAD_ID="$1" CODEX_SESSION_ID="$1"
  shift
  cd "$base/project" && exec "$SH" "$root/bin/ligamen" "$@"
)

# codex_event <id> <event> [more fields]: the line of hooks.json that Codex runs for it, with its input.
plugin="$base/plug in"
mkdir "$plugin" && cp -R "$root/bin" "$root/lib" "$root/hooks" "$plugin/"
codex_hook() (
  export PLUGIN_ROOT="$plugin"
  cd "$base/project" && printf '%s' "$2" | "$SH" -c "$1"
)
codex_event() (
  line=$(python3 -c 'import json, sys
print(json.load(open(sys.argv[1]))["hooks"][sys.argv[2]][0]["hooks"][0]["command"])' "$plugin/hooks/codex.json" "$2")
  input=$(printf '{"session_id":"%s","transcript_path":"/x/rollout.jsonl","cwd":"%s","hook_event_name":"%s","model":"m","turn_id":"t"%s}' \
    "$1" "$base/project" "$2" "${3:+,$3}")
  codex_hook "$line" "$input"
)
codex_start() { codex_event "$1" SessionStart "\"source\":\"${2:-startup}\""; }
codex_ask() { codex_event "$1" UserPromptSubmit '"prompt":"say \"session_id\":\"other\""'; }
codex_finish() { codex_event "$1" Stop '"stop_hook_active":false,"last_assistant_message":"done in Codex"'; }
codex_end() { codex_event "$1" SessionEnd '"reason":"other"'; }
codex_pause() { codex_ask "$1" >/dev/null && printf 'Name: %s\n' "$2" | in_codex "$1" pause && codex_finish "$1"; }
running() { as new read "$1" | sed -n 's/^still open: //p'; }

# What Codex tells is kept.
check 'the first one is told that it works, in Codex too' holds "$(codex_start x)" 'Ligamen is on'
check 'a message and an answer say nothing' is "$(codex_ask x)$(codex_finish x)" ''
check 'the id is that of the input, not one that a prompt quotes' is "$(ls "$store")" x
check 'with the last answer and the state' is "$(cat "$store/x/state") $(grep -c 'done in Codex' "$store/x/Stop.json")" 'answered 1'
check 'in the folder it runs in' is "$(sed -n 2p "$store/x/where")" "$base/project"
check 'open, with no process to prove it' is "$(running x)" unknown
check 'an answered turn is not work left' is "$(offered)" ''
(export CLAUDE_CODE_SESSION_ID=outer CODEX_SESSION_ID=other && codex_ask y)
check 'a hook knows its agent and its id, whatever shell started it' is "$(ls "$store" | grep -v new)" 'x
y'
(export CODEX_SESSION_ID=other && codex_hook '"$PLUGIN_ROOT"/bin/ligamen hook codex UserPromptSubmit' '{"prompt":"p"}')
check 'and a hook that is told no id keeps nothing' is "$(ls "$store" | grep -v new)" 'x
y'
codex_hook '"$PLUGIN_ROOT"/bin/ligamen hook codex UserPromptSubmit' 'oops'
check 'nor does one whose input, not JSON, would pass for an id' is "$(ls "$store" | grep -v new)" 'x
y'

part 'Codex, then Claude'
codex_ask x >/dev/null
check 'a turn that runs or was cut cannot be told apart' is "$(offered)" 'x|cut, or still at work|first words: say "session_id":"other"'
check 'and that is said' is "$(running x)" unknown
check 'it is not said to be left' holds "$(start c)" 'unfinished work of earlier conversations in this project: 1.'
rm -r "$store/c"
codex_end x
check 'once Codex has ended it, it was cut' is "$(offered)$(running x)" 'x|cut in the middle of a turn|first words: say "session_id":"other"no'
codex_start x resume
codex_finish x
codex_pause x VERSES >/dev/null
check 'a pause in Codex is offered in Claude Code' is "$(offered)" 'x|paused|Name: VERSES'
check 'which is told as much when it starts' holds "$(start c)" 'in this project: 1.'
check 'and takes it, on the word of the person' is "$(took c take x stopped)" 'taken over: x'
check 'the Codex conversation hears of it' holds "$(codex_ask x)" 'conversation c took over the earlier work'

part 'Claude, then Codex'
ended pause a POEMS >/dev/null
codex_start x >/dev/null
check 'Codex takes what was paused in Claude Code' is "$(in_codex x take a | sed -n 1p)" 'taken over: a'
check 'it may still be at it' is "$(offered)" 'x|holds work it had taken over, and may still be at it|Name: POEMS'
codex_ask x >/dev/null
check 'and in a turn it may have been cut' is "$(offered)" 'x|cut, or still at work|Name: POEMS'
codex_finish x
codex_end x
check 'once ended, it left the work' is "$(offered)" 'x|ended with work it had taken over|Name: POEMS'
afresh
ended fail_at a
check 'a failed turn too' is "$(in_codex x take a | sed -n 1p)" 'taken over: a'
in_codex x forget >/dev/null
check 'and finished in Codex, it is offered no more' is "$(codex_end x && offered)" ''

part 'a process that runs says more than the absence of one'
ask a >/dev/null
: >"$store/a/process.none"
check 'a living process wins over none to ask about' is "$(running a)" yes

part 'Codex names no process: what it sees of its own shell says that it is told of those of others'
ended ask a >/dev/null
check 'one whose process has ended is read as closed from Codex too' is "$(in_codex x read a | sed -n 's/^still open: //p')" no

part 'two takers of two agents'
ended pause w ONE >/dev/null
check 'one wins' is "$(
  as c take w 2>/dev/null | sed -n 1p &
  in_codex x take w 2>/dev/null | sed -n 1p &
  wait
)" 'taken over: w'
check 'and it is in one place' is "$(find "$store" -name 'from.*.w' | wc -l | tr -d ' ')" 1

part 'each conversation is opened again by its own agent, whichever asks'
gaps_counted
codex_pause x VERSES >/dev/null
codex_end x
start d >/dev/null
check 'a Codex conversation asked from Claude Code gives the line of Codex' holds "$(as d reopen vscode 2>/dev/null)" 'Not opened: no link opens it here; paste each line in its own terminal:'
there="    cd '$(printf %s "$base/project" | sed "s/'/'\\\\''/g")' && "
check 'and it is that of Codex' holds "$(as d reopen vscode 2>/dev/null)" "${there}codex resume x"
check 'and no tab of VS Code' is "$(opened)" ''
check 'to open it as a new one, its line is all' is "$(as d reopen vscode new 2>/dev/null | sed -n '$p')$(opened)" "${there}codex resume x"
check 'nor in the Codex app, which is told why' is "$(codex_start k >/dev/null && in_codex k reopen app new 2>/dev/null | sed 's/, last written [^)]*//')$(opened)" "Not opened: Ligamen starts no new one of its agent; paste each line in its own terminal:
  Name: VERSES (paused)
${there}codex resume x"
ended codex_ask z >/dev/null && codex_finish z >/dev/null
check 'with new, one of Codex that ended with an answer is named by its skill, with which no word of the person goes' is "$(in_codex k reopen new 2>/dev/null | tail -1)" '    the skill ligamen:continue z'
rm -r "$store/z"
codex_start k >/dev/null
in_codex k reopen app >/dev/null 2>&1
check 'the Codex app opens it' is "$(opened)" 'codex://threads/x'
rm -r "$store/x"
ended pause a POEMS >/dev/null
check 'a Claude Code conversation asked from Codex gives the line of Claude Code' holds "$(in_codex k reopen app 2>/dev/null)" 'claude --resume a "go on"'
check 'and no chat of the Codex app' is "$(opened)" ''
sed -i.bak 3d "$store/a/where" && rm "$store/a/where.bak"
check 'one kept before the agent was written is taken for that of who asks' holds "$(in_codex k reopen app 2>/dev/null)" 'codex resume a'
sed -i.bak '$s/$/\
claude codex/' "$store/a/where" && rm "$store/a/where.bak"
check 'and so is one whose line names no agent' holds "$(as d reopen 2>&1)" 'claude --resume a'
rm -f "$base/links"

part 'what a new conversation of Codex is told of several works'
codex_pause x VERSES >/dev/null
codex_end x
codex_pause y NOTES >/dev/null
codex_end y
check 'the skill that opens them all by its name, and no new ones, which Codex has not' holds "$(codex_start k)" 'Say: go on for one, or say that it is finished. For all: the skill ligamen:reopen."'

part 'two agents, or none'
pause a POEMS >/dev/null
both() (export CODEX_THREAD_ID=x CODEX_SESSION_ID=x && as c "$@")
check 'in the shell of two agents, nothing is guessed' holds "$(both take a 2>&1)" 'two agents, claude and codex'
check 'nor written' is "$(ls "$store")" a
check 'but what is kept can be read' holds "$(both read a)" 'Name: POEMS'
# A Codex before 0.148 holds no id of its own, and the one of the Claude Code around it is not it.
old() (export CODEX_THREAD_ID=x && as a "$@")
check 'an older Codex in Claude Code replaces no note' holds "$(echo 'Name: OTHER' | old pause 2>&1)" 'two agents'
check 'and forgets none' holds "$(old forget 2>&1)" 'two agents'
check 'nor one that it names' holds "$(old forget a 2>&1)" 'two agents'
check 'so it stays' is "$(sed -n 1p "$store/a/note.md")" 'Name: POEMS'
alone() (export CODEX_THREAD_ID=x && cd "$base/project" && "$SH" "$root/bin/ligamen" "$@")
check 'alone, it is no conversation' holds "$(alone take a 2>&1)" 'only inside a conversation'
check 'nor is a variable that happens to be set' holds "$(export ME=a && alone list 2>&1)" 'only inside a conversation'
none() { (cd "$base/project" && "$SH" "$root/bin/ligamen" "$@"); }
check 'in no agent, nothing is taken' holds "$(none take a 2>&1)" 'only inside a conversation'
check 'nor from no agent at all' holds "$(export ME=a && none list 2>&1)" 'only inside a conversation'
check 'where it is read too' holds "$(none read a)" 'Name: POEMS'
done_testing
