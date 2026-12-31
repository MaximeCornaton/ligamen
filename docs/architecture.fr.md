# Comment Ligamen est fait

Un plugin pour les agents de code, en simple shell POSIX : aucune dépendance, aucun programme qui reste en marche, rien
à construire. Des hooks écrivent ce qui s’est passé, des skills le relisent. Le cœur ne nomme ni agent ni logiciel : les
deux sont derrière un seul port.

## Les modules

| Module | Son seul rôle | Patron |
| :- | :- | :- |
| `bin/ligamen` | la seule entrée, pour les hooks et les skills | façade |
| `lib/basics.sh` | ce que toutes les couches utilisent : dire non, lire une entrée, couper, choisir et borner ce qui est montré | simples fonctions, filtres purs |
| `lib/store.sh` | où les choses sont gardées ; le seul code qui y lit, écrit, déplace ou supprime | dépôt (repository) |
| `lib/conversation.sh` | ce qu’est une conversation : où elle tourne, si son travail a été laissé | règles pures (`state_after`, `left_as`, `may_take`, `may_open`) sur les faits du dépôt |
| `lib/programs.sh` | quels programmes de la machine une conversation a laissés | règle pure (`left_roots`) sur un adaptateur par système |
| `lib/agents.sh` et `lib/agents/` | quel agent est aux commandes, ce qu’il sait dire et comment ses conversations s’ouvrent | port, un adaptateur par agent |
| `lib/hooks.sh` | ce que fait chaque événement | répartiteur |
| `lib/acts.sh` | ce qu’une personne demande | une fonction par geste |

## Le port

Un agent est un fichier de `lib/agents`, qui porte son nom et qu’on trouve par sa présence ; l’en-tête de
`lib/agents.sh` dit ce qu’il définit. Le cœur ne nomme donc ni agent ni logiciel. L’emballage de chaque agent reste dans ses propres fichiers :
`.claude-plugin/` et `hooks/hooks.json` pour Claude Code, `.codex-plugin/` et `hooks/codex.json` pour Codex. Les deux
lisent les mêmes `skills/`.

Une ligne de hook nomme son agent et donne l’événement dans les mots de Ligamen, qui sont les noms que les deux agents
emploient : un agent qui en a d’autres les traduit sur ces lignes. Une ligne qui n’en nomme aucun date d’avant une mise
à jour, et dit seulement de taper `/reload-plugins`. Les deux agents documentent la même sortie : le cœur l’écrit une
fois.

La commande d’un skill n’a que son shell pour dire qui elle est, et seule une commande qui en a besoin le demande :
`read` répond partout. Un shell qui nomme deux agents, l’un lancé depuis l’autre, est refusé. Chacun des deux se nomme :
Claude Code par `CLAUDE_CODE_SESSION_ID`, Codex par `CODEX_THREAD_ID`, présent dans chaque version lue de son code,
depuis la 0.100. L’identifiant donné à ses hooks, `CODEX_SESSION_ID`, n’existe que depuis la 0.148.0 : une version plus
ancienne, seule, n’est pas une conversation.

|  | Claude Code | Codex |
| :- | :- | :- |
| un processus qui prouve qu’une conversation est ouverte | oui | non |
| une tâche, planifiée ou non, qui la réveillera | oui | non |
| de quoi savoir quels programmes elle a laissés en marche | oui | non : pas essayé |
| un tour qui a échoué | oui | non |
| un résumé à qui l’on dit quoi garder | oui | non : il ignore ce que PreCompact affiche |
| le temps laissé à un hook par défaut | 600 s, UserPromptSubmit 30, SessionEnd 1,5 | 600 s, SessionEnd 1 et au plus 3 |

Sans processus, une conversation qui n’a pas pris fin est `unknown` : ouverte, ou morte sans un mot. Son travail est
proposé et dit inachevé : le cacher perdrait celui d’un agent mort. Un plantage n’envoie pas de fin, elle peut donc
rester `unknown` pour de bon. `yes` est ce que montre un processus ; `may_take` dit ce que permet chacun des trois, avec la
parole de la personne là où il en faut une.

## Le dossier est le travail

`~/.ligamen/<id>` est le travail de cette conversation, et `lib/store.sh` dit ce qu’il contient. Reprendre un travail,
c’est déplacer ce dossier dans celui de qui le reprend, sous le nom `from.<seconds>.<id>`. Un seul changement de nom
emporte la note, les messages, les dernières entrées et ce que cette conversation avait elle-même repris. Tout le reste en
découle :

