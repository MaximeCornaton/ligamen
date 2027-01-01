# Reprendre une conversation Claude Code interrompue

Comment retrouver une session Claude Code et ses fichiers après une limite d’usage, une fenêtre fermée ou un plantage,
avec ce que gardent Claude Code et git. Lisez dans l’ordre, et arrêtez-vous dès que vous avez retrouvé votre travail.
Vérifié le 26 décembre 2026 dans la documentation, en anglais, donnée à la fin de chaque partie.

## Après une limite d’usage

Laissez la conversation ouverte. Dans un terminal, avec un abonnement claude.ai, Claude Code (2.1.234 ou plus récent)
attend que la limite soit levée, puis continue tout seul. `Esc`, quand rien n’est saisi, arrête cette attente, et fermer
la conversation aussi : rouvrez-la comme expliqué plus bas, et envoyez un message une fois la limite levée. Si la
limite a été levée pendant que l’ordinateur était en veille, appuyez sur `Enter` quand Claude Code l’annonce.

Avec un autre compte pour continuer, et [Ligamen](#la-prochaine-fois-avec-ligamen) installé avant la limite, pas besoin
d’attendre.

- `/usage` montre vos limites et l’heure où chacune sera levée.
- `/rate-limit-options` montre comment continuer : attendre, acheter de l’usage en plus ou passer à un abonnement
  supérieur. Si la limite n’est levée que dans plus de 24 heures, Claude Code n’attend pas de lui-même : demandez-le-lui
  ici.
- `/model` suffit quand seule la limite d’Opus ou celle de Sonnet est atteinte : prenez un modèle d’une autre famille.

Documentation :
[attendre la fin d’une limite](https://code.claude.com/docs/en/interactive-mode#wait-for-a-usage-limit-to-reset),
[les limites](https://code.claude.com/docs/en/errors#youve-hit-your-session-limit).

## Après une fenêtre fermée ou un plantage

Claude Code enregistre chaque conversation au fur et à mesure et, par défaut, supprime celle qui n’a pas servi depuis
30 jours, sauf celles de l’application de bureau. Il le fait après le démarrage d’une conversation : pour en garder une
ancienne, augmentez d’abord `cleanupPeriodDays` dans `~/.claude/settings.json`. Ensuite, dans le dossier où vous
travailliez :

- `claude --continue` rouvre la dernière conversation.
- `claude --resume` affiche une liste où choisir. `Ctrl+W` y ajoute les autres worktrees du dépôt, et `Ctrl+A` tous les
  projets de la machine.
- `/resume` affiche la même liste depuis une conversation. On y retrouve aussi celle qu’on a quittée par `/clear`.
- Dans VS Code, le bouton **Session history** liste celles du dossier ouvert. Au bout de 14 jours sans activité, elles
  passent dans **Archived sessions**.

Les commandes qui tournaient en arrière-plan ne repartent pas avec la conversation.

Documentation : [les sessions](https://code.claude.com/docs/en/sessions#resume-a-session),
[VS Code](https://code.claude.com/docs/en/vs-code-guide#find-a-missing-session),
[combien de temps elles sont gardées](https://code.claude.com/docs/en/settings-reference#cleanupperioddays).

## Revenir en arrière

`/rewind`, ou deux fois `Esc` quand rien n’est saisi, affiche la liste de vos messages. Choisissez-en un, puis ce qui
doit revenir à ce moment-là : le code, la conversation ou les deux. Cela marche encore après `--continue` ou `--resume`.

- Avant, commitez ou copiez vos propres modifications : le retour en arrière peut les effacer dans un fichier que Claude
  a modifié lui aussi.
- Un fichier que seules des commandes ont changé reste tel quel, et en général celui que seul un sous-agent a modifié
  aussi. Pour ceux-là, passez par git.

Documentation : [les points de retour](https://code.claude.com/docs/en/checkpointing#rewind-and-summarize),
[leurs limites](https://code.claude.com/docs/en/checkpointing#limitations).

## Retrouver les fichiers avec git

Vos fichiers sont sur votre disque, pas dans la conversation. Si l’un d’eux n’est pas comme vous l’attendiez, cherchez
dans cet ordre :

- `git status` : ce qui est modifié ou nouveau dans ce dossier, et pas encore commité.
- `git worktree list` : les autres dossiers du dépôt. Le travail est peut-être dans l’un d’eux.
- `git stash list` : ce qui a été mis de côté. `git stash apply` remet le dernier en place, et le garde dans la liste.
- `git reflog`, dans le dossier où le travail a été fait : les commits par où il est passé, même ceux qui ne sont plus
  dans aucune branche.
  `git branch <name> <commit>` en remet un dans une branche.

Ce qui n’a jamais été ajouté, mis de côté ni commité n’est pas dans git.

Documentation : [status](https://git-scm.com/docs/git-status), [worktree](https://git-scm.com/docs/git-worktree),
[stash](https://git-scm.com/docs/git-stash), [reflog](https://git-scm.com/docs/git-reflog).

## La prochaine fois, avec Ligamen

Cette page est écrite par l’auteur de Ligamen, un plugin gratuit de Claude Code. Il rouvre les conversations pas finies,
ou laisse une nouvelle reprendre le travail sans tout recharger. À une limite, cela n’aide que depuis un autre compte :
connectez-vous-y, quittez VS Code ou fermez les conversations, une seule fois pour tous les projets, rouvrez-le, tapez
`/ligamen:reopen new`, comme [expliqué ici](usage.fr.md#après-un-changement-de-compte). Il ne connaît que les
conversations qui ont tourné avec lui : il ne peut pas en retrouver une d’avant [son installation](../README.fr.md#installer).

<!-- From docs/recover.md, 9a4de068c2a0 -->
