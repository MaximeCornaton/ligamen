#!/bin/sh
# What the hooks and a pause keep of a conversation, how its work was left, and what a conversation is told.
. "$(dirname "$0")/lib.sh"

# Something happens just before a write: <what> is run once, when a file is given a name that matches.
just_before() {
  rm -rf "$base/once" "$base/taken"
  printf '#!/bin/sh\ncase $3 in %s) [ -e "%s" ] || { : >"%s"; %s; } ;; esac\nexec /bin/mv "$@"\n' "$1" "$base/once" "$base/once" "$2" >"$base/bin/mv"
  chmod +x "$base/bin/mv"
}

# The sentence that says it works.
hello='{"systemMessage":"Ligamen is on: this conversation is kept in ~/.ligamen, on this machine."}'

part 'the first conversation that is kept is told that Ligamen is on: the person only, so that the model reads nothing'
check 'the first one is told that it works' is "$(start a)" "$hello"
check 'and nobody is after that' is "$(start b)$(ask b)$(start a resume)" ''
afresh
check 'a first event that is a message says it too, as after a reload' is "$(ask a)" "$hello"
afresh
: >"$store"
check 'nothing is said when nothing can be kept' is "$(start a 2>/dev/null)" ''
rm "$store"
check 'nor for one that keeps no history' is "$(export CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 && start a)$(ls "$store" 2>/dev/null)" ''

part 'what is kept'
start a >/dev/null
event a UserPromptSubmit '{"prompt":"three poems"}'
event a Stop '{"last_assistant_message":"the answer, \"agent_id\": quoted"}'
check 'the inputs are kept as sent' is "$(cat "$store/a"/asked/* "$store/a/Stop.json")" '{"prompt":"three poems"}
{"last_assistant_message":"the answer, \"agent_id\": quoted"}'
event a Stop '{"agent_id":"x","last_assistant_message":"of a subagent"}'
check 'but not those of a subagent' not grep -q subagent "$store/a/Stop.json"
check 'only the person can read them' is "$(find "$store/a" -type f ! -perm 600)" ''
check 'nor enter the folder' is "$(find "$store/a" -type d ! -perm 700)" ''
check 'no half file is left' is "$(find "$store" -name '.part.*')" ''
check 'a finished turn is not work left' is "$(offered)" ''

