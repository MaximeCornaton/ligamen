import { markContents } from "menisk/site/kit/contents.ts";
import { find } from "menisk/site/kit/dom.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { PAGES } from "./pages.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { type Language, WORDS } from "./text/words.ts";

/** A page of text: its words are in its HTML, in one language, and what stands around them is drawn here. */
function show(language: Language): void {
  const words = WORDS[language];
  LIGHT.shine(LIGHT.lightNow());
  drawFit(find("docs"), [0.9]);
  showHeader(words.nav);
  // The address is in another language by then, chosen in the footer or come back to: the page is asked again there.
  const ask = () => location.reload();
  showFooter(words, ask);
  LANGUAGE.onReturn(ask);
  markContents();
}

const language = LANGUAGE.first();
const { pathname, search, hash } = location;
// An address with no language holds the default one: a reader of another goes to theirs, at the same part.
if (language === document.documentElement.lang) show(language);
else location.replace(`${PAGES.addressIn(pathname, language)}${search}${hash}`);
