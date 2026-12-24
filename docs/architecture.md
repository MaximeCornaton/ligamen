# How Ligamen is made

A Claude Code plugin in plain POSIX shell: no dependency, no daemon, nothing to build. Hooks write what
happened, skills read it back.

| Module | Its one job | Pattern |
| :- | :- | :- |
| `bin/ligamen` | the only entry, for hooks and skills | facade |
| `lib/store.sh` | where things are kept; the only code that reads, writes or removes there | repository |
| `lib/conversation.sh` | what a conversation is: who, where it runs, whether its work was left | pure rules (`state_after`, `left_as`) over the facts of the store |
| `lib/surfaces.sh` | how a new conversation is opened on each surface | strategy, chosen by name |
| `lib/hooks.sh` | what each event of Claude Code does | dispatcher |
| `lib/acts.sh` | what a person asks for | one function for each act |

## One fact, one place

`state` holds one word: `asked`, `answered`, `waiting` (answered, and a task or a scheduled job is to wake it),
`failed` or `paused`. `state_after` is the only rule that moves it, `tests/rules.test.sh` its table. A pause is
written by `ligamen pause`, inside a turn, so the end of that turn leaves it.

"Cut" is never written: a process that dies writes nothing. `left_as` derives how the work was left from the
state, whether the process still runs, and the promise that was made.

## Decisions

- **A hook never blocks.** It exits 0 whatever happens, a broken install included, and Claude Code cancels it
  after 10 seconds. A new conversation looks at every one that is kept, so a look starts no process, unless the
  work may have been left.
- **A promise follows the work, not the conversation.** Without one, an answer is an end. A note says that the
  work is safe, and Claude Code runs UserPromptSubmit for the message of an agent, of a scheduled job or of
  another conversation too, without saying which: so nothing that follows a pause hides its work. The one that
  takes work over holds its promise, with a copy of its note: when it stops in turn, it is offered with that
  note, so a line of conversations has one end that is offered and no other. A promise ends when another takes
  the work, when the person says to forget it, or after 7 days.
- **"Safe to close" is said last**, once the note is there, the work can be taken, and another finds it.
- **No transcript is read.** Their format is internal to Claude Code. The inputs of hooks are documented.
- **The project is the git directory its worktrees share**, so work goes on from any of them.
- **A process is its id and its start**, since an id is given again. SessionEnd says that a conversation ended
  even when its process goes on with another, as after `/clear`; the process tells the rest.
- **One takes over.** `taken` is written beside, then linked under its name: of two at the same time, one wins,
  and a full disk leaves nothing. Only a new pause of the same conversation removes it.
- **The person says go.** Nothing is opened, taken over or sent by itself.
- **The surface is an argument.** Claude Code documents no way for a program to know where it runs, but the
  agent knows. A new surface with a link is one line of `link_on`.

## Tests

    for test in tests/*.test.sh; do sh "$test"; done

`SH=dash` runs the program in another shell. `rules.test.sh` holds the pure rules and the shape of the code,
`ligamen.test.sh` whole conversations through the facade, in a throwaway home.