- si plusieurs veulent le reprendre, un seul gagne, et un disque plein n’y change rien, puisque rien n’est copié ;
- l’ancienne conversation ne tient plus rien, elle n’est donc plus proposée, et ce qu’elle fait ensuite est un nouveau
  travail ;
- qui a repris le travail n’est écrit nulle part : c’est le dossier qui le contient, et c’est donc encore juste quand le
  travail revient.

`state` contient un mot, la dernière chose arrivée : `asked`, `answered`, `waiting` (elle a répondu, et une tâche,
planifiée ou non, doit la réveiller) ou `failed`. « En pause » n’en est pas un : la note est la pause. « Coupée » n’est
jamais écrit, car un processus qui meurt n’écrit rien. `left_as` déduit comment le travail a été laissé de cet état, de
ce qu’un processus la garde ouverte ou non (oui, non ou inconnu), et de la promesse faite : une note, ou un travail
repris. `tests/rules.test.sh` en contient le tableau. Ce qui a fini sur une réponse sans rien promettre est ce que la même
règle laisse vide même une fois fermé : `ligamen list finished` le montre, et rien ne le propose.

## Les décisions

- **Rien de ce qui a été dit à un travail n’est enlevé avant son dossier ; ce qui est montré est borné.** Chaque message
  est gardé tel qu’envoyé, dans son propre fichier. Aucun événement ne dit que le modèle a reçu un message, ni qu’un
  résumé le contient : UserPromptSubmit tourne quand un message est tapé, un résumé peut être celui d’un agent ou d’une
  partie seulement. Un résumé n’en enlève donc aucun.
- **Reprendre un travail, c’est le lire.** `take` déplace le dossier et affiche la fiche, `read` affiche la même et ne
  déplace rien : une seule fonction les fait, donc qui reprend et s’arrête après une commande a ce qu’il lui faut. La
  fiche, c’est la note et ce qui est venu depuis un peu avant elle, puisqu’une note prend du temps à écrire : les
  messages, le nom des fichiers écrits, et à la fin la note, entière ou par son nom, puisqu’aucune de ses lignes ne doit
  passer pour une autre partie. Elle a une limite. Ce qu’elle ne contient pas reste dans le dossier qu’elle nomme. Ce
  qui ne peut pas être lu est dit tel, jamais vide.
- **Une conversation ouverte n’est reprise que dans deux cas.** `may_take` décide d’après l’état, si un processus la garde
  ouverte, la parole de la personne qu’elle est arrêtée, et si elle est en pause et au repos. Une réussite qui pourrait
  être suivie d’un deuxième qui écrit sur le même travail est un défaut. UserPromptSubmit tourne quand un message est
  tapé, un Stop peut donc être celui du tour qui précède un message en attente : une réponse ne prouve pas le repos, et
  aucun événement ne dit que rien n’attend. Sur cette parole, une conversation ouverte n’est donc reprise que si son tour
  a échoué, comme avant, ou si elle est en pause et au repos (`paused_at_rest`) : une note, un état `answered` écrit après
  elle, et aucun message depuis. La note est alors la dernière chose que la personne a demandée. Dans une même seconde
  l’ordre n’est pas connu, et ce n’est pas un repos. Après un tour qui a échoué, on ne sait pas non plus que rien ne la
  réveillera, et la parole de la personne est tout ce qu’on a. Un message mis en attente avant l’écriture de la note ne
  se voit pas : on dit toujours à la personne de fermer l’ancienne.
- **Une forme compte un message, et ne désigne personne.** Aucun champ de l’entrée d’un hook ne dit qui l’a envoyé. Ceux
  qui commencent comme un relais ne sont pas montrés, seulement comptés, pour que les consignes d’une personne ne soient
  pas chassées par des comptes rendus. Les adaptateurs disent ces débuts, et ceux de tous servent : un message ne dit
  pas à quel agent il a été envoyé. Un message de forme inconnue est classé comme les mots d’une personne : une balise
  qui change redonne les plus récents d’abord, rien de pire.
- **La place d’un message dit que son travail est terminé.** `ligamen forget` dans une conversation renomme le dossier
  de ses propres messages, qui restent ; la note et les dossiers du travail qu’elle a repris partent, avec leurs
  messages. `ligamen forget <id>` enlève tout ce qui est gardé d’une autre conversation, sauf le travail qui lui a été
  repris. Une ligne au milieu des messages vaudrait aussi pour ceux d’un autre travail, un message pourrait la citer, et
  une horloge qui recule la mettrait au mauvais endroit.
