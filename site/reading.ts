import { markContents } from "menisk/site/kit/contents.ts";
import { find } from "menisk/site/kit/dom.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { PAGES } from "./pages.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { WORDS } from "./text/words.ts";

/** A page of text: its words are in its HTML, in one language, and what stands around them is drawn here. */
const language = LANGUAGE.first();
const { pathname, search, hash } = location;
// An address with no language holds the default one: a reader of another goes to theirs, at the same part.
if (language !== document.documentElement.lang)
  location.replace(`${PAGES.addressIn(pathname, language)}${search}${hash}`);
const words = WORDS[language];
LIGHT.shine(LIGHT.lightNow());
drawFit(find("docs"), [0.9]);
showHeader(words.nav);
// The choice is kept and in the address by then: the page is asked again there.
showFooter(words, () => location.reload());
markContents();
