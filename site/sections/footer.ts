import { find } from "menisk/site/kit/dom.ts";
import { column, link, offerLanguages, offerLights } from "menisk/site/kit/footer.ts";
import { LIGHT } from "../light.ts";
import { MARKETPLACE } from "../program.ts";
import { LANGUAGE_CODES, LANGUAGES, type Language, type Words } from "../text/words.ts";

const SOURCE = `https://github.com/${MARKETPLACE}`;
export const DOCS = `${SOURCE}/blob/main/docs`;
const MENISK = "https://maximecornaton.github.io/menisk/";

export function showFooter(words: Words, speak: (language: Language) => void): void {
  offerLanguages(LANGUAGE_CODES, LANGUAGES, words.language, speak);
  offerLights(LIGHT, words.lights);
  const { links } = words;
  find("footer-links").replaceChildren(
    column(
      links.here,
      Object.entries(words.nav).map(([id, name]) => link(name, `#${id}`)),
    ),
    column(links.docs, [
      link(links.guide, `${DOCS}/usage.md`, true),
      link(links.made, `${DOCS}/architecture.md`, true),
      link(links.releases, `${SOURCE}/releases`, true),
    ]),
    column(links.project, [
      link("GitHub", SOURCE, true),
      link(links.licence, `${SOURCE}/blob/main/LICENSE`, true),
      link(links.security, `${SOURCE}/blob/main/SECURITY.md`, true),
      link("Menisk", MENISK, true),
    ]),
  );
  find("footer").textContent = words.footer;
}
