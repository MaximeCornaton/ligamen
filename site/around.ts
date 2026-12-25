// What stands around every page, in its language: the header and the footer. The scripts of the pages draw it, and the
// build writes it into their HTML.
import { showHeader } from "menisk/site/kit/header.ts";
import { showFooter } from "./sections/footer.ts";
import type { Language, Words } from "./text/words.ts";

/** `speak` shows the page in the other language that its reader chooses. */
export function showAround(words: Words, speak: (language: Language) => void): void {
  showHeader(words.nav, words.menu);
  showFooter(words, speak);
}
