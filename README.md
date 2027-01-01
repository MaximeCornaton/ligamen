<p align="center"><img src="site/logo.svg" alt="" width="88" height="88"></p>

<h1 align="center">Ligamen</h1>

<p align="center">Changing account at a usage limit, a window closed mid-task, or a crash?<br>
A new conversation takes the work over.</p>

<p align="center">
  <a href="https://github.com/MaximeCornaton/ligamen/releases/latest">Latest release</a> · <a href="LICENSE">Apache 2.0</a> · macOS and Linux
  <br><a href="https://maximecornaton.github.io/ligamen/"><b>See how it works</b></a> · <a href="README.fr.md">Français</a>
</p>

**Usage limit reached, and another account to go on with?** Ligamen, a plugin of Claude Code that keeps where each
conversation is, has to be [installed](#install) before the limit. Then sign in to the other account (`/login`; in VS
Code, "Switch account" in the `/` menu), quit VS Code or close the old conversations, once for all projects, open it
again on your project, type `/ligamen:reopen new` there and press Enter in each tab. In a terminal, it gives a line to
paste for each. One window for each project.

<p align="center"><img src="docs/demo.svg" width="600" alt="Ligamen: a conversation of Claude Code is cut when its window is closed, its task part done. A new one in the same project says that work is unfinished. On “go on” it takes the work over, reads what was kept, checks the files and git, and finishes it (made-up task, Ligamen's real words, sped up)."></p>

Ligamen is a plugin of Claude Code. It keeps, in a folder on your machine, where each conversation is, your messages in
clear, a password in them too. Open a new one in the same project: it tells you that work is unfinished. Say "go on",
and it takes one over: it reads what matters, checks the files and git, and goes on from there.

- **Without waiting.** At a usage limit, Claude Code goes on by itself once the limit resets, in a conversation that
  stays open. Ligamen is for going on now, from another account, or after the window is gone.
- **Without loading everything again.** A new conversation reads what you asked, the last answer, and the note of the
  pause or the last summary.
- **Without the AI.** At each turn, a small shell program writes what is kept. Your agent writes only the note of a
  pause; when Claude Code sums the conversation up, Ligamen asks that summary to hold the plan too.

Ligamen speaks English: its messages and the headings of a note are in English.

Codex comes second, not yet tried on a real one: see [With Codex](docs/usage.md#with-codex).

## Install

In Claude Code, it needs version 2.1.214 or later, and nothing else.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

With a configuration folder of Claude Code for each account (`CLAUDE_CONFIG_DIR`), install it in each.

After an install, or an update by `claude plugin update ligamen@ligamen`, type `/reload-plugins` in a conversation
already open. Only what ran with Ligamen is known to it. While it has kept nothing yet, a conversation that starts
says that Ligamen is on, to you only. To check later, `ls ~/.ligamen` in a terminal lists a folder for each
conversation that it keeps. To try it: `/ligamen:pause`, close that conversation, then open a new one and say "go on".

## Use

| You type | What happens |
| :- | :- |
| `/ligamen:pause` | The agent brings the work to a safe point, looks for programs it left running, and writes a note: the goal, the plan, what comes next. You can close the conversation. |
| `/ligamen:reopen` | Every conversation of the project whose work is not finished opens again, the same one. You send "go on" in each. After a change of account, add `new`: each opens as a new one that takes its work over. Those that ended with an answer are named, not opened. |
| `/ligamen:continue` | For one too large to open again, or refused: a new conversation takes the work over, reads what was kept of it and checks it. Close the earlier one first: two must not do the same work. |

A conversation that was cut needs no pause: what you asked and its last answer are kept at each turn. One that ended
with an answer is read as finished and not offered: pause it before you close it, or ask a new one to continue it, which
can list those. See [What is offered](docs/usage.md#what-is-offered).

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all |
| :- | :- | :- |
| VS Code | yes | a tab for each of the open folder |
| a terminal, that of a JetBrains IDE included | yes | the line to type for each |
| the desktop app, on your machine | yes by the documentation of Claude Code, not tried yet | the line to type in a terminal |
| the web, in a cloud session | no: it does not see what is kept on your machine | no |

What is kept is the same everywhere on one machine: pause in one place, go on in another. In the desktop app, `claude -p`
and the Agent SDK, `/reload-plugins` needs version 2.1.260. Windows is not supported yet.

## Remove it

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    rm -rf ~/.ligamen
    rm -rf ~/.claude/plugins/cache/ligamen

Claude Code keeps a copy of a plugin for a while after it is uninstalled: the last line removes that of Ligamen.

## Read more

- [docs/usage.md](docs/usage.md): what is kept and for how long, permissions, limits.
- [docs/recover.md](docs/recover.md): get your work back after a limit, a closed window or a crash, even without Ligamen.
- [docs/architecture.md](docs/architecture.md): how it is built and why.
- [.claude/CLAUDE.md](.claude/CLAUDE.md): the rules for changing the code.
- [Legal and privacy](site/legal.md): the publisher, the licence, and what is kept or sent.

## Contributing

Bug reports and ideas are welcome in the issues. Code from outside is not accepted for now: see
[CONTRIBUTING.md](CONTRIBUTING.md). Security problems: [SECURITY.md](SECURITY.md).

## Licence

[Apache 2.0](LICENSE), copyright 2026 the Ligamen authors. The licence covers the code, not the name or the logo.
