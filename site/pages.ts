import { pagesOf } from "menisk/site/kit/pages.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language } from "./text/words.ts";

/** The pages of text, made from the Markdown of the repository (build/written.ts), and in its language only. */
export type WrittenKind = "docs" | "architecture" | "legal";
export type Kind = "home" | WrittenKind;

/** Every page of the site: its folder, and the languages it is written in. */
export const PAGES = pagesOf<Kind, Language>({
  defaultLanguage: DEFAULT_LANGUAGE,
  pages: {
    home: { folder: "", languages: LANGUAGE_CODES },
    docs: { folder: "docs", languages: ["en"] },
    architecture: { folder: "docs/architecture", languages: ["en"] },
    legal: { folder: "legal", languages: ["en"] },
  },
});
export const WRITTEN: readonly WrittenKind[] = PAGES.names.filter((kind) => kind !== "home");
/** The way to a page as a shell writes it: the kit then makes it from where each page stands. */
export const fromShell = (kind: Kind) => `./${PAGES.folderOf(kind, "")}`;
