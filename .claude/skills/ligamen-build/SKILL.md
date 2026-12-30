---
name: ligamen-build
description: How a change to Ligamen is designed, written, checked and reviewed. Use before you write or review any change to its shell, hooks, skills, tests or pages, whatever folder the conversation was started in.
---

# Change Ligamen

The rules are in `.claude/CLAUDE.md` and the reasons in `docs/architecture.md`, from the root of this repository: read
both first. This is the way to work with them.

## The bar, for every line

Program, tests, skills and pages alike. A small change is no exception.

- **Clean architecture.** Each module has one responsibility and knows only what it needs. What decides does not
  write, what writes does not decide.
- **One source of truth.** A fact is kept or computed in one place. What can be derived is not kept.
- **One point of access.** Everyone goes through the facade of a concern: `bin/ligamen` for the acts, `lib/store.sh`
  for the disk. Nobody reaches behind it.
- **An interface before what is behind it.** A module is used by its functions and their one line of contract, so
  what is behind can change alone.
- **A design pattern on purpose**, named in `docs/architecture.md`: facade, repository, port and adapter, dispatcher. A factory
  the day an object is made in more than one place; a plain function when it is enough.
- **Logic without a hole.** Every state and every order of events has an answer that was thought of, not met.
- **No repetition**, of a rule, a value, a sentence or a test.
- **No makeshift.** No special case, no patch on a symptom, no switch, nothing set then taken back. The root is fixed,
  in its home, with a test so that it cannot come back.
- **A clean repository.** No dead file, no stale page, no branch or note left behind.

## The way

1. **Say what is wrong or missing, with a proof**: a sequence that loses work, a figure, a sentence that is not true.
   Without one, change nothing.
2. **Find its home.** One act has one entry, one fact one source, one concern one small facade.

   | What you add | Its home | Pattern |
   | :- | :- | :- |
   | something that is kept, moved or removed | `lib/store.sh`, and nowhere else | repository |
   | a rule: what a state means, what was left | `state_after`, `left_as` | pure function, with its table in `tests/rules.test.sh` |
   | a software where a conversation opens again | one case of `<agent>_link`, in the file of its agent | port and adapter |
   | another agent, or what one can tell | one file of `lib/agents`, and its own packaging | port and adapter |
   | something an agent tells of a conversation | one case of `act_hook` | dispatcher |
   | something a person asks | one `act_` function, named in `bin/ligamen` | facade |

   Nothing fits: the shape is wrong. Say so and change the shape first; never a special case beside it.
3. **Design before code** when the change touches what is kept, who holds a work or how it was left. Write the model in
   ten lines and play the ordinary sequences on it: two windows, a pause then more work, taken then taken back, the
   folder gone, a full disk, a process that dies. Have it attacked by a reader who did not write it. A fix that opens
   a new hole means that the design is wrong: stop patching.
4. **Write less.** The best change removes a file, a state or a step. No option nobody asked for, no copy kept in step
   by hand, no value named twice, no dead line. A comment gives a reason that the code cannot show.
5. **Look for two homes** in your own diff: is anything written, computed or decided twice, the tests, the skills and the pages
   included? Fix it before you show it.
6. **Check.** The test is red without the change: put the fault back and see it. Then, all green:

       for sh in sh dash bash; do for test in tests/*.test.sh; do SH=$sh sh "$test"; done; done

   the shellcheck line of `.github/workflows/check.yml`, and `cd site && bun run check`, which reads the pages of
   `docs/` too: a French page that is behind its English one ends the build.
   Never on the real `~/.ligamen`: the tests make a home of their own. A hook that got slower is a fault: measure it.
7. **Have it reviewed** by an agent with a fresh context, told to break it and to answer GO or NO GO for one commit.
   What it finds is fixed at its root, then checked again. The pages say what is true now.
8. **Merge** a branch that holds all of main (main moved: merge it in and check again), green on its pull request and on
   both systems (`gh workflow run check.yml --ref <branch>`): `gh pr merge <n> --merge --match-head-commit <sha>`.
