import { askContents } from "menisk/site/kit/contents.ts";
import { find } from "menisk/site/kit/dom.ts";
import { followLight } from "menisk/site/kit/footer.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { leave, ran } from "menisk/site/kit/script.ts";
import { LANGUAGE } from "./language.ts";
import { PAGES } from "./pages.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { type Language, WORDS } from "./text/words.ts";

/** A page of text: its words are in its HTML, in one language, and what stands around them is drawn here. */
function show(language: Language): void {
  const words = WORDS[language];
  followLight();
  drawFit(find("docs"), [0.9]);
  // The address is in another language by then, chosen in the footer or come back to: the page is asked again there.
  const ask = () => location.reload();
  showHeader(words.nav, words.menu);
  showFooter(words, ask);
  LANGUAGE.onReturn(ask);
  askContents();
  ran();
}

const language = LANGUAGE.first();
const { pathname, search, hash } = location;
// An address with no language holds the default one: a reader of another goes to theirs, at the same part.
if (language === document.documentElement.lang) show(language);
else leave(`${PAGES.addressIn(pathname, language)}${search}${hash}`);
