import { arrive, comingIn, sectionOf } from "menisk/site/kit/arrival.ts";
import { find } from "menisk/site/kit/dom.ts";
import { offerLanguages } from "menisk/site/kit/footer.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { newRendering } from "menisk/site/kit/lifetime.ts";
import { LANGUAGE } from "./language.ts";
import { LIGHT } from "./light.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { showHero } from "./sections/hero.ts";
import { showHow } from "./sections/how.ts";
import { showInstall } from "./sections/install.ts";
import { showKept } from "./sections/kept.ts";
import { showWhere } from "./sections/where.ts";
import { LANGUAGES, type Language, WORDS } from "./text/words.ts";

function speak(language: Language): void {
  const rendering = newRendering();
  const words = WORDS[language];
  document.documentElement.lang = language;
  document.title = words.meta.title;
  showHeader(words.nav);
  for (const show of [showHero, showHow, showKept, showWhere, showInstall]) show(words, rendering);
  for (const id of Object.keys(words.nav)) arrive(comingIn(sectionOf(find(id))), rendering, true);
  showFooter(words);
  offerLanguages(LANGUAGE, LANGUAGES, language, speak);
}

LIGHT.shine(LIGHT.lightNow());
// The end of the page fits into the rest of it.
drawFit(find("fit"), [0.1, 0.72, 0.9]);
speak(LANGUAGE.first());
LANGUAGE.onReturn(speak);
