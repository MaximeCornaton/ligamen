// The script of the pages of text (reading.html): their words are in their HTML, what stands around them is drawn here.
import { find } from "menisk/site/kit/dom.ts";
import { showHeader } from "menisk/site/kit/header.ts";
import { openReading } from "menisk/site/kit/reading.ts";
import { LANGUAGE } from "./language.ts";
import { drawFit } from "./sections/fit.ts";
import { showFooter } from "./sections/footer.ts";
import { WORDS } from "./text/words.ts";

openReading(LANGUAGE, (language, ask) => {
  const words = WORDS[language];
  drawFit(find("docs"), [0.9]);
  showHeader(words.nav, words.menu);
  showFooter(words, ask);
});
