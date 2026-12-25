import { find } from "menisk/site/kit/dom.ts";
import { column, link, offerLanguages, offerLights } from "menisk/site/kit/footer.ts";
import { ARCHITECTURE, GUIDE, LICENCE, MENISK, RELEASES, SECURITY, SOURCE } from "../addresses.ts";
import { settle } from "../language.ts";
import { LIGHT } from "../light.ts";
import { LANGUAGE_CODES, LANGUAGES, type Language, type Words } from "../text/words.ts";

export function showFooter(words: Words, speak: (language: Language) => void): void {
  offerLanguages(LANGUAGE_CODES, LANGUAGES, words.language, settle, speak);
  offerLights(LIGHT, words.lights);
  const { links } = words;
  find("footer-links").replaceChildren(
    column(
      links.here,
      Object.entries(words.nav).map(([id, name]) => link(name, `#${id}`)),
    ),
    column(links.docs, [
      link(links.guide, GUIDE, true),
      link(links.made, ARCHITECTURE, true),
      link(links.releases, RELEASES, true),
    ]),
    column(links.project, [
      link("GitHub", SOURCE, true),
      link(links.licence, LICENCE, true),
      link(links.security, SECURITY, true),
      link("Menisk", MENISK, true),
    ]),
  );
  find("footer").textContent = words.footer;
}
