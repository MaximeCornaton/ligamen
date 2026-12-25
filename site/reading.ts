import { askContents } from "menisk/site/kit/contents.ts";
import { find } from "menisk/site/kit/dom.ts";
import { showAround } from "./around.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { drawFit } from "./sections/fit.ts";
import { WORDS } from "./text/words.ts";

/** A page of text: its words are in its HTML, what stands around them is drawn here. */
LIGHT.shine(LIGHT.lightNow());
drawFit(find("docs"), [0.9]);
showAround(WORDS[LANGUAGE.first()]);
askContents();