- **Un hook ne bloque jamais.** Il sort avec 0 quoi qu’il arrive, même mal installé, et l’agent l’annule quand son temps
  est écoulé. Aucun appel ne sort avec 2, ce qui bloque un agent : Codex ignore `args`, il lancerait donc sans ses
  arguments une ligne de hook de Claude Code. Une nouvelle conversation regarde toutes celles qui sont gardées : un
  regard ne lance donc aucun processus, sauf si le travail a pu être laissé.
- **Une promesse dure jusqu’à ce que quelqu’un y mette fin.** Sans promesse, une réponse est une fin : proposer toute
  conversation fermée noierait la liste. `ligamen list` les compte seulement, les montre si on le demande, et l’une
  d’elles se reprend comme une autre. Une note dit que
  le travail est à l’abri, et Claude Code lance UserPromptSubmit aussi pour le message d’un agent, d’une tâche planifiée
  ou d’une autre conversation, sans dire lequel : rien de ce qui suit une pause ne cache donc son travail. Un travail
  repris garde la promesse. Elle prend fin avec `ligamen forget`, ou après 30 jours sans un mot.
- **Une conversation, un travail.** Celle qui a une note ou qui tient un travail n’en reprend pas d’autre. La dernière
  note vaut donc pour toute la lignée de conversations, et oublier ne peut désigner qu’un travail.
- **Un dossier n’existe jamais sans le lieu de son travail**, sinon il ne serait proposé à personne : seul `record` en
  crée un, et écrire dans un dossier qui vient d’être repris échoue. Un projet connu n’est jamais remplacé par rien.
- **Une pause écrit sa note avant d’arrêter quoi que ce soit**, seule dans sa réponse : les appels d’une même réponse
  peuvent continuer quand l’un échoue, ou être lancés ensemble. Si elle est coupée, ou si sa note ne peut pas être
  gardée, elle n’a donc rien arrêté qui ne soit écrit.
- **« Vous pouvez fermer » est dit en dernier**, une fois le lieu et la note écrits.
- **Un seul signe que ça marche.** Tant qu’aucune conversation n’est gardée avec son lieu, celle qui démarre dit que
  Ligamen est en marche, dans `systemMessage`, que la personne lit et pas le modèle. Aucun fichier ne dit que c’est
  fait, et aucun verrou ne décide qui le dit : le `mkdir` de certains systèmes réussit pour deux qui créent un même
  dossier à la fois. Des conversations démarrées au même instant peuvent donc le dire chacune, et celle dont la
  première écriture a échoué le laisse à la suivante.
- **Un nom est ce à quoi une personne reconnaît un travail, pas ce qu’il contient.** Sans note, ce sont les premiers
  mots d’un message : de ce qui a été repris avant ceux de qui reprend, qui peuvent n’être qu’une question à laquelle
  elle avait répondu. Aucun ordre ne peut dire tout ce qu’une conversation contient : qui supprime le travail d’une
  autre dit donc d’abord ce qui lui a été demandé en dernier.
- **En rouvrir d’autres n’est pas un travail.** Le hook garde à part des autres un message qui est `reopen`, avec au plus
  sa place et `new` (`only_opens`) : il ne nomme donc aucun travail, et une conversation à qui rien d’autre n’a été envoyé
  n’est dans aucune liste, sauf si elle a une note, tient un travail repris ou attend une tâche (`only_opened`). Tout ce
  qui est en plus est un travail, et `continue` aussi, dont l’agent a pu travailler sans rien reprendre.
- **Ce qu’un éditeur écrit avant un message n’est pas la parole de la personne.** Un nom commence après, et
  `only_opens` juge ce qui suit (`typed`). Les adaptateurs disent les balises, et le message reste gardé tel qu’envoyé.
  Un bloc qui n’est pas fermé, ou d’une autre balise, est laissé tel quel, comme celui qui est au milieu d’un message.
  Un bloc finit à la première balise fermante de son nom : une sélection qui contient cette balise laisse le reste
  d’elle-même comme des mots. Un long collage est mis sous une ligne qui n’est qu’une balise ouvrante, `pasted_content`
  dans Claude Code, vu dans la 2.1.358 et dit par aucune page. Il porte les mots de la personne, ce n’est donc pas un
  bloc à sauter : un nom passe une ligne qui n’est qu’une balise, et ses premiers mots nomment. Une telle balise tient sur
  une ligne, peu sont passées (`TAG_LINES`), et jamais la dernière ligne d’un message.
