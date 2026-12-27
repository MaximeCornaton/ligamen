# Ligamen

Links one conversation of a coding agent to the next: Claude Code first, then Codex. Read `docs/architecture.md` before changing anything: it holds
the modules, the one rule of the states and the decisions. How a change is made, from its design to its review, is the skill
`ligamen-build` (`.claude/skills/`).

- The cheapest thing that works wins: a setting of the agent, then less code, then code. No dependency, no
  daemon, no switch nobody asked for.
- One rule, one home, one test. `lib/store.sh` is the only code that touches `~/.ligamen`; `state_after` and
  `left_as` are the only rules of the states; an agent is one file of `lib/agents`, with the links of its software,
  and the core names neither.
- A hook never blocks an agent, and it runs at each turn: every process it starts is a cost. Measure it before
  and after.
- Only what an agent documents: no transcript is read, no variable or field that its docs do not name. What rests
  on its source alone says so where it is, and no page promises what needs it.
- POSIX shell, for `sh`, `dash` and `bash`, macOS and Linux.
- Whatever a person has in a path or a note must pass: spaces, quotes, `$`, globs. The tests use such a home.
- What an agent reads costs it: messages are one line, skills say each thing once.
- A text for people is in English and in French, each in its own file (`usage.md`, `usage.fr.md`): who changes one
  changes the other in the same commit. The build of the site refuses a French one that is behind.
- The CHANGELOG is in English only.
- A fixed bug has a test that fails without the fix. Nothing merges before an independent review.
- Nothing here names a company, a private repository or a machine.
