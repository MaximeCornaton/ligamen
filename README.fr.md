<p align="center"><img src="site/logo.svg" alt="" width="88" height="88"></p>

<h1 align="center">Ligamen</h1>

<p align="center">Changement de compte à une limite d’usage, fenêtre fermée en plein travail, ou plantage ?<br>
Une nouvelle conversation reprend le travail.</p>

<p align="center">
  <a href="https://github.com/MaximeCornaton/ligamen/releases/latest">Dernière version</a> · <a href="LICENSE">Apache 2.0</a> · macOS et Linux
  <br><a href="https://maximecornaton.github.io/ligamen/"><b>Voir comment ça marche</b></a> · <a href="README.md">English</a>
</p>

**Limite d’usage atteinte, et un autre compte pour continuer ?** Ligamen, un plugin de Claude Code qui garde où en est
chaque conversation, doit être [installé](#installer) avant la limite. Ensuite, connectez-vous à l’autre compte
(`/login` ; dans VS Code, « Switch account » dans le menu `/`), quittez VS Code ou fermez les anciennes
conversations, une seule fois pour tous les projets, rouvrez-le sur votre projet, tapez-y `/ligamen:reopen new` et
appuyez sur Entrée dans chaque onglet. Dans un terminal, il donne une ligne à coller pour chacune. Une fenêtre par
projet.

<p align="center"><img src="docs/demo.svg" width="600" alt="Ligamen : une conversation de Claude Code est coupée par la fermeture de sa fenêtre, sa tâche en partie faite. Une nouvelle, dans le même projet, dit qu’un travail est inachevé. Sur « go on », elle reprend le travail, lit ce qui a été gardé, vérifie les fichiers et git, et le termine (film en anglais : tâche inventée, les vrais mots de Ligamen, en accéléré)."></p>

Ligamen est un plugin de Claude Code. Il garde, dans un dossier de votre machine, où en est chaque conversation, vos
messages en clair, mot de passe compris. Ouvrez-en une nouvelle dans le même projet : elle vous dit qu’un travail n’est
pas fini. Dites « continue » : elle en reprend un, lit ce qui compte, vérifie les fichiers et git, et repart de là.

- **Sans attendre.** À une limite d’usage, Claude Code continue tout seul quand elle est levée, dans une conversation
  restée ouverte. Ligamen sert à continuer tout de suite, depuis un autre compte, ou quand la fenêtre
  n’est plus là.
- **Sans tout recharger.** Une nouvelle conversation lit ce que vous avez demandé, la dernière réponse, et la note de la
  pause ou le dernier résumé.
- **Sans l’IA.** À chaque tour, un petit programme shell écrit ce qui est gardé. Votre agent n’écrit que la note d’une
  pause ; quand Claude Code résume la conversation, Ligamen demande aussi à ce résumé de garder le plan.

Ligamen parle anglais : ses messages et les titres d’une note sont en anglais.

Codex vient ensuite, pas encore essayé en conditions réelles : voir [Avec Codex](docs/usage.fr.md#avec-codex).

## Installer

Dans Claude Code, il lui faut la version 2.1.214 ou une plus récente, et rien d’autre.

    claude plugin marketplace add MaximeCornaton/ligamen
    claude plugin install ligamen@ligamen

Avec un dossier de configuration de Claude Code par compte (`CLAUDE_CONFIG_DIR`), installez-le dans chacun.

Après une installation, ou une mise à jour par `claude plugin update ligamen@ligamen`, tapez `/reload-plugins` dans
une conversation déjà ouverte. Ligamen ne connaît que ce qui a tourné avec lui. Tant qu’il n’a encore rien gardé, une
conversation qui démarre dit, à vous seul, que Ligamen est en marche. Pour le vérifier plus tard, `ls ~/.ligamen` dans
un terminal liste un dossier par conversation gardée. Pour l’essayer : `/ligamen:pause`, fermez cette conversation,
puis ouvrez-en une nouvelle et dites « continue ».

## Utiliser

| Vous tapez | Ce qui se passe |
| :- | :- |
| `/ligamen:pause` | L’agent amène le travail à un point sûr, cherche les programmes qu’il a laissés tourner, et écrit une note : le but, le plan, la suite. Vous pouvez fermer la conversation. |
| `/ligamen:reopen` | Chaque conversation du projet dont le travail n’est pas fini se rouvre, la même. Vous envoyez « go on » dans chacune. Après un changement de compte, ajoutez `new` : chacune s’ouvre comme une neuve qui reprend son travail. Celles qui ont fini sur une réponse sont nommées, pas ouvertes. |
| `/ligamen:continue` | Pour celle qui est trop grosse pour être rouverte, ou refusée : une nouvelle conversation reprend le travail, lit ce qui en a été gardé et le vérifie. Fermez d’abord la précédente : deux conversations ne doivent pas faire le même travail. |

Une conversation coupée n’a pas besoin de pause : vos demandes et sa dernière réponse sont gardées à chaque tour. Celle
qui a fini sur une réponse passe pour finie et n’est pas proposée : mettez-la en pause avant de la fermer, ou
demandez à une nouvelle de la continuer, qui peut les lister. Voir [Ce qui est proposé](docs/usage.fr.md#ce-qui-est-proposé).

## Où ça marche

| Claude Code dans | Garder, mettre en pause, continuer | Tout rouvrir |
| :- | :- | :- |
| VS Code | oui | un onglet pour chacune de celles du dossier ouvert |
| un terminal, celui d’un IDE JetBrains compris | oui | la ligne à taper pour chacune |
| l’application de bureau, sur votre machine | oui selon la documentation de Claude Code, pas encore essayé | la ligne à taper dans un terminal |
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

<!-- From README.md, e6c1317a0615 -->
