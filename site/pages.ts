import { pagesOf } from "menisk/site/kit/pages.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language } from "./text/words.ts";

/** The pages of text, made from the Markdown of the repository (build/written.ts). */
export type WrittenKind = "docs" | "recover" | "architecture" | "legal";
export type Kind = "home" | WrittenKind;

/** Every page of the site: its folder, and the languages it is written in. */
export const PAGES = pagesOf<Kind, Language>({
  defaultLanguage: DEFAULT_LANGUAGE,
  pages: {
    home: { folder: "", languages: LANGUAGE_CODES },
    docs: { folder: "docs", languages: LANGUAGE_CODES },
    recover: { folder: "docs/recover", languages: LANGUAGE_CODES },
    architecture: { folder: "docs/architecture", languages: LANGUAGE_CODES },
    legal: { folder: "legal", languages: LANGUAGE_CODES },
  },
});
export const WRITTEN: readonly WrittenKind[] = PAGES.names.filter((kind) => kind !== "home");
/** The language that the folder of a page asks for, or none. */
export type Folder = Language | "";
export const spokenIn = (folder: Folder): Language => folder || DEFAULT_LANGUAGE;
/** The way to a page as a shell writes it, in the same language folder: the kit then makes it from where each page
    stands. */
export const fromShell = (kind: Kind, folder: Folder) => `./${PAGES.folderOf(kind, folder)}`;
