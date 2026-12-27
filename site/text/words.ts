import type { Tone } from "menisk/site/kit/tones.ts";
import type { Stop } from "../demo.ts";
import type { Place } from "../places.ts";
import type { NotePart } from "../program.ts";
import { en } from "./en.ts";
import { fr } from "./fr.ts";

export const LANGUAGES = { en: "English", fr: "Français" } as const;
export type Language = keyof typeof LANGUAGES;
export const LANGUAGE_CODES = ["en", "fr"] as const satisfies readonly Language[];
/** That of a reader who asks for none of them. */
export const DEFAULT_LANGUAGE: Language = "en";
type Pair = readonly [title: string, text: string];
/** What something comes to, then what it is about. */
type Counted = readonly [figure: string, title: string, text: string];
/** A text with a part between stars: that part stands out. */
type Marked = string;

export interface Words {
  language: Language;
  /** What a search or a shared link shows of the page (build.ts). */
  meta: { title: string; description: string; imageAlt: string };
  /** The sections of the page, by their id. */
  nav: { how: string; kept: string; where: string; install: string };
  /** What the menu of those sections is called. */
  menu: string;
  lights: { system: string; day: string; night: string };
  /** What stops and starts what moves by itself. */
  player: { play: string; pause: string };
  copy: string;
  copied: string;
  quoted: (words: string) => string;
  hero: { title: Marked; lead: string; on: Marked };
  how: {
    title: string;
    lead: string;
    /** What its controls are for: said only where they are shown. */
    act: string;
    ask: string;
    steps: readonly string[];
    stops: Record<Stop, string>;
    /** How each stop reads: in the conversation (a pause says it itself), and on the sheet that is kept. */
    ends: Record<Stop, { sheet: string; text: string }>;
    work: string;
    open: string;
    go: string;
    finished: string;
    again: string;
    conversation: string;
    folder: string;
    sheets: { request: string; answer: string };
    /** The four moments of the work on its way (`moment` in demo.ts). */
    way: readonly [Pair, Pair, Pair, Pair];
  };
  kept: {
    title: string;
    lead: string;
    costs: readonly [Counted, Counted, Counted];
    long: string;
    short: string;
    note: Record<NotePart, string>;
    without: string;
  };
  where: {
    title: string;
    lead: string;
    /** What its controls are for: said only where they are shown. */
    act: string;
    from: string;
    to: string;
    reopen: Record<Place, string>;
    more: string;
  };
  install: {
    title: string;
    lead: string;
    facts: readonly Counted[];
    remove: string;
    guide: string;
  };
  /** What a remark of a page of text is headed, by its kind (`> [!NOTE]`). */
  tones: Record<Tone, string>;
  links: Record<
    | "here"
    | "home"
    | "docs"
    | "project"
    | "guide"
    | "recover"
    | "made"
    | "releases"
    | "licence"
    | "security"
    | "legal",
    string
  >;
  footer: string;
  /** Before the name of the author. */
  madeBy: string;
}
export const WORDS: Record<Language, Words> = { en, fr };