- **Aucune transcription n’est lue.** Son format n’est pas une interface. Les entrées des hooks, elles, sont
  documentées.
- **Le projet est le dossier git que ses worktrees partagent** : le travail reprend donc depuis n’importe lequel. Il est
  proposé dans chaque projet et chaque dossier où est passée une conversation qui en a fait une partie : on peut la
  reprendre depuis n’importe quel dossier, donc tous sont gardés. Aucun n’est préféré à un autre.
- **Un processus, c’est son numéro et son heure de départ**, car un numéro est redonné, et un fichier pour chacun, car
  une conversation peut être ouverte dans deux fenêtres. SessionEnd retire le sien. Ce qu’on ne peut pas savoir est
  inconnu, jamais fermé : un shell qui ne peut pas lire le départ du processus de l’agent qui demande, ou du sien quand
  aucun n’est nommé, n’est pas renseigné sur les processus, comme là où un bac à sable refuse ps. De même pour un agent
  qui ne nomme aucun processus, `process.none`, et pour un processus gardé sans son départ tant que son numéro est
  pris : ce peut être un autre programme. Non couvert : un dossier personnel partagé avec un autre espace de processus,
  comme un conteneur, ou avec un autre compte. Un agent qui y nomme son processus passe pour fermé.
- **Ligamen montre, l’agent arrête.** Un programme hérite de l’identifiant de la conversation qui l’a lancé : aucun
  registre n’est donc tenu. Cela prouve qui l’a lancé, pas qui s’en sert : le shell n’arrête rien. Un programme est
  laissé quand aucun processus d’agent vivant n’est parmi ses ancêtres. Un parent qui vaut 1 serait le mauvais test : la
  plupart des programmes qu’une conversation ouverte détache l’ont aussi. Un arbre qui contient un agent vivant sert
  encore, et celui qui a un terminal est à la personne : ni l’un ni l’autre n’est listé. Un travail repris ne compte
  qu’une fois que l’on sait sa conversation fermée. Une liste de programmes où manque l’agent qui la demande est celle
  d’un autre espace de processus : on ne peut donc rien en dire. La règle pour arrêter, et pour ce qui peut être
  supprimé, est la ligne qui finit chaque réponse, et les skills disent seulement de la suivre.
- **C’est la personne qui donne le départ.** Rien ne s’ouvre, ne se reprend ni ne s’envoie tout seul.
- **C’est la même conversation qui est rouverte**, par son identifiant et par son propre agent, que `where` garde. Elle
  a son historique : rien n’est repris. Sa ligne est toujours dite, car un lien qui manque sa cible en démarre une neuve,
  et passe d’abord dans son dossier : un travail est repris et gardé là où elle est collée.
  Celle qu’on ne sait pas fermée, ou dont une autre tient le travail, n’est pas rouverte. Aucune réservation n’est
  écrite pendant qu’une fenêtre démarre : VS Code montre l’onglet qui est là, et SessionStart note le processus.
- **Après un changement de compte, une nouvelle conversation reprend chaque travail, sur la parole de la personne.**
  Claude Code peut alors ne pas continuer les anciennes, et aucun compte n’est lu ni aucun état gardé pour le savoir : la
  personne le dit, et `reopen` reçoit `new`. Ce qui s’ouvre, c’est `may_take` avec `stopped`, et ce qu’il dit encore de
  celle qu’il laisse passer, comme qu’elle peut être ouverte, est dit sous elle aussi. La neuve reçoit le skill qui
  reprend le travail, écrit et pas envoyé : l’Entrée est la parole de la personne. L’adaptateur dit ce prompt, et un agent
  qui n’en a pas n’en ouvre pas de neuve.
- **`reopen` finit en nommant ce qu’il n’ouvre pas.** Celles qui ont fini sur une réponse ne sont pas proposées : à un
  changement de compte, on en perdrait sans un mot. Les plus récentes sont nommées, par le même parcours que
  `list finished`. Ce que ses lignes ont de commun est dit une fois, au-dessus d’elles. Avec `new`, une conversation
  ouverte qui serait laissée une fois fermée et qui n’est pas listée autrement est nommée aussi (`to_reopen`) : elle ne
  peut pas être reprise en l’état, et on dit à la personne de la fermer et de relancer.
