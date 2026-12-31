# Utiliser Ligamen

Quand une conversation d’un agent de code s’arrête, Ligamen la rouvre, ou permet à une nouvelle de reprendre son
travail. Voici comment l’[installer](../README.fr.md#installer) et l’[utiliser](../README.fr.md#utiliser), ce qu’il
garde et combien de temps, ce qu’il vous demande, et ce qu’il ne fait pas.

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
  qu’aucun relais n’a envoyé, parmi ses 20 premiers, tels qu’envoyés, sur une ligne de 60 octets : un mot de passe
  écrit là apparaît aussi dans la liste. Ce que VS Code écrit avant un message, comme pour le fichier qu’il montre ou les
  lignes qui y sont sélectionnées, ne fait pas partie du nom, pas plus que les lignes qui ne sont qu’une balise
  ouvrante, 5 au plus : d’un message qui commence par un long collage, le nom est fait des premiers mots collés. Un
  travail qui en a repris d’autres est nommé par ce qu’il a repris, le premier repris d’abord. Un nom peut être plus
  ancien que le dernier message : avant que vous oubliiez un autre travail, l’agent vous dit ce qui lui a été demandé en
  dernier.
- Pour marquer fini le travail d’une conversation, demandez à son agent de lancer `ligamen forget` : la note et les
  dossiers du travail qu’elle a repris disparaissent, avec leurs messages, et ses propres messages restent. Demandez à
  l’agent de lancer `ligamen forget <id>` pour supprimer tout ce qui est gardé d’une autre, sauf le travail qui lui a
  été repris : il reste chez chaque conversation qui en a pris, et la commande nomme la dernière. Pour supprimer un
  message tout de suite, effacez le dossier, ou `~/.ligamen`.
- Un agent qui reprend un travail reçoit, du même geste, une fiche de 28 Ko au plus : comment le travail a été laissé ;
  ce qui lui a été envoyé depuis 10 minutes avant sa note, le temps d’en écrire une, jusqu’à 7 Ko de messages, les plus
  récents qui tiennent, les deux bouts d’un long message ; le nom du résumé et des entrées de hook écrits depuis lors ;
  et, à la fin, la note, entière jusqu’à 18 Ko. Sans note, les messages les plus récents, le dernier résumé et la
  dernière fin de tour. Avec ou sans note, ce que demande un message peut être déjà fait : l’agent a pour consigne de
  vérifier avant d’agir, et de vous demander d’abord là où le faire deux fois causerait du tort. Une note n’est jamais
  coupée : au-delà de sa limite, la fiche donne son nom, à lire en entier. Un message qui a la forme d’un relais, un
  texte qui commence par une balise que Claude Code écrit pour un agent, une autre session ou une tâche finie, n’est pas
  montré, seulement compté avec ceux qui n’ont pas tenu. C’est une supposition : un message que vous collez avec une
  telle balise au début est compté aussi. Tous restent sur le disque, avec la dernière réponse, les tâches de fond et
  les tâches planifiées. `ligamen read <id>` affiche la même fiche et ne déplace rien, et après une reprise il répond à
  votre propre identifiant. Un message que Ligamen 0.7.0 avait gardé compte comme écrit avant les autres. Deux messages
  de la même seconde peuvent changer de place, comme n’importe lesquels une fois l’horloge de la machine reculée.
  L’heure d’une note est celle de son fichier : copiez `~/.ligamen` en gardant les dates, comme avec `cp -pR`.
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
une erreur, en attente d’une tâche, planifiée ou non, mis en pause, ou repris et pas terminé. S’il y en a plusieurs, elle
nomme aussi `/ligamen:reopen`. Une conversation que vous reprenez depuis un autre dossier est proposée dans les deux
projets.

Une conversation qui a fini sur une réponse passe pour finie et n’est pas proposée, sinon chacune de celles que vous avez
fermées le serait. Mettez-la en pause avant de la fermer. Sinon, demandez à la nouvelle de la continuer : à votre
demande, son agent lance `ligamen list finished`, qui montre les 20 écrites en dernier et dit combien il y en a
d’autres, et `/ligamen:continue <id>` en reprend une. Une conversation à qui rien n’a été envoyé
n’est dans aucune des deux listes, ni celle à qui n’a été envoyé que `/ligamen:reopen`, et celle dont une autre a repris le travail n’est pas parmi les finies.

## Les rouvrir

`/ligamen:reopen` rouvre les mêmes conversations, par leur identifiant. De chacune, il donne son nom et la ligne à coller
dans un terminal, `claude --resume <id> "go on"`, après un `cd` vers son dossier. Dans
VS Code, il ouvre aussi un onglet, `go on` déjà écrit, pour celle qui est fermée et du dossier de la fenêtre. La ligne
demande la commande `claude`, que l’extension VS Code n’ajoute pas : voir
[son installation](https://code.claude.com/docs/en/setup). Il finit en nommant les conversations qui ont fini sur une
réponse, les 5 écrites en dernier, chacune avec quoi taper pour la continuer. `/ligamen:continue` est pour celle qui est
trop grosse pour être relue, ou refusée. [Après un changement de compte](#après-un-changement-de-compte), les inachevées
s’ouvrent plutôt comme des neuves.

- La même conversation n’est pas rouverte tant qu’elle est ouverte, ou peut l’être : deux fenêtres sur une
  conversation peuvent perdre des messages. Fermez-la avant de taper sa ligne.
- Celle dont une autre a repris le travail précédent n’est pas rouverte : cette autre est nommée. Sa ligne vient sans
  `go on`, qui reprendrait ce travail.
- Un onglet s’ouvre dans la fenêtre au premier plan : restez-y jusqu’à ce que tous soient là. Celui qui ne montre aucun
  message d’avant est une conversation neuve : n’y envoyez rien, fermez-le et tapez la ligne.
- Un onglet demande la version 2.1.72 de l’extension VS Code. Si la conversation n’existe plus, comme après sa
  suppression par Claude Code à 30 jours, une nouvelle démarre à sa place, et il le dit depuis 2.1.336.
- Dans l’application de bureau de ChatGPT, une conversation de Codex s’ouvre sans rien d’écrit. Une conversation n’est
  rouverte que par son propre agent.
- Une conversation rouverte qui envoie 150 000 tokens ou plus à chaque requête vous est dite grosse. Il faut Claude Code
  2.1.251.

## Un travail, une conversation

Une seule conversation peut reprendre un travail, et chacune n’en continue qu’un : un deuxième demande sa propre
conversation.

Une conversation ouverte n’est pas reprise : fermez-la d’abord, ou, si elle reste ouverte après un `/clear`, fermez
aussi cette fenêtre-là et continuez depuis une autre. Sur votre parole qu’elle est arrêtée, l’agent ne reprend le
travail d’une conversation ouverte que dans deux cas : son dernier tour a échoué, ou elle est en pause et au repos,
c’est-à-dire que le tour qui a écrit sa note est fini, qu’aucune tâche, planifiée ou non, ne doit la réveiller et que
rien n’y a été tapé depuis. Une réponse seule ne suffit pas : un message tapé pendant un tour peut encore attendre.
Fermez quand même l’ancienne : ce qu’on y tape la relance, celle qui est à une limite d’usage continue toute seule quand
la limite est levée, et un message mis en attente avant l’écriture de la note peut être traité après elle. Quand on ne
peut pas savoir si une conversation est ouverte, l’agent reprend aussi le travail sur votre parole.

## Après un changement de compte

Après un changement de compte, Claude Code peut ne pas continuer une conversation de l’ancien : il s’arrête et demande
comment faire, ou dit qu’il ne peut pas. Ligamen ne garde rien sur les comptes : c’est vous qui le dites, avec `new`.
Connectez-vous d’abord à l’autre compte, avec `/login`, ou « Switch account » dans le menu `/` de VS Code. Puis, pour
chaque projet (dans VS Code, « Close All Editors » ferme d’un coup les onglets d’une fenêtre) :

1. Fermez les anciennes fenêtres.
2. Ouvrez une seule nouvelle fenêtre sur votre projet.
3. Tapez-y `/ligamen:reopen new`.
4. Appuyez sur Entrée dans chaque onglet qui s’ouvre.

Chaque onglet est une conversation neuve qui doit reprendre le travail d’une inachevée :
`/ligamen:continue <id> stopped` y est écrit et pas envoyé, et votre Entrée est votre parole que l’ancienne ne continue
plus. Là où aucun onglet ne s’ouvre, collez dans un terminal la ligne donnée pour elle,
`claude "/ligamen:continue <id> stopped"`, qui se met au travail aussitôt. Les conversations qui ont fini sur une réponse ne
sont pas ouvertes : la réponse finit en les nommant, les plus récentes d’abord, chacune avec ce qu’il faut taper dans
une nouvelle fenêtre une fois qu’elle est fermée.

- Celle qui peut être encore ouverte, parce que Ligamen ne peut pas le savoir, ou qui est ouverte après un tour qui a
  échoué ou en pause et au repos, est ouverte aussi, et c’est dit : fermez-la avant d’appuyer sur Entrée. Ce qu’on y
  tape la relance, et à une limite d’usage elle continue toute seule quand la limite est levée.
- Toute autre conversation ouverte dont le travail n’est pas fini n’a pas d’onglet. Celle qui est en pause a sa ligne :
  fermez-la, puis servez-vous de la ligne. Celle qui n’a pas de note et qui est au travail, ou qui attend une tâche,
  planifiée ou non, est nommée sous `Still open` (encore ouverte) : fermez-la, puis tapez de nouveau
  `/ligamen:reopen new`.
- Celle dont une autre conversation a repris le travail précédent n’en a pas de neuve : cette autre est nommée. Pour ce
  que la première a fait depuis, tapez `/ligamen:continue` avec son propre identifiant dans une nouvelle fenêtre.
- Une conversation de Codex n’a que sa propre ligne.

Pour une conversation dont tout l’historique compte, « Continue in a copy » de Claude Code est une autre voie : lancez
alors `/ligamen:continue <old id>` dans la copie, ou oubliez l’ancienne.

Avec un dossier de configuration de Claude Code par compte (`CLAUDE_CONFIG_DIR`), installez Ligamen dans chacun : ils
lisent alors le même `~/.ligamen`.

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
30 jours par défaut, ou jusqu’à ce que le système le vide. Donc `/ligamen:pause` fait retirer à l’agent, dans le sien,
ce dont la conversation suivante n’a pas besoin, et une fois le travail fini, l’agent qui l’avait repris vous dit où
sont ceux qui restent, ce qu’ils pèsent et contiennent, et retire ce que vous acceptez de perdre. La commande `ligamen`
elle-même n’en retire aucun.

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
  seulement compter.
- Un message retiré avec la flèche du haut est gardé : son hook avait tourné. Ce qui est tapé après `/compact`, sur la
  même ligne, ne l’est pas.
- Avant Claude Code 2.1.323, le résumé gardé peut être celui d’un agent.
- Un message en attente derrière `/clear` peut être gardé avec la conversation d’avant : vu avec Claude Code 2.1.290, pas
  avec 2.1.355.
- Un fork n’a pas les messages de la conversation dont il vient.
- Une fenêtre qui meurt pendant le tour d’un message en attente laisse son travail passer pour répondu : il n’est donc
  pas proposé. Demandez à un agent de lancer `ligamen list finished` pour la voir.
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

<!-- From docs/usage.md, d34750ac6353 -->
