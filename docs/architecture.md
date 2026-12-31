# How Ligamen is made

A plugin for coding agents in plain POSIX shell: no dependency, no daemon, nothing to build. Hooks write what
happened, skills read it back. The core names no agent and no software: both are behind one port.

## The modules

| Module | Its one job | Pattern |
| :- | :- | :- |
| `bin/ligamen` | the only entry, for hooks and skills | facade |
| `lib/basics.sh` | what every layer uses: saying no, reading an input, cutting, picking and bounding what is shown | plain functions, pure filters |
| `lib/store.sh` | where things are kept; the only code that reads, writes, moves or removes there | repository |
| `lib/conversation.sh` | what a conversation is: where it runs, whether its work was left | pure rules (`state_after`, `left_as`, `may_take`, `may_open`) over the facts of the store |
| `lib/programs.sh` | which programs of the machine a conversation left | pure rule (`left_roots`) over one adapter for each system |
| `lib/agents.sh` and `lib/agents/` | which agent runs this, what it can tell and how its conversations open | port, one adapter for each agent |
| `lib/hooks.sh` | what each event does | dispatcher |
| `lib/acts.sh` | what a person asks for | one function for each act |

## The port

An agent is one file of `lib/agents`, named after it and found by its presence; the header of `lib/agents.sh` says what
it defines. So the core names no agent and no software.
What an agent is packaged with stays in its own files: `.claude-plugin/` and `hooks/hooks.json` for Claude Code,
`.codex-plugin/` and `hooks/codex.json` for Codex. Both read the same `skills/`.

A hook line names its agent, and gives the event in Ligamen's words, which are the names both agents use: one with other
names maps them on those lines. A line that names none is of before an update, and only says to type `/reload-plugins`.
Both agents document the same output, so the core writes it once.

The command of a skill has only its shell to tell who it is, and it is asked only by a command that needs it: `read`
answers anywhere. A shell that names two agents, one started from the other, is refused. Each of the two names itself:
Claude Code by `CLAUDE_CODE_SESSION_ID`, Codex by `CODEX_THREAD_ID`, which every version of its source read holds,
from 0.100. The id that its hooks are told, `CODEX_SESSION_ID`, is there from 0.148.0 on only: an older one, alone, is
no conversation.

| | Claude Code | Codex |
| :- | :- | :- |
| a process that proves a conversation is open | yes | no |
| a task or a job that will wake it | yes | no |
| programs that it left running can be told | yes | no: not tried |
| a turn that failed | yes | no |
| a summary told what to hold | yes | no: it ignores what PreCompact prints |
| the time a hook has by default | 600 s, UserPromptSubmit 30, SessionEnd 1.5 | 600 s, SessionEnd 1 and at most 3 |

Without a process, a conversation that did not end is `unknown`: open, or dead without a word. Its work is offered as
unfinished and said to be so, since to hide it would lose that of an agent that died. A crash sends no end, so it can
stay `unknown` for good. `yes` is what a process shows; `may_take` says what each of the three allows, with the word of
the person where it takes one.

## The folder is the work

`~/.ligamen/<id>` is the work of that conversation, and `lib/store.sh` lists what is in it. To take work over is to
move that folder into the one of the taker, as `from.<seconds>.<id>`. One rename carries the note, the messages and
last inputs, and what that conversation had itself taken. Everything else follows:

- of several takers one wins, and a full disk changes nothing, since nothing is copied;
- the old conversation holds nothing any more, so it is not offered, and what it does later is new work;
- who took the work over is not written: it is the folder that holds it, so it is right again when the work
  comes back.

`state` holds one word, the last thing that happened: `asked`, `answered`, `waiting` (answered, and a task or a
scheduled job is to wake it) or `failed`. "Paused" is not one: the note is the pause. "Cut" is never written, since a
process that dies writes nothing. `left_as` derives how the work was left from the state, whether a process still
has it open (yes, no or unknown), and the promise that was made: a note, or work taken over. `tests/rules.test.sh`
holds its table. What ended with an answer and promised nothing is what the same rule leaves empty even once closed:
`ligamen list finished` shows it, and nothing offers it.

## Decisions

- **Nothing said to a work is removed before its folder; what is shown is bounded.** Each message is kept as sent, in
  its own file. No event says that the model was given a message, nor that a summary holds it: UserPromptSubmit runs when
  a message is typed, a summary can be that of an agent or of a part only. So a summary removes none.