- **Le logiciel est un argument.** Aucun agent ne documente comment un programme saurait où il tourne, mais l’agent,
  lui, le sait. Celui qui n’est pas un terminal et pour lequel aucun agent n’a de lien est refusé.

## Les tests

    sh tests/run.sh

La commande lance chaque test avec le programme dans `sh`, `dash` et `bash` ; un test lancé seul prend son shell de `SH`. `rules.test.sh` tient les règles pures et la forme du code,
`states.test.sh`, `take.test.sh`, `list.test.sh`, `reopen.test.sh`, `brief.test.sh`, `asked.test.sh` et `age.test.sh` des
conversations entières à travers la façade, dans un dossier personnel jetable, chaque partie sans rien de gardé au départ,
`running.test.sh` ce qu’elles laissent en marche, avec ses propres programmes, `agents.test.sh` Codex et le travail qui passe d’un agent à
l’autre, `release.test.sh` la version que publie `.github/release.sh` quand elle arrive sur main, et `pages.test.sh` ce que les pages disent du code.

## Le site

`site/` est la page qui présente Ligamen, construite par Bun et servie par GitHub Pages. Le programme n’en sait rien, et
ses outils sont dans son propre `package.json` : le plugin reste sans dépendance.

- **Sa base est celle de la page de Menisk** : `menisk/site/kit`, fixée à un commit. La largeur, l’en-tête, les
  fenêtres, l’arrivée de chaque partie d’une section (`comeIn`) sont là-bas ; ce qui est ici est propre à Ligamen, ses
  couleurs d’abord (`theme.css`).
- **`sections/moment.ts` est le temps du premier dessin**, en fonctions pures : où sont chaque conversation et le
  travail à chaque instant, dès l’ouverture. `sections/scene.ts` dessine cet instant et ne décide de rien.
- **`program.ts` contient ce que le programme affiche et ce qu’on lui tape.** Un test retrouve chaque phrase dans
  `lib/`, `skills/` ou le README, sauf ce que Claude Code affiche après une installation.
- **`demo.ts` contient les règles de la démo**, des fonctions pures sans page dedans. Elle joue toute seule, attend
  quand quelqu’un vise un de ses boutons, et appartient au lecteur dès son premier geste. `sections/how.ts` dessine la
  conversation, `sections/folder.ts` ce qui en est gardé.
- **Le film en tête du README est fabriqué et enregistré dans le dépôt.** `bun run film` écrit `docs/demo.svg`, et
  `tests/film.test.ts` refuse un fichier qui n’est pas, octet pour octet, ce qui serait fabriqué maintenant.
  `build/film.ts` est le scénario, une fonction pure : la tâche de la démo, selon les règles de `demo.ts`.
  `build/film-program.ts` est l’adaptateur vers le programme : il lance `bin/ligamen` dans un dossier personnel jetable,
  donc ce que Ligamen y dit est ce qu’il affiche. Le film montre ce que la personne lit, pas ce qui n’est dit qu’à
  l’agent. Il est dessiné par l’outil de film de la base de Menisk (`menisk/site/kit/build/film.ts`), aux couleurs de
  `theme.css` : un SVG qui boucle par le seul CSS, et reste sur sa dernière image pour qui demande moins de mouvement.
- **Un texte n’est écrit qu’à un endroit.** Les pages de texte, celle-ci comprise, sont faites à partir du Markdown du
  dépôt à chaque construction. Le seul chemin du Markdown à une page est le moteur de texte de la base de Menisk
  (`menisk/site/kit/build/text-folders.ts`), qui sait comment chaque langue écrit ses nombres, et `build/texts.ts` lui
  donne ce qui est à Ligamen (port et adaptateur) : un manifeste, qui dit pour chaque page les parties dont elle est faite
  et ce qui les dessine, et où sont les fichiers et les pages. Un lien vers un fichier qui est une page mène à la page, et
  un lien qui quitte le site le montre. Un titre qu’une page nomme ne peut donc être ni renommé ni doublé sans que la
  construction le dise. Une liste où chaque chose commence par son nom, en gras et suivi d’un point, est dessinée en
  fiches : la page légale. Une page ainsi dessinée refuse une liste qui garde un nom en gras, donc celle-ci, dont les
  décisions continuent après leur début en gras, ne l’est pas. Une page ne contient aucune image ni aucun HTML à elle,
  sauf une partie qui se replie ; la tête du README, qu’aucune page ne montre, n’est pas lue.
