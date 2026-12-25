# How Ligamen is made

A Claude Code plugin in plain POSIX shell: no dependency, no daemon, nothing to build. Hooks write what
happened, skills read it back.

| Module | Its one job | Pattern |
| :- | :- | :- |
| `bin/ligamen` | the only entry, for hooks and skills | facade |
| `lib/store.sh` | where things are kept; the only code that reads, writes, moves or removes there | repository |
| `lib/conversation.sh` | what a conversation is: who, where it runs, whether its work was left | pure rules (`state_after`, `left_as`) over the facts of the store |
| `lib/surfaces.sh` | how a new conversation is opened on each surface | strategy, chosen by name |
| `lib/hooks.sh` | what each event of Claude Code does | dispatcher |
| `lib/acts.sh` | what a person asks for | one function for each act |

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
has it open, and the promise that was made: a note, or work taken over. `tests/rules.test.sh` holds its table.

## Decisions

- **A hook never blocks.** It exits 0 whatever happens, a broken install included, and Claude Code cancels it after
  10 seconds, SessionEnd after 1.5. A new conversation looks at every one that is kept, so a look starts no process,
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
- **No transcript is read.** Their format is internal to Claude Code. The inputs of hooks are documented.
- **The project is the git directory its worktrees share**, so work goes on from any of them. Work is offered in the
  project and in the folder of each conversation that did a part of it.
- **A process is its id and its start**, since an id is given again, and one file for each, since a conversation can be
  open in two windows. SessionEnd removes its own. Where the system hides other processes, as in some sandboxes, all
  read as closed: the skill also asks `claude agents`.
- **The person says go.** Nothing is opened, taken over or sent by itself.
- **The surface is an argument.** Claude Code documents no way for a program to know where it runs, but the
  agent knows. A new surface with a link is one line of `link_on`.

## Tests

    for test in tests/*.test.sh; do sh "$test"; done

`SH=dash` runs the program in another shell. `rules.test.sh` holds the pure rules and the shape of the code,
`ligamen.test.sh` whole conversations through the facade, in a throwaway home, and `pages.test.sh` what the pages say of the
code.

## The site

`site/` is the page that presents Ligamen, built by Bun and served by GitHub Pages. The program knows nothing of it, and
its tools are in its own `package.json`: the plugin keeps no dependency.

- **Its base is that of Menisk's page**: `menisk/site/kit`, pinned to a commit. The width, the header, the windows, the
  arrival of the sections are there; what is here is particular to Ligamen, its colours first (`theme.css`).
- **`program.ts` holds what the program prints and what one types to it.** A test finds each sentence in `lib/`, `skills/` or the
  README, save what Claude Code prints after an install.
- **`demo.ts` is the rules of the demo**, pure functions with no page in them. It plays by itself, waits while
  somebody aims at one of its buttons, and is the reader's from their first act on. `sections/how.ts` draws the conversation, `sections/folder.ts` what is kept of it.
- **`build/head.ts` is what a search or a shared link reads**, in each language, at `/`, `/en/` and `/fr/`: the kit writes the
  tags, the words are in `text/`. `addresses.ts` holds every address. `tests/build.test.ts` builds
  the page and follows its links.
- **One visual idea**: the work is a ball, a conversation is a piece, and pieces fit (`draw/piece.ts`). When a
  conversation stops, the ball goes into the folder, then on to the next piece.

    cd site && bun install && bun run check && bun run dev
