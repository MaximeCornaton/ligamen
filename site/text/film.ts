/** The words of the film at the top of the README (build/film.ts). No page shows it, so they are not in `Words`, which
    every reader loads. */
import { en } from "./en.ts";

/** What is read in the film, which is in English alone. */
export const FILM = {
  /** What its window says of it. */
  note: "made-up task, Ligamen's real words, sped up",
  /** What the header of the second conversation says of it. */
  opened: "new, same project",
  /** What the agent does between what was kept and the takeover. */
  check: "Check the files and git",
} as const;

/** The film for who cannot see it: its alt text in the README of each language. */
export const ALT = {
  en: `Ligamen: a conversation of Claude Code is cut when its window is closed, its task part done. A new one in the same project says that work is unfinished. On ${en.quoted(en.how.go)} it reads what was kept, checks the files and git, takes the work over and finishes it (${FILM.note}).`,
  fr: "Ligamen : une conversation de Claude Code est coupée par la fermeture de sa fenêtre, sa tâche en partie faite. Une nouvelle, dans le même projet, dit qu’un travail est inachevé. Sur « go on », elle lit ce qui a été gardé, vérifie les fichiers et git, reprend le travail et le termine (film en anglais : tâche inventée, les vrais mots de Ligamen, en accéléré).",
} as const;
