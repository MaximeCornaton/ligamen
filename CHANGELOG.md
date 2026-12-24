# Changelog

## Unreleased: 0.5.0

- `/ligamen:reopen` works in a terminal too: a window for each conversation, in the folder of its work.
- A new conversation is told in one line how many were left, no longer in one long line for each.
- Work that was left is offered for 7 days instead of 3.
- A pause keeps the name of the conversation, the prompts of the scheduled jobs and the briefs of the agents,
  which nothing else holds once it is closed.
- A new conversation tells you too, not only its agent, that work was left.
- Whatever follows a pause, its work is offered until another conversation takes it over, or until you say to
  forget it. When the one that took it over stops in turn, it is offered with the same note.
- To go on with a conversation starts again what its pause stopped, without a second question.
- `ligamen read` says when each thing was written.
- A conversation that closes while a scheduled job was to wake it is offered too.
- Rewritten: one word holds the state of a conversation, one module touches the disk. Hooks are faster.
- What 0.4.0 and earlier kept is not read by this version: pause again what you want to go on with.
