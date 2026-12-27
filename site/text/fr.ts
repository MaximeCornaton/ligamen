import { KEPT_DAYS, NEEDS, PAUSE, RELOAD, REOPEN } from "../program.ts";
import type { Words } from "./words.ts";

/** What one says for a new conversation to go on. */
const GO = "continue";
const quoted = (words: string) => `«\u00a0${words}\u00a0»`;

export const fr: Words = {
  language: "fr",
  meta: {
    title: "Ligamen\u00a0: votre conversation s’arrête, son travail continue",
    description:
      "Ligamen garde où en est chaque conversation de Claude Code. Quand l’une s’arrête, une nouvelle reprend son travail. Gratuit, macOS et Linux.",
    imageAlt:
      "Carte Ligamen : « Conversations stop. Work goes on. » Trois conversations s’emboîtent comme des pièces, et une bille, le travail, se tient sur la dernière.",
  },
  nav: {
    how: "Comment ça marche",
    kept: "Ce qui est gardé",
    where: "Où ça marche",
    install: "Installer",
  },
  menu: "Rubriques",
  lights: { system: "Auto", day: "Clair", night: "Sombre" },
  copy: "Copier",
  copied: "Copié",
  player: { play: "Lancer l’animation", pause: "Arrêter l’animation" },
  quoted,
  hero: {
    title: "Votre conversation\ns’arrête. Son *travail*\ncontinue.",
    lead: "Garde où en était votre agent, pour que la conversation suivante prenne le relais.",
    on: "Pour *Claude Code*, sur macOS et Linux.",
  },
  how: {
    title: "Allez-y, cassez-la.",
    lead: "Un agent travaille\u00a0: quand il s’arrête, une nouvelle conversation peut reprendre le travail.",
    act: "Arrêtez l’agent comme vous voulez.",
    ask: "Refais la page de paiement",
    steps: [
      "Lire l’ancienne page",
      "Écrire la nouvelle",
      "Brancher le panier",
      "Lancer les tests",
      "Retirer l’ancienne",
    ],
    stops: { limit: "Limite d’usage", close: "Fermer la fenêtre", pause: "Mettre en pause" },
    ends: {
      limit: { sheet: "Pourquoi ça s’est arrêté", text: "Limite d’usage atteinte" },
      close: { sheet: "Pourquoi ça s’est arrêté", text: "Fenêtre fermée" },
      pause: { sheet: "La note de l’agent", text: "Le but, le plan, la suite" },
    },
    work: "Avancer",
    open: "Ouvrir une nouvelle conversation",
    go: GO,
    finished: "Tout est fait.",
    again: "Recommencer",
    conversation: "Conversation",
    folder: "Ce qui est gardé",
    sheets: { request: "Votre demande", answer: "Sa dernière réponse" },
    way: [
      [
        "Il garde",
        "À chaque échange, votre demande et la réponse de l’agent vont dans un dossier.",
      ],
      [
        "Ça s’arrête",
        "Fenêtre fermée en plein travail, plantage, limite\u00a0: toutes vos demandes et la dernière réponse sont déjà dans le dossier.",
      ],
      [
        "Il vous prévient",
        "Une conversation ouverte dans le même projet dit qu’un travail n’est pas fini.",
      ],
      [
        "Ça repart",
        `Dites ${quoted(GO)}. L’agent lit, vérifie les fichiers et git, puis reprend, une fois l’ancienne fermée.`,
      ],
    ],
  },
  film: "Ligamen : une conversation de Claude Code est coupée par la fermeture de sa fenêtre, sa tâche en partie faite. Une nouvelle, dans le même projet, dit qu’un travail est inachevé. Sur « go on », elle lit ce qui a été gardé, vérifie les fichiers et git, reprend le travail et le termine (film en anglais : tâche inventée, les vrais mots de Ligamen, en accéléré).",
  kept: {
    title: "Une note à lire, pas un roman.",
    lead: "Rouvrir une longue conversation recharge tout ce qui s’y est dit. Avec Ligamen, la suivante lit l’essentiel.",
    costs: [
      [
        "0 token",
        "pour garder",
        "À chaque échange, un petit programme écrit dans un dossier, sans passer par l’IA.",
      ],
      [
        "1 message",
        "pour prévenir",
        "La nouvelle conversation dit qu’un travail n’est pas fini, à vous et à son agent.",
      ],
      [
        "1 note",
        "pour reprendre",
        "Le but, le plan, ce qui a été écarté et la suite. Puis vos demandes et la dernière réponse.",
      ],
    ],
    long: "Toute la conversation",
    short: "Ce que lit la suivante",
    note: {
      Goal: "Refaire la page de paiement.",
      "Plan and tasks": "✓ Écrire la nouvelle\n✓ Brancher le panier\n○ Lancer les tests",
      Git: "Branche paiement, tout est commité.",
      Rejected: "Garder les deux pages\u00a0: deux fois plus de tests.",
      "Next step": "Lancer les tests du panier.",
    },
    without: `La note s’écrit quand vous faites ${PAUSE}. Si ça coupe avant, la suivante lit vos demandes, la dernière réponse et le résumé, s’il y en a un.`,
  },
  where: {
    title: "Une pause ici, la suite là-bas.",
    lead: "Le dossier est le même partout sur votre machine.",
    act: "Choisissez où vous arrêtez, et où vous reprenez.",
    from: "Je m’arrête dans",
    to: "Je reprends dans",
    reopen: {
      vscode: `Plusieurs conversations inachevées\u00a0? ${REOPEN} ouvre un onglet pour chacune.`,
      terminal: `Plusieurs conversations inachevées\u00a0? ${REOPEN} ouvre une fenêtre pour chacune.`,
      jetbrains: `Plusieurs conversations inachevées\u00a0? Dans son terminal, ${REOPEN} ouvre une fenêtre pour chacune.`,
    },
    more: "Pas encore sur Windows, ni dans les sessions web, qui ne voient pas votre machine.",
  },
  install: {
    title: "Deux lignes, et c’est prêt.",
    lead: `Collez-les dans un terminal, puis tapez ${RELOAD} dans une conversation déjà ouverte. Il faut Claude Code ${NEEDS} ou plus récent, et rien d’autre.`,
    facts: [
      ["+1", "Une extension de Claude Code.", "Une ligne la met à jour."],
      ["0", "Rien ne tourne en arrière-plan.", "Ligamen écrit à chaque échange, puis s’arrête."],
      [
        `${KEPT_DAYS}`,
        `Un travail inachevé attend ${KEPT_DAYS}\u00a0jours.`,
        "Après, Ligamen l’efface.",
      ],
    ],
    remove: "Pour l’enlever\u00a0:",
    guide: "Lire le guide",
  },
  links: {
    here: "Sur cette page",
    home: "Accueil",
    docs: "Docs",
    project: "Projet",
    guide: "Guide",
    recover: "Retrouver son travail",
    made: "Architecture",
    releases: "Versions",
    licence: "Licence",
    security: "Sécurité",
    legal: "Mentions légales",
  },
  footer: "Gratuit et open source. Sans lien avec Anthropic.",
  madeBy: "Fait par",
};