- **Taking work is reading it.** `take` moves the folder and prints the brief, `read` prints the same and moves nothing:
  one function makes both, so a successor that stops after one command has what it needs. The brief is the note, and
  what came since shortly before it, since a note takes a while to write: the messages, the names of the files written,
  and last the note, whole or by its name, since no line in it may pass for another part. It has a bound. What it does
  not hold stays in the folder that it names. What cannot be read is said so, never to be empty.
- **An open conversation is taken in two cases only.** `may_take` decides from the state, whether a process has it open,
  the word of the person that it has stopped, and whether it is paused at rest. A success that could be followed by a
  second writer of one work is a defect. UserPromptSubmit runs when a message is typed, so a Stop can be that of the turn
  before a queued one: an answer is no proof of rest, and no event says that nothing is queued. So on that word an open
  one is taken only when its turn failed, as it was before, or when it is paused at rest (`paused_at_rest`): a note, a
  state `answered` written after it, and no message since. The note is then the last thing the person asked for. In one
  second the order is not known, and that is no rest. After a failed turn it is not known either that nothing will wake
  it, and the word of the person is all there is. A message queued before the note was written is not seen: the person is
  still told to close the old one.
- **A shape counts a message, and names nobody.** No field of a hook input says who sent one. Those that begin as a
  relay does are not shown, only counted, so that the orders of a person are not crowded out by reports. The adapters
  say the beginnings, and those of all are used: a message does not say which agent it was sent to. One of an unknown
  shape ranks as words of a person, so a tag that changes gives back the newest first, no worse.
- **The place of a message says that its work is finished.** `ligamen forget` in a conversation renames the folder of
  its own messages, which stay; the note and the folders of the work it took over go, with their messages.
  `ligamen forget <id>` removes all that is kept of another, except the work that was taken over from it. A line among
  the messages would speak for those of another work too, a message could quote it, and a clock that goes back would
  misplace it.
- **A hook never blocks.** It exits 0 whatever happens, a broken install included, and the agent cancels it when its
  time is over. No call exits 2, which blocks an agent: Codex ignores `args`, so it would run a hook line of Claude Code
  bare. A new conversation looks at every one that is kept, so a look starts no process, unless the work may have been
  left.
- **A promise lasts until someone ends it.** Without one, an answer is an end: to offer every closed conversation
  would drown the list. So it is only counted by `ligamen list`, shown when asked, and taken like any other. A note says that the work is safe, and
  Claude Code runs UserPromptSubmit for the message of an agent, of a scheduled job or of another conversation too,
  without saying which: so nothing that follows a pause hides its work. Work that was taken over keeps the promise. It
  ends with `ligamen forget`, or after 30 days without a word.
- **One conversation, one work.** One that has a note or holds work takes no other. So the last note speaks for the
  whole line of conversations, and to forget can only mean one work.
- **A folder never exists without the place of its work**, or nobody would be offered it: only `record` makes one, and
  a write into a folder that was just taken fails. A project that is known is never replaced by nothing.
- **A pause writes its note before it ends anything**, alone in its reply: calls of one reply can run on when one fails,
  or run together. So one that is cut, or whose note cannot be kept, has ended nothing that is not written down.
- **"Safe to close" is said last**, once the place and the note are written.
- **One sign that it works.** While no conversation is kept with its place, the one that starts says that Ligamen is on,
  in `systemMessage`, which the person reads and the model does not. No file says that it was said, and no lock
  decides who says it: the `mkdir` of some systems succeeds for two that make one folder at once. So conversations
  started at the same instant may each say it, and one whose first write failed leaves it to the next.
- **A name is what a person knows a work by, not what it holds.** Without a note, it is the first words of a message:
  of what was taken over before the taker's own, which may only be a question it had answered. No order can tell all
  that a conversation holds, so whoever deletes another's work says first what it was last asked.
- **Opening others again is no work.** The hook keeps a message that is `reopen`, with its place and `new` at most, apart
  from the others (`only_opens`), so it names no work, and a conversation that was sent nothing else is in no list,
  unless it has a note, holds work taken over or waits for a task (`only_opened`). Anything more is work, and so is
  `continue`, whose agent may have worked without taking.
- **What an editor writes before a message is no word of the person.** A name starts after it, and `only_opens` judges
  what follows it (`typed`). The adapters say the tags, and the message stays kept as sent. A block that is not closed,
  or of another tag, is left as it is, and so is one in the middle of a message. A block ends at the first closing tag
  of its name: a selection that holds that tag leaves the rest of itself as words. A long paste is put under a line that
  is only an opening tag, `pasted_content` in Claude Code, seen in 2.1.358 and said by no page. It holds words of the
  person, so it is no block to skip: a name passes over a line that is only a tag, and its first words name. Such a tag
  stands on one line, few are passed over (`TAG_LINES`), and never the last line of a message.
