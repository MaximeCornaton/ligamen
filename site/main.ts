import { find } from "menisk/site/kit/dom.ts";
import { speak } from "./home.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { drawFit } from "./sections/fit.ts";

LIGHT.shine(LIGHT.lightNow());
// The end of the page fits into the rest of it.
drawFit(find("fit"), [0.1, 0.72, 0.9]);
speak(LANGUAGE.first());
LANGUAGE.onReturn(speak);
