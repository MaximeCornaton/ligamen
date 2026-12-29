<p align="center"><img src="site/logo.svg" alt="" width="88" height="88"></p>

<h1 align="center">Ligamen</h1>

<p align="center">A window closed mid-task, a crash, or a usage limit you will not wait out?<br>
A new conversation takes the work over.</p>

<p align="center">
  <a href="https://github.com/MaximeCornaton/ligamen/releases/latest">Latest release</a> · <a href="LICENSE">Apache 2.0</a> · macOS and Linux
  <br><a href="https://maximecornaton.github.io/ligamen/"><b>See how it works</b></a> · <a href="README.fr.md">Français</a>
</p>

<p align="center"><img src="docs/demo.svg" width="600" alt="Ligamen: a conversation of Claude Code is cut when its window is closed, its task part done. A new one in the same project says that work is unfinished. On “go on” it reads what was kept, checks the files and git, takes the work over and finishes it (made-up task, Ligamen's real words, sped up)."></p>

Ligamen is a plugin of Claude Code. It keeps, in a folder on your machine, where each conversation is, your messages in
clear, a password in them too. Open a new one in the same project: it tells you that work is unfinished. Say "go on",
and it reads what matters, checks the files and git, and goes on from there.

- **Without waiting.** At a usage limit, Claude Code goes on by itself once the limit resets, in a conversation that
  stays open. Ligamen is for going on now, from another account that you signed in to, or after the window is gone.
- **Without loading everything again.** `claude --resume` opens the same conversation with all that was said in it. With
  Ligamen the new one reads what you asked and the last answer, and the note of the pause or the last summary if there was one.
- **Without the AI.** At each turn, a small shell program writes what is kept. Your agent writes only the note of a
  pause; when Claude Code sums the conversation up, Ligamen asks that summary to hold the plan too.

Ligamen speaks English: its messages and the headings of a note are in English.

Codex comes second, not yet tried on a real one: see [With Codex](docs/usage.md#with-codex).

## Install

In Claude Code, it needs version 2.1.214 or later, and nothing else.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

After an install, or an update by `claude plugin update ligamen@ligamen`, type `/reload-plugins` in a conversation
already open. Only what ran with Ligamen is known to it. While it has kept nothing yet, a conversation that starts
says that Ligamen is on, to you only. To check later, `ls ~/.ligamen` in a terminal lists a folder for each
conversation that it keeps. To try it: `/ligamen:pause`, close that conversation, then open a new one and say "go on".

## Use

| You type | What happens |
| :- | :- |
| `/ligamen:pause` | The agent brings the work to a safe point, looks for programs it left running, and writes a note: the goal, the plan, what comes next. You can close the conversation. |
| `/ligamen:pause all` | Every other open Claude Code conversation of the project is asked to pause too, at the same time. The one you typed it in then says which can be closed: see [Pause all](docs/usage.md#pause-all). |
| `/ligamen:continue` | A new conversation reads what was kept of an earlier one, checks it, and takes the work over. Close the earlier one if it still waits for its limit: two must not do the same work. |
| `/ligamen:reopen` | Every conversation of the project whose work is not finished opens again, its prompt already written. You press Enter in each. |

A conversation that was cut needs no pause: what you asked and its last answer are kept at each turn. One that you close
after its answer is read as finished and not offered: pause it first, or ask a new one to continue it, which can list
those. See [What is offered](docs/usage.md#what-is-offered).

## Where it works

| Claude Code in | Keep, pause, go on | Reopen all |
| :- | :- | :- |
| VS Code | yes | a tab for each |
| a terminal, that of a JetBrains IDE included | yes | a window for each, on macOS and Linux, once you have sent a message there |
| the desktop app, on your machine | yes by the documentation of Claude Code, not tried yet | no link opens one: the agent gives you the prompts to paste |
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
