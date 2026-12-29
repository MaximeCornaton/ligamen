<p align="center"><img src="site/logo.svg" alt="" width="88" height="88"></p>

<h1 align="center">Ligamen</h1>

<p align="center">Fenêtre fermée en plein travail, plantage, ou limite d’usage dont vous ne voulez pas attendre la fin ?<br>
Une nouvelle conversation reprend le travail.</p>

<p align="center">
  <a href="https://github.com/MaximeCornaton/ligamen/releases/latest">Dernière version</a> · <a href="LICENSE">Apache 2.0</a> · macOS et Linux
  <br><a href="https://maximecornaton.github.io/ligamen/"><b>Voir comment ça marche</b></a> · <a href="README.md">English</a>
</p>

<p align="center"><img src="docs/demo.svg" width="600" alt="Ligamen : une conversation de Claude Code est coupée par la fermeture de sa fenêtre, sa tâche en partie faite. Une nouvelle, dans le même projet, dit qu’un travail est inachevé. Sur « go on », elle lit ce qui a été gardé, vérifie les fichiers et git, reprend le travail et le termine (film en anglais : tâche inventée, les vrais mots de Ligamen, en accéléré)."></p>

Ligamen est un plugin de Claude Code. Il garde, dans un dossier de votre machine, où en est chaque conversation, vos
messages en clair, mot de passe compris. Ouvrez-en une nouvelle dans le même projet : elle vous dit qu’un travail n’est
pas fini. Dites « continue » : elle lit ce qui compte, vérifie les fichiers et git, et reprend à partir de là.

- **Sans attendre.** À une limite d’usage, Claude Code continue tout seul quand elle est levée, dans une conversation
  restée ouverte. Ligamen sert à continuer tout de suite, depuis un autre compte auquel vous vous êtes connecté, ou quand
  la fenêtre n’est plus là.
- **Sans tout recharger.** `claude --resume` rouvre la même conversation avec tout ce qui s’y est dit. Avec Ligamen, la
  nouvelle lit ce que vous avez demandé et la dernière réponse, et la note de la pause ou le dernier résumé s’il y en a un.
- **Sans l’IA.** À chaque tour, un petit programme shell écrit ce qui est gardé. Votre agent n’écrit que la note d’une
  pause ; quand Claude Code résume la conversation, Ligamen demande aussi à ce résumé de garder le plan.

Ligamen parle anglais : ses messages et les titres d’une note sont en anglais.

Codex vient ensuite, pas encore essayé en conditions réelles : voir [Avec Codex](docs/usage.fr.md#avec-codex).

## Installer

Dans Claude Code, il lui faut la version 2.1.214 ou une plus récente, et rien d’autre.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

Après une installation, ou une mise à jour par `claude plugin update ligamen@ligamen`, tapez `/reload-plugins` dans
une conversation déjà ouverte. Ligamen ne connaît que ce qui a tourné avec lui. Tant qu’il n’a encore rien gardé, une
conversation qui démarre dit, à vous seul, que Ligamen est en marche. Pour le vérifier plus tard, `ls ~/.ligamen` dans
un terminal liste un dossier par conversation gardée. Pour l’essayer : `/ligamen:pause`, fermez cette conversation,
puis ouvrez-en une nouvelle et dites « continue ».

## Utiliser

| Vous tapez | Ce qui se passe |
| :- | :- |
| `/ligamen:pause` | L’agent amène le travail à un point sûr, cherche les programmes qu’il a laissés tourner, et écrit une note : le but, le plan, la suite. Vous pouvez fermer la conversation. |
| `/ligamen:pause all` | Chaque autre conversation de Claude Code ouverte dans le projet est priée de se mettre aussi en pause, en même temps. Celle où vous l’avez tapé dit ensuite lesquelles peuvent être fermées : voir [Tout mettre en pause](docs/usage.fr.md#tout-mettre-en-pause). |
| `/ligamen:continue` | Une nouvelle conversation lit ce qui a été gardé d’une précédente, le vérifie, et reprend le travail. Fermez la précédente si elle attend encore la fin de sa limite : deux conversations ne doivent pas faire le même travail. |
| `/ligamen:reopen` | Chaque conversation du projet dont le travail n’est pas fini se rouvre, son message déjà écrit. Vous appuyez sur Entrée dans chacune. |

Une conversation coupée n’a pas besoin de pause : vos demandes et sa dernière réponse sont gardées à chaque tour. Une
conversation que vous fermez après sa réponse passe pour finie et n’est pas proposée : mettez-la en pause d’abord, ou
demandez à une nouvelle de la continuer, qui peut les lister. Voir [Ce qui est proposé](docs/usage.fr.md#ce-qui-est-proposé).

## Où ça marche

| Claude Code dans | Garder, mettre en pause, continuer | Tout rouvrir |
| :- | :- | :- |
| VS Code | oui | un onglet par conversation |
| un terminal, celui d’un IDE JetBrains compris | oui | une fenêtre par conversation, sur macOS et Linux, une fois que vous y avez envoyé un message |
| l’application de bureau, sur votre machine | oui selon la documentation de Claude Code, pas encore essayé | aucun lien n’en ouvre une : l’agent vous donne les messages à coller |
| le web, dans une session cloud | non : elle ne voit pas ce qui est gardé sur votre machine | non |

Ce qui est gardé est le même partout sur une machine : mettez en pause à un endroit, continuez à un autre. Dans
l’application de bureau, `claude -p` et l’Agent SDK, `/reload-plugins` demande la version 2.1.260. Windows n’est pas
encore pris en charge.

## Le retirer

    claude plugin uninstall ligamen@ligamen
    claude plugin marketplace remove ligamen
    rm -rf ~/.ligamen
    rm -rf ~/.claude/plugins/cache/ligamen

Claude Code garde un temps la copie d’un plugin désinstallé : la dernière ligne retire celle de Ligamen.

## En savoir plus

- [docs/usage.fr.md](docs/usage.fr.md) : ce qui est gardé et combien de temps, les permissions, les limites.
- [docs/recover.fr.md](docs/recover.fr.md) : retrouver son travail après une limite, une fenêtre fermée ou un plantage,
  même sans Ligamen.
- [docs/architecture.fr.md](docs/architecture.fr.md) : comment il est construit, et pourquoi.
- [.claude/CLAUDE.md](.claude/CLAUDE.md) : les règles pour changer le code (en anglais).
- [Mentions légales et confidentialité](site/legal.fr.md) : l’éditeur, la licence, et ce qui est gardé ou envoyé.

## Contribuer

Les rapports de bugs et les idées sont les bienvenus dans les issues. Le code venu de l’extérieur n’est pas accepté pour
l’instant : voir [CONTRIBUTING.md](CONTRIBUTING.md). Problèmes de sécurité : [SECURITY.md](SECURITY.md).

## Licence

[Apache 2.0](LICENSE), copyright 2026 les auteurs de Ligamen. La licence couvre le code, pas le nom ni le logo.

<!-- From README.md, 7abc8c740146 -->