- **No transcript is read.** Its format is not an interface. The inputs of hooks are documented.
- **The project is the git directory its worktrees share**, so work goes on from any of them. Work is offered in every
  project and folder where a conversation that did a part of it has been: one can be resumed from any folder, so all of
  them are kept. None is preferred to another.
- **A process is its id and its start**, since an id is given again, and one file for each, since a conversation can be
  open in two windows. SessionEnd removes its own. What cannot be told is unknown, never closed: a shell that cannot
  read the start of the process of the agent that asks, or of its own where none is named, is not told of processes, as
  where a sandbox refuses ps. So is an agent that names no process, `process.none`, and a process kept without its
  start while its number is in use: that may be another program. Not covered: a home shared with another space of
  processes, as a container, or with another account. An agent that names its process there reads as closed.
- **Ligamen shows, the agent stops.** A program inherits the id of the conversation that started it, so no register
  is kept. That proves who started it, not who uses it: the shell stops nothing. It is left when no live agent
  process is among its ancestors. A parent that is 1 would be the wrong test: most programs that an open
  conversation detaches have it too. A tree that holds a live agent is in use, and one with a terminal is the
  person's: neither is listed. A work that is held counts only once its conversation is known to be closed. A list of
  programs that lacks the asking agent is that of another space of processes: it cannot be told. The rule for
  stopping, and for what may be removed, is the line that ends every answer, and the skills only say to follow it.
- **The person says go.** Nothing is opened, taken over or sent by itself.
- **The same conversation is opened again**, by its id and its own agent, which `where` holds. It keeps its history, so
  nothing is taken over. Its line is always said, since a link that misses starts a fresh one, and goes to its
  folder first: a work is taken and kept where it is pasted. One not known to be closed, or
  whose work another holds, is not opened. No claim is written while a window starts: VS Code shows the tab that is
  there, and SessionStart records the process.
- **After a change of account, a new conversation takes each work, on the person's word.** Claude Code may then not go
  on with the old ones, and no account is read and no state kept to tell it: the person says so, and `reopen` is given
  `new`. What opens is `may_take` with `stopped`, and what it still says of one that it lets through, as that it may be
  open, is said under it too. The new one is given the skill that takes the work, written and not sent: the Enter is the
  person's word. The adapter says that prompt, and an agent that has none opens no new one.
- **`reopen` ends by naming what it does not open.** Those that ended with an answer are not offered, so at a change of
  account one would be lost without a word: the newest few are named, by the same walk as `list finished`. What its
  lines have alike is said once, over them. With `new`, an open one that would be left once closed and is not otherwise
  listed is named too (`to_reopen`): it cannot be taken as it stands, and the person is told to close it and run this
  again.
- **The surface is an argument.** No agent documents a way for a program to know where it runs, but the
  agent knows. One that is no terminal and that no agent has a link for is refused.

## Tests

    sh tests/run.sh

It runs each test with the program in `sh`, `dash` and `bash`; a test run alone takes its shell from `SH`. `rules.test.sh` holds the pure rules and the shape of the code,
`states.test.sh`, `take.test.sh`, `list.test.sh`, `reopen.test.sh`, `brief.test.sh`, `asked.test.sh` and `age.test.sh` whole
conversations through the facade, in a throwaway home, each part with nothing kept at first,
`running.test.sh` what they leave running, with programs of its own, `agents.test.sh` Codex and work that goes between agents,
`release.test.sh` the release that `.github/release.sh` makes when a version reaches main, and
`pages.test.sh` what the pages say of the code.

## The site

`site/` is the page that presents Ligamen, built by Bun and served by GitHub Pages. The program knows nothing of it, and
its tools are in its own `package.json`: the plugin keeps no dependency.

- **Its base is that of Menisk's page**: `menisk/site/kit`, pinned to a commit. The width, the header, the windows, the
  way each part of a section comes in (`comeIn`) are there; what is here is particular to Ligamen, its colours first
  (`theme.css`).
- **`sections/moment.ts` is the time of the first drawing**, pure functions: where each conversation and the work are at
  each moment, from the opening on. `sections/scene.ts` draws that moment and decides nothing.
- **`program.ts` holds what the program prints and what one types to it.** A test finds each sentence in `lib/`,
  `skills/` or the README, save what Claude Code prints after an install.
