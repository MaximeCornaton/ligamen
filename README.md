<p align="center"><img src="site/logo.svg" alt="" width="88" height="88"></p>

<h1 align="center">Ligamen</h1>

<p align="center">Your conversation stopped at a usage limit. Its work did not have to.<br>
Ligamen keeps where each conversation is, so that a new one goes on from there.</p>

<p align="center">
  <a href="https://github.com/MaximeCornaton/ligamen/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/MaximeCornaton/ligamen?color=c9421f"></a>
  <a href="LICENSE"><img alt="Apache 2.0" src="https://img.shields.io/badge/licence-Apache%202.0-14213d"></a>
  <img alt="macOS and Linux" src="https://img.shields.io/badge/macOS%20%C2%B7%20Linux-POSIX%20shell-fb6a45">
  <br><a href="https://maximecornaton.github.io/ligamen/"><b>See how it works</b></a>
</p>

A conversation that you closed in the middle of its work, that was cut, or that you left for another account takes its
context with it. With Ligamen, a new one opened in the same project tells you that work is unfinished, and goes on from
where it was when you say "go on". At a usage limit, Claude Code goes on by itself in a conversation that stays open:
Ligamen is for the others.

It is made for Claude Code. Codex comes second: see [With Codex](#with-codex) for what is and is not there yet.

## Install

In Claude Code, it needs version 2.1.214 or later, and nothing else.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

After an install, or an update by `claude plugin update ligamen@ligamen`, type `/reload-plugins` in a conversation
already open. In `claude -p`, the Agent SDK and the desktop app, that command needs 2.1.260. Only what ran with Ligamen
is known to it. To try it: `/ligamen:pause`, then open a new conversation and say "go on".

## Use

| You type | What happens |
| :- | :- |
| `/ligamen:pause` | The agent brings the work to a safe point and writes a note: the goal, the plan, what comes next. You can close the conversation. |
| `/ligamen:continue` | A new conversation reads what was kept of an earlier one, checks it, and takes the work over. |
| `/ligamen:reopen` | Every conversation of the project whose work is not finished opens again, its prompt already written. You press Enter in each. |

A conversation that was cut needs no pause: what it last said is kept at each turn.

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all |
| :- | :- | :- |
| VS Code | yes | a tab for each |
| a terminal, that of a JetBrains IDE included | yes | a window for each, on macOS and Linux, once you have sent a message there |
| the desktop app, on your machine | yes by the documentation of Claude Code, not tried yet | no link opens one: the agent gives you the prompts to paste |
| the web, in a cloud session | no: it does not see what is kept on your machine | no |

What is kept is the same everywhere on one machine: pause in one place, go on in another. Windows is not supported yet.

## With Codex

Not yet tried on a real Codex: what follows is what its documentation says.

    codex plugin marketplace add MaximeCornaton/ligamen
    codex plugin add ligamen@ligamen

No page of Codex writes out the second command: the form `ligamen@ligamen` comes from its source. Nor does one say that
its command line reads the list of plugins that this repository holds: its pages say it of its desktop app.

Then type `/hooks` in Codex and trust the hooks of Ligamen: until you do, Codex skips them.

| From | To | Expected |
| :- | :- | :- |
| Codex | Claude Code | yes: your last request and answer are kept, and a new conversation finds the work |
| Codex | Codex | a new conversation is told that work is unfinished; going on there is not shown to work |
| Claude Code | Codex | not shown to work |

Going on inside Codex, by `$ligamen:pause`, `$ligamen:continue` or `$ligamen:reopen`, rests on three things that no page
of Codex says: that the command of a plugin is found, that it learns which conversation runs it, and that a skill of a
plugin is called by that form. Codex names no process, so Ligamen cannot tell whether one of its conversations is still
open, nor that a turn failed.

## Remove it

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    codex plugin remove ligamen@ligamen
    codex plugin marketplace remove ligamen
    rm -rf ~/.ligamen

## Read more

- [docs/usage.md](docs/usage.md): what is kept and for how long, permissions, limits.
- [docs/architecture.md](docs/architecture.md): how it is built and why.
- [CLAUDE.md](CLAUDE.md): the rules for changing the code.

## Contributing

Bug reports and ideas are welcome in the issues. Code from outside is not accepted for now: see
[CONTRIBUTING.md](CONTRIBUTING.md). Security problems: [SECURITY.md](SECURITY.md).

## Licence

[Apache 2.0](LICENSE), copyright 2026 the Ligamen authors. The licence covers the code, not the name or the logo.
