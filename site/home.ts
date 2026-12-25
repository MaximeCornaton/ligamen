// The home page in one language: what is drawn again when the language changes, and what the build writes into its HTML.
import { newRendering } from "menisk/site/kit/lifetime.ts";
import { showAround } from "./around.ts";
import { showHero } from "./sections/hero.ts";
import { showHow } from "./sections/how.ts";
import { showInstall } from "./sections/install.ts";
import { showKept } from "./sections/kept.ts";
import { showWhere } from "./sections/where.ts";
import { type Language, WORDS } from "./text/words.ts";

export function speak(language: Language): void {
  const rendering = newRendering();
  const words = WORDS[language];
  document.documentElement.lang = language;
  document.title = words.meta.title;
  showAround(words, speak);
  for (const show of [showHero, showHow, showKept, showWhere, showInstall]) show(words, rendering);
}
