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

`state` holds one word. `state_after` is the only rule that moves it:

| Event | `asked` | `answered` | `failed` | `paused` |
| :- | :- | :- | :- | :- |
| UserPromptSubmit | asked | asked | asked | asked |
| Stop | answered | answered | answered | paused |
| StopFailure | failed | failed | failed | paused |

A pause is written by `ligamen pause`, inside a turn, so the end of that turn leaves it. "Cut" is never
written: a process that dies writes nothing. `left_as` derives it from the state, whether the process still
runs, and whether a background task was running at the last answer.

## Decisions

- **A hook never blocks.** It exits 0 whatever happens, a broken install and a full disk included.
- **No transcript is read.** Their format is internal to Claude Code. The inputs of hooks are documented.
- **The project is the git directory its worktrees share**, so work goes on from any of them.
- **A process is its id and its start**, since an id is given again.
- **One takes over.** `taken` is created, never replaced: of two at the same time, one wins.
- **The person says go.** Nothing is opened, taken over or sent by itself.
- **The surface is an argument.** Claude Code documents no way for a program to know where it runs, but the
  agent knows. A new surface with a link is one line of `link_on`.

## Tests

    for test in tests/*.test.sh; do sh "$test"; done

`SH=dash` runs the program in another shell. `rules.test.sh` holds the pure rules and the shape of the code,
`ligamen.test.sh` whole conversations through the facade, in a throwaway home.
