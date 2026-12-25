import { markContents } from "menisk/site/kit/contents.ts";
import { find } from "menisk/site/kit/dom.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { WORDS } from "./text/words.ts";

/** A page of text: its words are in its HTML, what stands around them is drawn here. */
const words = WORDS[LANGUAGE.first()];
LIGHT.shine(LIGHT.lightNow());
drawFit(find("docs"), [0.9]);
showHeader(words.nav);
showFooter(words);
markContents();