- **Une traduction est le même fichier à côté du premier** (`usage.fr.md`), pour GitHub et pour le site. Sa dernière
  ligne dit de quel état du premier elle vient : quand celui-ci change, la construction s’arrête jusqu’à ce que la
  traduction soit revue. Bloc par bloc, elle a les mêmes codes, liens, nombres et le même compte de mots en gras, sinon
  la construction dit où elle diffère. Le sens des mots, aucun programme ne le vérifie : c’est à qui l’écrit de le
  tenir.
- **`pages.ts` contient toutes les pages**, leur dossier et leurs langues ; `addresses.ts` contient ce qui est ailleurs.
- **`build/head.ts` est ce qu’une recherche ou un lien partagé lit** de chaque page : la base écrit les balises, les
  mots sont dans `text/` ou dans le Markdown. `tests/build.test.ts` construit le site et suit ses liens.
- **`tests/page.test.ts` ouvre chaque page comme un lecteur**, dans un navigateur en mémoire (happy-dom) : ce qui est
  dessiné avant tout choix, la langue qui est parlée, mise dans l’adresse et gardée. Il ne met rien en page : ce qui
  dépend d’une largeur se regarde dans un vrai navigateur.
- **Chaque page porte ses mots dès la construction.** La construction lance le script de chaque page dans un navigateur
  en mémoire, et écrit dans le HTML chaque boîte marquée `data-written` ; le script redessine ensuite les mêmes boîtes.
  Un robot d’indexation et un lecteur sans script les lisent. `menisk/site/kit/build/written.ts` prend le navigateur
  comme un port, que `build/drawn.ts` remplit avec happy-dom (port et adaptateur) ; `build/pages.ts` liste toutes les
  pages, avec le gabarit dont chacune est faite. Chaque page est écrite dans son propre processus : ses modules gardent
  ce qu’ils ont fait du navigateur dans lequel ils ont été chargés. Ce navigateur ne met rien en page : une taille ou
  une place n’est lue qu’une fois la page à l’écran.
- **Une page dit où en est son script** (`data-script` sur `<html>`, `menisk/site/kit/script.ts`), et la feuille de
  style le lit (machine à états). La page est cachée jusqu’à ce que son script l’ait dessinée, trois secondes au plus,
  et ses boutons tant qu’aucun script ne l’a fait : un bouton qui ne répond à personne n’est pas montré. `main.ts` et
  `reading.ts` finissent donc par `ran()`, ou par `leave()` vers la page dans une autre langue. Une boîte qui ne
  contient que des boutons est `scripted`, comme la phrase qui invite à s’en servir (`sections/opening.ts`).
- **Qu’une partie arrive ou non se décide à un seul endroit**, `arrival.ts` dans le kit : au premier dessin de la page,
  sauf si son script est en retard et que le lecteur y est déjà. Ce qui est nouveau ensuite, comme une conversation qui
  s’ouvre, arrive à chaque fois. Aucune feuille de style ne lance d’animation : elle rejouerait sous les yeux de ce
  lecteur.
- **Une seule idée visuelle** : le travail est une balle, une conversation est une pièce, et les pièces s’emboîtent
  (`draw/piece.ts`). Chaque conversation a sa teinte, plus pâle une fois arrêtée ; l’orange est réservé au travail.
  Quand une conversation s’arrête, la balle va dans le dossier, puis sur la pièce suivante. Là où des pièces
  s’emboîtent, toutes les tranches sont dessinées sous toutes les faces (`layersIn`) ; une pièce qui arrive
  grandit et n’est jamais transparente, sinon sa tranche se verrait à travers sa face.
- **Une couleur dit de quoi l’on parle** (`sections/tone.ts`) : ce qu’une personne demande, ce qui est fait, ce qui
  s’est arrêté, ce que Ligamen dit sans qu’on le lui demande, le travail. `page.css` donne à chacun sa couleur, pour la
  démo et pour la liste de ce qui est gardé.

    cd site && bun install && bun run check && bun run dev

`bun run dev` sert la page d’accueil. Les pages de texte sont écrites par `bun run build`, dans `site/dist`.

<!-- From docs/architecture.md, 4df57cc61b31 -->
