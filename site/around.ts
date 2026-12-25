// What stands around every page, in its language: the header and the footer. The scripts of the pages draw it, and the
// build writes it into their HTML.
import { showHeader } from "menisk/site/kit/header.ts";
import { showFooter } from "./sections/footer.ts";
import type { Words } from "./text/words.ts";

export function showAround(words: Words): void {
  showHeader(words.nav, words.menu);
  showFooter(words);
}
