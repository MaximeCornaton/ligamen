import { find } from "menisk/site/kit/dom.ts";
import { column, link, offerLanguages, offerLights, showNote } from "menisk/site/kit/footer.ts";
import { homeOf } from "menisk/site/kit/header.ts";
import { menu } from "menisk/site/kit/menu.ts";
import { AUTHOR, LICENCE, MENISK, RELEASES, SECURITY, SOURCE } from "../addresses.ts";
import { LANGUAGE } from "../language.ts";
import { LIGHT } from "../light.ts";
import { LANGUAGES, type Language, type Words } from "../text/words.ts";

/** The foot of every page; `speak` shows the page in the other language that its reader chooses. */
export function showFooter(words: Words, speak: (language: Language) => void): void {
  offerLights(LIGHT, words.lights);
  offerLanguages(LANGUAGE, LANGUAGES, words.language, speak);
  const { links } = words;
  const home = homeOf();
  find("footer-links").replaceChildren(
    column(
      home ? links.home : links.here,
      menu(words.nav, home).map(({ name, href }) => link(name, href)),
    ),
    column(links.docs, [
      link(links.guide, LANGUAGE.linkTo("docs")),
      link(links.recover, LANGUAGE.linkTo("recover")),
      link(links.made, LANGUAGE.linkTo("architecture")),
      link(links.releases, RELEASES, true),
    ]),
    column(links.project, [
      link("GitHub", SOURCE, true),
      link(links.licence, LICENCE, true),
      link(links.security, SECURITY, true),
      link(links.legal, LANGUAGE.linkTo("legal")),
      link("Menisk", MENISK, true),
    ]),
  );
  showNote(words.footer, words.madeBy, AUTHOR);
}