- **`demo.ts` is the rules of the demo**, pure functions with no page in them. It plays by itself, waits while somebody
  aims at one of its buttons, and is the reader's from their first act on. `sections/how.ts` draws the conversation,
  `sections/folder.ts` what is kept of it.
- **The film at the top of the README is made and committed.** `bun run film` writes `docs/demo.svg`, and
  `tests/film.test.ts` refuses a file that is not, byte for byte, what would be made now. `build/film.ts` is the
  scenario, a pure function: the task of the demo, by the rules of `demo.ts`. `build/film-program.ts` is the adapter to
  the program: it runs `bin/ligamen` in a throwaway home, so what Ligamen says there is what it prints. It shows what
  the person reads, not what only the agent is told. The film is drawn by the maker of Menisk's kit
  (`menisk/site/kit/build/film.ts`), in the colours of `theme.css`: an SVG that loops by CSS alone, and stands still on
  its last picture for who asks for less movement.
- **A text has one home.** The pages of text, this one among them, are made from the Markdown of the repository at each
  build. The one way from Markdown to a page is the text engine of Menisk's kit
  (`menisk/site/kit/build/text-folders.ts`), which knows how each language writes its numbers, and `build/texts.ts` gives
  it what is Ligamen's (port and adapter): a manifest, which says for each page the parts it is made of and what draws
  them, and where the files and the pages are. A link to a file that is a page leads to the page, and one that leaves the site
  is marked so. So a heading that a page names cannot be renamed or doubled without the build saying so. A list where
  each thing begins with its name, in bold and with its own full stop, is drawn as short facts: the legal page. A page
  drawn so refuses a list left with a name in bold, so this one, whose decisions go on after their bold start, is not.
  A page holds no picture and no HTML of its own but a part that folds; the head of the README, which no page shows, is
  not read.
- **A translation is the same file beside the first** (`usage.fr.md`), for GitHub and the site both. Its last line says
  which state of the first it was made from: when that one changes, the build stops until the translation is looked at
  again. Block by block it has the same code, links, numbers and count of bold words, or the build says where it
  differs. What the words mean, no program checks: that is for whoever writes it.
- **`pages.ts` holds every page**, its folder and its languages; `addresses.ts` holds what is elsewhere.
- **`build/head.ts` is what a search or a shared link reads** of each page: the kit writes the tags, the words are in
  `text/` or in the Markdown. `tests/build.test.ts` builds the site and follows its links.
- **`tests/page.test.ts` opens each page as a reader does**, in a browser in memory (happy-dom):
  what is drawn before any choice, the language that is said, addressed and kept. It lays nothing out: what depends
  on a width is looked at in a real browser.
- **Every page holds its words as built.** The build runs the script of each page in a browser in memory, and writes
  each box marked `data-written` into the HTML; the script then draws the same boxes again. A crawler and a reader with
  no script read them. `menisk/site/kit/build/written.ts` takes the browser as a port, which `build/drawn.ts` fills with
  happy-dom (port and adapter); `build/pages.ts` lists every page, with the shell it is made from. Each page is written
  in a process of its own: its modules keep what they made of the browser they were loaded in. That browser lays nothing
  out: a size or a place is read only once the page is on a screen.
- **A page says what has become of its script** (`data-script` on `<html>`, `menisk/site/kit/script.ts`), and the
  stylesheet reads it (state machine). The page is hidden until its script has drawn it, for three seconds at most, and
  its controls for as long as no script has: a button that answers nobody is not shown. So `main.ts` and `reading.ts`
  end by `ran()`, or by `leave()` towards the page in another language. A box that holds only controls is `scripted`, as
  is the sentence that asks to use them (`sections/opening.ts`).
- **Whether a part comes in is decided in one place**, the kit's `arrival.ts`: with the first drawing of the page,
  unless its script is late and the reader already in it. What is new afterwards, as a conversation that opens, comes in
  each time. No stylesheet starts an animation: it would play again under that reader.
- **One visual idea**: the work is a ball, a conversation is a piece, and pieces fit (`draw/piece.ts`). Each conversation
  has its hue, paler once it stopped; orange is that of the work alone. When a conversation stops, the ball goes into the
  folder, then on to the next piece. Where pieces fit, every edge is drawn under every face (`layersIn`);
  a piece that comes grows and never fades, which would show its edge through its face.
- **A colour says who speaks** (`sections/tone.ts`): what a person asks, what is done, what stopped, what Ligamen says by
  itself, the work. `page.css` gives each its colour, for the demo and for the list of what is kept.

    cd site && bun install && bun run check && bun run dev

`bun run dev` serves the home page. The pages of text are written by `bun run build`, into `site/dist`.