part 'stopped by an error'
event a UserPromptSubmit '{"prompt":"three poems"}' >/dev/null
event a Stop '{"last_assistant_message":"the answer, \"agent_id\": quoted"}'
fail_at a
told() { python3 -c 'import json, sys
said = json.load(sys.stdin); print(said["systemMessage"], "|", said["hookSpecificOutput"]["hookEventName"], said["hookSpecificOutput"]["additionalContext"])'; }
check 'a stopped one is told to the person and to the agent' is "$(start b | told)" 'Ligamen: unfinished work of earlier conversations in this project: 1. Say: go on, or say that it is finished. | SessionStart Ligamen: unfinished work of earlier conversations in this project: 1. When the person says to go on, or that it is finished: skill ligamen:continue.'
check 'and after a clear' holds "$(start b clear)" 'in this project: 1.'
for source in resume compact fork; do check "not on $source" is "$(start b "$source")" ''; done
check 'it is listed with how it was left' is "$(as b list 2>/dev/null | cut -f1,3-)" 'a	stopped by an error	still open: yes	first words: three poems'
check 'the last answer outlives the failure' grep -q 'the answer' "$store/a/Stop.json"
finish a
check 'an answer after a limit ends the failure' is "$(offered)" ''

part 'more than one: the road for all of them is named too'
ended ask a >/dev/null
ended ask c >/dev/null
check 'go on is for one, and reopen for all, with new after a change of account' is "$(start b | told | sed 's/ | SessionStart.*//')" 'Ligamen: unfinished work of earlier conversations in this project: 2. Say: go on for one, or say that it is finished. For all: /ligamen:reopen, with new after a change of account.'

part 'cut'
ended ask c >/dev/null
check 'a turn whose process ended was cut' is "$(offered)" 'c|cut in the middle of a turn|'
for waits in background_tasks session_crons; do
  ended event c Stop "{\"$waits\":[{\"id\":\"1\"}]}"
  check "so were its $waits" is "$(offered)" 'c|cut while it waited for a task or a scheduled job|'
done
ended event c Stop '{"background_tasks":[],"session_crons":[],"last_assistant_message":"\"session_crons\":[{"}'
check 'not a text that quotes one' is "$(offered)" ''
start c resume
ask c
check 'a turn that runs is not cut, whatever the time zone' is "$(TZ=Asia/Tokyo offered)" ''
echo 'another start' >"$store/c/process.$$"
check 'a pid given again is another process' is "$(offered)" 'c|cut in the middle of a turn|'
start c resume
check 'until it is opened again' is "$(offered)" ''
event c SessionEnd '{"reason":"clear"}'
check 'a cleared one has ended though its process goes on' is "$(offered)" 'c|cut in the middle of a turn|'
if [ ! -r /proc/self/stat ]; then
  printf '#!/bin/sh\nexit 127\n' >"$base/bin/ps" && chmod +x "$base/bin/ps"
  start c resume
  check 'a system that does not say when a process started proves nothing of one' is "$(offered)" 'c|cut, or still at work|'
  mv "$store/c/process.$$" "$store/c/process.999999"
  check 'and once it is gone, nothing says that it ended' is "$(offered)" 'c|cut, or still at work|'
  rm "$base/bin/ps"
fi

part 'one conversation open in two windows'
ended start d >/dev/null
ask d
open_and_close() { start d resume && event d SessionEnd; }
ended open_and_close
check 'a second window that closes does not end the first' is "$(offered)" ''
ended start d resume
check 'nor one that dies' is "$(offered)" ''
event d SessionEnd
check 'the last one that closes does' is "$(offered)" 'd|cut in the middle of a turn|'

part 'paused'
check 'a pause says it is safe to close' is "$(pause a POEMS)" 'paused, safe to close'
check 'and is offered with its name' is "$(offered)" 'a|paused|Name: POEMS'
start b >/dev/null
read_a=$(as b read a)
check 'it is read with its folder and where it is kept' holds "$read_a" "still open: yes
folder: $base/project
last written: "
check 'and where it is kept' holds "$read_a" "
kept in: $store/a
"
check 'with what was kept after the note' holds "$read_a" '
written since 10 minutes before the note, read:
Stop.json
All that follows is the note of this work:'
check 'the note last, and said to be one' is "${read_a#*All that follows is }" 'the note of this work:
Name: POEMS
the goal'
event a UserPromptSubmit '{"prompt":"the message of an agent, that no person sent"}'
check 'what follows a pause does not hide it' is "$(offered)" 'a|paused|Name: POEMS'
fail_at a
check 'but how it was left is what happened since' is "$(offered)" 'a|stopped by an error|Name: POEMS'
check 'without a note, nothing is said to be one' lacks "$(as b read b)" 'All that follows'
check 'an empty note is refused' not as a pause </dev/null 2>/dev/null
check 'and leaves the one before' grep -q POEMS "$store/a/note.md"
printf 'Name:\tRED \033[31m\n' | as a pause >/dev/null
check 'a name makes no column and moves no cursor' is "$(offered)" 'a|stopped by an error|Name:RED [31m'
printf '#!/bin/sh\ncase $3 in */note.md) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv"
chmod +x "$base/bin/mv"
check 'a note that cannot be written is not a pause' is "$(pause g LOST 2>/dev/null)" ''
rm "$base/bin/mv"
check 'nor half a file' is "$(find "$store" -name '.part.*')" ''
printf '#!/bin/sh\ncase $3 in */where) exit 1 ;; esac\nexec /bin/mv "$@"\n' >"$base/bin/mv" && chmod +x "$base/bin/mv"
check 'nor one whose place cannot be written' is "$(pause g LOST 2>/dev/null)" ''
printf '#!/bin/sh\n/bin/mv "$@" || exit\ncase $3 in */where) exec /bin/mv "${3%%/*}" "%s" ;; esac\n' "$base/taken" >"$base/bin/mv"
check 'nor one whose folder another takes just then' is "$(pause g LOST 2>/dev/null)" ''
rm "$base/bin/mv"
check 'and no folder is made without its place' [ ! -e "$store/g/note.md" ]
check 'and nothing says that it is one' is "$(offered)" 'a|stopped by an error|Name:RED [31m'
check 'one that goes on and finishes ends its own promise' is "$(as a forget && finish a && offered)" 'forgotten: a'
rm -r "$store/a"
echo 'Name: FOUND' | as a pause >/dev/null
check 'what is safe to close is found, whatever was missing' is "$(offered)" 'a|paused|Name: FOUND'

part 'a disk that is full'
fail_at v
(trap '' XFSZ; ulimit -f 0; as v pause <"$root/LICENSE") >"$base/out" 2>/dev/null
check 'a full disk pauses nothing, and does not say so' is "$(cat "$base/out")$(ls "$store/v/note.md" 2>/dev/null)" ''

part 'a conversation opened again that is large is said to be, to the person only'
start c >/dev/null
big() { event c SessionStart "{\"source\":\"resume\",\"context_tokens\":$1,\"prompt_cache_likely_expired\":true}"; }
check 'from the size named' is "$(big 150000)" '{"systemMessage":"Ligamen: 150000 tokens go with each request of this conversation. If that is too much, close it and in a new one: skill ligamen:continue c."}'
check 'not under it' is "$(big 149999)" ''
check 'a number too long to compare says nothing' is "$(big 99999999999999999999999 2>&1)" ''
ended ask w >/dev/null
check 'a hook gives one object' lacks "$(event c SessionStart '{"source":"startup","context_tokens":200000}')" 'tokens go with'
part 'a hook gives one object: where nothing was kept yet, it is the greeting'
check 'where nothing was kept, the greeting is all' lacks "$(big 150000)" 'tokens go with'

part 'summed up'
start a >/dev/null
check 'a summary is told what to hold' holds "$(event a PreCompact)" "$(program SUMMARY_RULE)"
event a PostCompact '{"compact_summary":"short"}'
check 'and is kept' grep -q short "$store/a/PostCompact.json"

while read -r event name; do
  afresh
  start a >/dev/null
  just_before "*/a/$name" "/bin/mv \"\$HOME/.ligamen/a\" \"$base/taken\""
  event a "$event" >/dev/null 2>&1
  rm "$base/bin/mv"
  check "$event: what another takes the folder from, just before it writes $name, is written in a new one" [ -d "$base/taken" -a -n "$(ls "$store/a"/$name 2>/dev/null)" ]
  check 'which has its place' is "$(sed -n 2p "$store/a/where")" "$base/project"
  check 'and no half file is left, in the folder that went either' is "$(find "$store" "$base/taken" -name '.part.*')" ''
done <<'TABLE'
UserPromptSubmit asked/*
UserPromptSubmit state
Stop Stop.json
Stop state
StopFailure StopFailure.json
StopFailure state
PostCompact PostCompact.json
TABLE
afresh
say a before
just_before '*/a/asked/*' "\"$SH\" \"$root/bin/ligamen\" forget >/dev/null"
say a meanwhile 2>/dev/null
rm "$base/bin/mv"
check 'a message that comes during a forget is not lost, nor said finished' is "$(placed a)" 'finished: before
asked: meanwhile'

part 'a new conversation waits for its first hook: every one that is kept must cost it nothing'
start g >/dev/null
finish g
for i in 1 2 3 4 5 6 7 8 9; do cp -R "$store/g" "$store/k$i"; done
printf '#!/bin/sh\necho one >>"%s"\nexec /bin/ps "$@"\n' "$base/asked" >"$base/bin/ps"
chmod +x "$base/bin/ps"
[ -x /bin/ps ] || rm "$base/bin/ps"
start g >/dev/null
check 'no process is asked about for those that finished' [ "$(cat "$base/asked" 2>/dev/null | wc -l)" -le 1 ]
rm -f "$base/bin/ps"

part 'nothing is kept, nothing is blocked'
for event in SessionStart SessionEnd UserPromptSubmit Stop StopFailure PreCompact PostCompact; do
  check "no history: $event says nothing" is "$(CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 event h "$event")" ''
done
check 'and keeps nothing' [ ! -e "$store/h" ]
check 'nor a note' not env CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 CLAUDE_CODE_SESSION_ID=h "$SH" "$root/bin/ligamen" pause <"$0" 2>/dev/null
event ../escape Stop
check 'an id that is a path writes nothing' [ ! -e "$HOME/escape" ]
check 'nor is one a conversation, whatever it names' is "$(as g read g/from.zz.g 2>&1)" 'Ligamen: nothing is kept of conversation g/from.zz.g'
check 'an event it does not know is quiet' event g Nothing
afresh
: >"$store"
check 'a store that cannot be written never blocks' event g UserPromptSubmit 2>/dev/null
mkdir "$base/broken" "$base/broken/bin"
cp "$root/bin/ligamen" "$base/broken/bin/"
check 'nor does a broken install' "$SH" "$base/broken/bin/ligamen" hook Stop </dev/null 2>/dev/null
# An agent that does not know args runs a hook line bare, and takes a 2 as an order to block.
for act in '' fly; do
  status=0
  as g $act >/dev/null 2>&1 || status=$?
  check "bare or unknown is refused, and blocks no agent: '$act'" is "$status" 1
done
part 'the hook lines of 0.5.0, which a conversation open during an update still runs, name no agent'
for event in SessionStart SessionEnd UserPromptSubmit Stop StopFailure PreCompact PostCompact; do
  check "a line of before the update, $event, says what to type" is "$(echo '{}' | as a hook "$event" 2>&1)" '{"systemMessage":"Ligamen was updated: type /reload-plugins"}'
done
check 'nor is a part of a name an agent' holds "$(echo '{}' | as a hook claud SessionStart 2>&1)" 'Ligamen was updated'
check 'nor is a pattern that would match one' holds "$(echo '{}' | as a hook '*' SessionStart 2>&1)" 'Ligamen was updated'
check 'and keeps nothing' [ ! -e "$store" ]

part 'said until something was kept, by those that start before that, and only of what was written'
told_of=$(for one in 1 2 3 4 5 6 7 8; do start "w$one" & done; wait)
check 'of the windows that open together, one at least is told' holds "$told_of" 'Ligamen is on'
check 'and none that comes after' is "$(start w9)" ''
afresh
printf '#!/bin/sh\nexit 1\n' >"$base/bin/mv"
chmod +x "$base/bin/mv"
silent=$(start a 2>/dev/null)
rm "$base/bin/mv"
check 'nothing is said of what was not written' is "$silent" ''
check 'and it is said by the next one that is kept' is "$(start b)" "$hello"

part 'a hook gives one object. Another window can be kept between the first look of this one and its last'
offers=$(
  . "$root/lib/store.sh"
  . "$root/lib/hooks.sh"
  is_agent() { :; }
  use_agent() { ME=w MY_FOLDER=/x MY_PROCESS=none; }
  has_key() { [ "$2" = '"source":"startup"' ]; }
  look_at() { PROJECT=/x; }
  record() { make w && put w where /x; }
  record_process() { :; }
  left_here() { echo; }
  echo '{}' | act_hook claude SessionStart
)
check 'the first one says one thing, even with work left just then' is "$offers" "$hello"

done_testing
