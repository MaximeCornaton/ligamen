# Utiliser Ligamen

Quand une conversation d’un agent de code s’arrête, Ligamen permet à une nouvelle de reprendre son travail. Voici
comment l’[installer](../README.fr.md#installer) et l’[utiliser](../README.fr.md#utiliser), ce qu’il garde et combien de
temps, ce qu’il vous demande, et ce qu’il ne fait pas.

## Ce qui est gardé

Dans `~/.ligamen`, un dossier par conversation : ce qui lui a été envoyé, par vous comme par des agents et des tâches,
la dernière réponse, la dernière erreur et le dernier résumé, la note d’une pause, où tourne la conversation, et les
dossiers du travail qu’elle a repris.

- Avec Codex, seuls vos messages et la dernière réponse sont gardés, avec la note d’une pause.
- Chaque message est gardé tel qu’envoyé, mot de passe compris, jusqu’à ce que son dossier parte : 30 jours après sa
  dernière écriture. Dans une conversation utilisée tous les jours, un mot de passe reste donc aussi longtemps que la
  conversation sert. La transcription de Claude Code contient le même texte sur le même disque. Un message qui ne peut
  pas être écrit, disque plein par exemple, n’est pas gardé, et la conversation continue.
- La liste du travail non terminé nomme un travail par sa note, sinon par les premiers mots du premier de ses messages
  qu’aucun relais n’a envoyé, parmi ses vingt premiers, tels qu’envoyés, sur une ligne de 60 octets : un mot de passe
  écrit là apparaît aussi dans la liste. Un travail qui en a repris d’autres est nommé par ce qu’il a repris, le
  premier repris d’abord. Un nom peut être plus ancien que le dernier message : avant que vous oubliiez un
  autre travail, l’agent vous dit ce qui lui a été demandé en dernier.
- `ligamen forget` dans une conversation marque son travail comme terminé : la note et les dossiers du travail qu’elle a
  repris partent, avec leurs messages, et ses propres messages restent. `ligamen forget <id>` enlève tout ce qui est
  gardé d’une autre conversation, sauf le travail qui lui a été repris : il reste dans chaque conversation qui en a
  repris une partie, et la commande nomme la dernière. Pour enlever un message tout de suite, supprimez le dossier, ou
  `~/.ligamen`.
- Un agent qui reprend un travail voit jusqu’à 60 Ko de messages, les deux bouts d’un long message. La place va d’abord
  à ceux qui n’ont pas la forme d’un relais : un texte qui commence par une balise que Claude Code écrit pour un agent,
  une autre session ou une tâche finie. Les autres ne sont montrés qu’une fois ceux-là tous montrés, les plus récents
  d’abord dans les deux cas. C’est une supposition : un message que vous collez avec une telle balise au début est
  classé avec eux. Ceux qui ne sont pas montrés restent sur le disque, et leur nombre est donné. Ce qui est montré va du
  plus ancien au plus récent, et celui que Ligamen 0.7.0 avait gardé vient avant les autres. Deux messages de la même
  seconde peuvent changer de place, comme n’importe lesquels une fois l’horloge de la machine reculée.
- C’est aussi sensible que vos transcriptions : seul votre compte sur la machine peut le lire, et Ligamen ne l’envoie
  nulle part. Ce qu’un agent y lit va à son modèle, comme tout fichier qu’il ouvre.
- Un travail laissé est proposé tant que son dossier est là. Quand une conversation démarre, Ligamen supprime les
  dossiers où rien n’a été écrit depuis 30 jours, quel que soit le `cleanupPeriodDays` que vous avez choisi pour les
  transcriptions. Une fois Ligamen désinstallé, ils restent jusqu’à ce que vous les retiriez.
- Quand Claude Code résume une conversation, Ligamen demande au résumé de garder le plan, les tâches planifiées, les
  branches et vos consignes et interdictions qui tiennent toujours, car il peut être tout ce qui reste.
- Pour ne rien garder d’une conversation, lancez-la avec `CLAUDE_CODE_SKIP_PROMPT_HISTORY` défini. Ligamen ne voit pas
  `--no-session-persistence`. Il n’a pas de réglage de ce genre pour Codex.

## Ce qui est proposé

Une nouvelle conversation du même projet entend parler du travail qui a été laissé : coupé avant sa réponse, arrêté par
une erreur, en attente d’une tâche, planifiée ou non, mis en pause, ou repris et pas terminé.

Une conversation fermée après sa réponse passe pour finie et n’est pas proposée, sinon chacune de celles que vous avez
fermées le serait. Mettez-la en pause avant de la fermer. Sinon, demandez à la nouvelle de la continuer :
`ligamen list` dit combien ont fini sur une réponse, `ligamen list finished` montre les vingt écrites en dernier et
dit combien il y en a d’autres, et `/ligamen:continue <id>` en reprend une. Une conversation à qui rien n’a été envoyé
n’est dans aucune des deux listes, et celle dont une autre a repris le travail n’est pas parmi les finies.

## Un travail, une conversation

Une seule conversation peut reprendre un travail, et chacune n’en continue qu’un : un deuxième demande sa propre
conversation.

## Tout mettre en pause

Tapez `/ligamen:pause all` dans une fenêtre de Claude Code : un terminal, l’extension VS Code ou l’application de bureau.
Chaque autre conversation ouverte du projet à qui un message a été envoyé est réveillée, et chacune écrit sa note et se
met en pause, en même temps. Seul ce que vous tapez le demande : demandée avec des mots, sous `-p`, ou tapée par un
script qu’un agent lance, elle met en pause cette seule conversation et dit que personne n’a été sollicité. De même là où
une autre fenêtre le demande déjà.

Celle où vous l’avez tapée se met en pause d’abord, puis attend les autres, quelque 10 minutes au plus : gardez-la
ouverte. Elle donne ensuite une ligne pour chacune des autres, avec son nom et son identifiant :

| Ligne | Ce qu’elle veut dire |
| :- | :- |
| `paused, safe to close` | Le tour qui a écrit sa note est fini, et rien ne s’est passé depuis. |
| `not paused` | Elle n’en est pas là : occupée, en attente de votre réponse, relancée après sa pause, à réveiller par une tâche, planifiée ou non, ou jamais sollicitée, comme celle ouverte après que vous avez tapé. |
| `closed before it paused` | Elle a été fermée avant. |
| `open in several windows, not asked: close all but one, then pause it there` | Deux notes se remplaceraient. Une pause tapée là dit qu’il n’est pas sûr de la fermer. |
| `cannot be asked: pause it in its own window, if it is still open` | Une conversation de Codex qui ne s’est pas mise en pause : Codex ne nomme aucun processus, et n’en réveille aucune. |

La dernière ligne est `Ligamen: all can be closed` quand la conversation où vous l’avez tapée a sa note, n’est ouverte
que dans une fenêtre et n’a rien reçu depuis, et que chaque ligne dit `paused, safe to close`. Sinon, c’est
`Ligamen: not all can be closed` : allez dans chacune des autres et mettez-la en pause là.
`Ligamen: this conversation is not paused` parle de celle où vous l’avez tapée. Là où le système ne montre pas quels
programmes tournent, comme dans certains bacs à sable, Ligamen dit qu’il ne peut pas le savoir.

- Une conversation dont Ligamen ne garde rien n’a pas de ligne : regardez une fois vos autres fenêtres.
- Une fenêtre ouverte avant que vous installiez ou mettiez à jour Ligamen n’est pas réveillée tant que Claude Code n’y
  est pas relancé. Un autre plugin qui surveille des fichiers peut remplacer la surveillance de Ligamen, avec le même
  effet.
- Dans le mode de permission par défaut, une conversation réveillée peut vous demander avant de continuer, et ne se met
  pas en pause tant que vous n’avez pas répondu. `Bash(ligamen *)` et `Skill(ligamen:pause)` dans `permissions.allow`
  de vos réglages autorisent ses propres étapes.
- Un hook Stop d’un autre plugin peut relancer une conversation après son tour, comme le fait une boucle : jusqu’à la fin
  de ce tour suivant, elle passe pour en pause.
- Codex ne nomme aucun processus : une conversation de Codex ouverte dans deux fenêtres ne peut donc pas être reconnue.
  Fermez-en une d’abord.

## Ce qui tourne encore

Un programme comme une base de test peut survivre à la conversation qui l’a lancé. `ligamen running` liste, pour l’agent
qui met en pause ou reprend un travail, les programmes qui portent l’identifiant de cette conversation, ou d’un travail
qu’elle a repris et dont Ligamen sait la conversation fermée : numéro de processus, âge, nom et dossier, jamais une
ligne de commande. D’un arbre, seul le sommet est montré. Ligamen n’en arrête aucun : la ligne qui finit sa réponse,
quelle qu’elle soit, dit quand l’agent doit en arrêter un.

Pas listés : ce qui dépend encore de l’agent, un programme qui a un terminal ou en a un sous lui, et un programme qui a
sous lui un agent que Ligamen sait ouvert.

La liste peut en manquer :

- ce qui tourne dans un conteneur ;
- un programme qui cache son environnement, comme `/bin/sh` et `/bin/sleep` d’Apple, ou qui change de nom, comme un
  programme Node peut le faire, un serveur Next peut-être ;
- tout ce qui vient de Codex : Ligamen ne sait pas encore dire ce qu’il laisse en marche.

Là où le système ne montre pas les autres programmes ou le processus de l’agent, comme dans certains bacs à sable,
Ligamen dit qu’il ne peut pas le savoir.

La liste peut aussi montrer ce qui n’a pas été laissé :

- un agent que Ligamen n’a jamais enregistré, une fois détaché : lancé sans son historique, un Codex lancé depuis un
  shell de Claude Code, ou un agent sans le plugin ;
- un éditeur ou un navigateur que l’agent a ouvert, qui porte peut-être l’identifiant : pas essayé ;
- un programme dont un autre se sert : lancé dans une deuxième fenêtre de la même conversation, ou, dans une
  conversation restée ouverte après la reprise de son travail, un programme dont se sert désormais celle qui l’a repris ;
- sur macOS, un programme dont l’environnement ne contient le texte ` CLAUDE_CODE_SESSION_ID=<id>` que dans une
  autre valeur.

## Les dossiers temporaires

Claude Code peut donner à une conversation un dossier temporaire, et ce que les agents y copient ou y construisent peut
peser plusieurs Go. Il reste [aussi longtemps que la transcription](https://code.claude.com/docs/en/claude-directory),
30 jours par défaut, ou jusqu’à ce que le système le vide. Une pause n’en retire rien. Une fois le travail fini,
l’agent qui l’avait repris vous dit où sont ceux qui restent, ce qu’ils pèsent et contiennent, et retire ce que vous
acceptez de perdre. Ce qu’une conversation laisse quand elle finit son propre travail, ou quand vous lancez
`ligamen forget <id>`, reste jusqu’à ce que Claude Code ou le système le vide. La commande `ligamen` elle-même n’en
retire aucun.

## Permissions

Dans Claude Code, les skills autorisent leurs propres commandes, mais seulement jusqu’à votre message suivant : Claude
Code peut donc vous demander votre accord pour la dernière, `ligamen forget`. Avec `Bash(ligamen *)` dans
`permissions.allow` de vos réglages, il ne le demande pas.

Codex demande avant qu’une commande écrive hors de l’espace de travail, où se trouve `~/.ligamen`.

## Depuis une copie

Pour utiliser une copie du dépôt de Ligamen là où elle est, donnez son chemin à la place de `MaximeCornaton/ligamen`
dans la première des deux commandes d’installation.

## Avec Codex

Pas encore essayé sur un vrai Codex : voici ce que dit sa documentation.

    codex plugin marketplace add MaximeCornaton/ligamen
    codex plugin add ligamen@ligamen

Aucune page de Codex n’écrit la deuxième commande : la forme `ligamen@ligamen` vient de son code. Aucune ne dit non plus
que sa ligne de commande lit la liste de plugins du dépôt de Ligamen : ses pages le disent de son application de bureau.

Tapez ensuite `/hooks` dans Codex et faites confiance aux hooks de Ligamen : d’ici là, Codex les ignore.

| De | Vers | Attendu |
| :- | :- | :- |
| Codex | Claude Code | oui : vos messages et la dernière réponse sont gardés, et une nouvelle conversation trouve le travail |
| Codex | Codex | une nouvelle conversation apprend qu’un travail est inachevé ; rien ne montre encore qu’on puisse y continuer |
| Claude Code | Codex | rien ne le montre encore |

Continuer dans Codex, par `$ligamen:pause`, `$ligamen:continue` ou `$ligamen:reopen`, repose sur trois choses qu’aucune
page de Codex ne dit : que la commande d’un plugin est trouvée, qu’elle apprend quelle conversation la lance, et qu’un
skill de plugin s’appelle sous cette forme. Codex ne nomme aucun processus : Ligamen ne peut donc pas dire si une de ses
conversations est encore ouverte, ni qu’un tour a échoué.

Pour l’y retirer :

    codex plugin remove ligamen@ligamen
    codex plugin marketplace remove ligamen

## Ce qu’il ne fait pas

- Il ne vous connecte jamais, ne change pas de compte et ne déplace aucun travail de lui-même.
- Il ne ferme pas de conversation, et n’appuie pas sur Entrée à votre place.
- Il garde le dernier tour terminé, pas ce qui s’est passé ensuite : l’agent qui reprend vérifie les fichiers et git.
- Il ne reconnaît pas vos messages parmi ceux des agents et des tâches : il devine seulement, à leur début, lesquels
  montrer d’abord.
- Un message retiré avec la flèche du haut est gardé : son hook avait tourné. Ce qui est tapé après `/compact`, sur la
  même ligne, ne l’est pas.
- Avant Claude Code 2.1.323, le résumé gardé peut être celui d’un agent.
- Un message en attente derrière `/clear` peut être gardé avec la conversation d’avant : vu avec Claude Code 2.1.290, pas
  avec 2.1.355.
- Un fork n’a pas les messages de la conversation dont il vient.
- Une fenêtre qui meurt pendant le tour d’un message en attente laisse son travail passer pour répondu : il n’est donc
  pas proposé. `ligamen list finished` le montre.
- Une conversation fermée après un tour que vous avez interrompu passe pour coupée.
- Il ne peut pas savoir qu’un travail est fini : une fois mis en pause ou repris, il est proposé jusqu’à ce qu’un agent
  ou vous le disiez, ou que son dossier soit supprimé.
- Un dossier qui n’est dans aucun dépôt git est son propre projet. Si votre dossier personnel est un dépôt, tous ceux
  qu’il contient font un seul projet.
- Codex ne nomme aucun processus : Ligamen ne peut pas dire si une de ses conversations est encore ouverte tant que
  Codex n’y a pas mis fin, ce qu’il fait quand il se ferme, quand la conversation est archivée ou supprimée, ou quand
  elle est restée 30 minutes sans rien faire et ouverte nulle part. D’ici là, son travail est proposé comme
  `cut, or still at work` (coupé, ou encore en cours) : fermez Codex avant de continuer ailleurs.
- Dans un Codex lancé depuis un shell de Claude Code, ou un Claude Code lancé depuis un shell de Codex, les commandes de
  Ligamen qui ont besoin de savoir qui tourne sont refusées : lancez le second depuis son propre shell.
- Un `/clear` tapé entre une mise à jour et `/reload-plugins` laisse la conversation d’avant passer pour ouverte jusqu’à
  la fermeture de sa fenêtre.
- Ligamen 0.5.0, sur la même machine, prend une conversation Codex ouverte pour fermée : mettez les deux à jour.
- Une conversation que vous passez en arrière-plan continue sous un autre identifiant : la première peut donc passer
  pour coupée.

<!-- From docs/usage.md, e3b2e0f5c3a4 -->
