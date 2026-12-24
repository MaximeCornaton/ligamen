# How Ligamen is made

A plugin for coding agents in plain POSIX shell: no dependency, no daemon, nothing to build. Hooks write what
happened, skills read it back. The core names no agent and no software: both are behind a port.

| Module | Its one job | Pattern |
| :- | :- | :- |
| `bin/ligamen` | the only entry, for hooks and skills | facade |
| `lib/store.sh` | where things are kept; the only code that reads, writes, moves or removes there | repository |
| `lib/conversation.sh` | what a conversation is: where it runs, whether its work was left | pure rules (`state_after`, `left_as`) over the facts of the store |
| `lib/agents.sh` and `lib/agents/` | which agent runs this, and what that agent can tell | port, one adapter for each agent |
| `lib/surfaces.sh` and `lib/surfaces/<agent>/` | how a new conversation is opened in one software | port, one adapter for each agent and software |
| `lib/hooks.sh` | what each event does | dispatcher |
| `lib/acts.sh` | what a person asks for | one function for each act |

## The two ports

An agent is one file of `lib/agents`, named after it and found by its presence. It says whether a shell is its own,
who runs, whether something will wake the conversation and what a person types to call a skill. A surface is one file of
`lib/surfaces/<agent>` that writes the link of one software: no file, no link. What an agent is packaged with stays in
its own files: `.claude-plugin/` and `hooks/hooks.json` for Claude Code, `.codex-plugin/` and `hooks/codex.json` for
Codex. Both read the same `skills/`.

A hook line names its agent, and gives the event in Ligamen's words, which are the names both agents use: one with other
names maps them on those lines. Both agents document the same output, so the core writes it once. The command of a
skill has only its shell to tell who it is: where that names two agents, one started from the other, it is refused. An
inner agent that names nothing there would pass for the outer one.

| | Claude Code | Codex |
| :- | :- | :- |
| a process that proves a conversation is open | yes | no |
| a task or a job that will wake it | yes | no |
| a turn that failed | yes | no |
| a summary told what to hold | yes | no: it ignores what PreCompact prints |

Without a process, a conversation that did not end is `unknown`: open, or dead without a word. Its work is offered and
said to be so, since to hide it would lose that of an agent that died.

## The folder is the work

`~/.ligamen/<id>` is the work of that conversation, and `lib/store.sh` lists what is in it. To take work over is to
move that folder into the one of the taker, as `from.<seconds>.<id>`. One rename carries the note, the last inputs
and what that conversation had itself taken. Everything else follows:

- of several takers one wins, and a full disk changes nothing, since nothing is copied;
- the old conversation holds nothing any more, so it is not offered, and what it does later is new work;
- who took the work over is not written: it is the folder that holds it, so it is right again when the work
  comes back.

`state` holds one word, the last thing that happened: `asked`, `answered`, `waiting` (answered, and a task or a
scheduled job is to wake it) or `failed`. "Paused" is not one: the note is the pause. "Cut" is never written, since a
process that dies writes nothing. `left_as` derives how the work was left from the state, whether a process still
has it open (yes, no or unknown), and the promise that was made: a note, or work taken over. `tests/rules.test.sh`
holds its table.

## Decisions

- **A hook never blocks.** It exits 0 whatever happens, a broken install included, and Claude Code cancels it after
  10 seconds, SessionEnd after 1.5. No call exits 2, which blocks an agent: Codex ignores `args`, so it would run a
  hook line of Claude Code bare. A new conversation looks at every one that is kept, so a look starts no process,
  unless the work may have been left.
- **A promise lasts until someone ends it.** Without one, an answer is an end. A note says that the work is safe, and
  Claude Code runs UserPromptSubmit for the message of an agent, of a scheduled job or of another conversation too,
  without saying which: so nothing that follows a pause hides its work. Work that was taken over keeps the promise. It
  ends with `ligamen forget`, or after 30 days without a word.
- **One conversation, one work.** One that has a note or holds work takes no other. So the last note speaks for the
  whole line of conversations, and to forget can only mean one work.
- **A folder never exists without the place of its work**, or nobody would be offered it: only `record` makes one, and
  a write into a folder that was just taken fails. A project that is known is never replaced by nothing.
- **"Safe to close" is said last**, once the place and the note are written.
- **No transcript is read.** Its format is not an interface. The inputs of hooks are documented.
- **The project is the git directory its worktrees share**, so work goes on from any of them. Work is offered in the
  project and in the folder of each conversation that did a part of it.
- **A process is its id and its start**, since an id is given again, and one file for each, since a conversation can be
  open in two windows. SessionEnd removes its own. Where the system hides other processes, as in some sandboxes, all
  read as closed: the skill also asks `claude agents`. `process.none` is that of an agent that names none.
- **The person says go.** Nothing is opened, taken over or sent by itself.
- **The surface is an argument.** No agent documents a way for a program to know where it runs, but the
  agent knows.

## Tests

    for test in tests/*.test.sh; do sh "$test"; done

`SH=dash` runs the program in another shell. `rules.test.sh` holds the pure rules and the shape of the code,
`ligamen.test.sh` whole conversations through the facade, in a throwaway home, `agents.test.sh` Codex and work that
goes between agents, and `pages.test.sh` what the pages say of the code.
