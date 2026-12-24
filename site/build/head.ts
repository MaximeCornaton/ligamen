/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, paperOf } from "menisk/site/kit/head.ts";
import { GUIDE, SITE, SOURCE } from "../addresses.ts";
import { INSTALL } from "../program.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language, WORDS } from "../text/words.ts";

const NAME = "Ligamen";
/** The card of a shared link. */
export const IMAGE = { file: "social.png", width: 1280, height: 640 };

export const { allPages, pageIn, sitemap } = heads<"home", Language>({
  address: SITE,
  name: NAME,
  image: IMAGE,
  languages: LANGUAGE_CODES,
  locales: { en: "en_US", fr: "fr_FR" },
  defaultLanguage: DEFAULT_LANGUAGE,
  paper: paperOf(await Bun.file(join(import.meta.dir, "../theme.css")).text(), "--ground"),
  kinds: ["home"],
  pathOf: () => "",
  textOf: (_, language) => WORDS[language].meta,
  about: (_, language, { description }, url) => ({
    "@context": "https://schema.org",
    "@type": "SoftwareApplication",
    name: NAME,
    description,
    inLanguage: language,
    url,
    image: `${SITE}${IMAGE.file}`,
    operatingSystem: "macOS, Linux",
    applicationCategory: "DeveloperApplication",
    offers: { "@type": "Offer", price: 0, priceCurrency: "USD" },
    license: "https://www.apache.org/licenses/LICENSE-2.0",
    sameAs: SOURCE,
  }),
});

/** The page for who runs nothing: its promise, how to install it, and where the rest is written. */
export function plainIn(language: Language | ""): string {
  const { hero, how, quoted, install } = WORDS[language || DEFAULT_LANGUAGE];
  const safe = Bun.escapeHTML;
  const title = hero.title.replaceAll("*", "").replaceAll("\n", " ");
  const lead = hero.lead.replace("*", quoted(how.go));
  return [
    "<noscript>",
    `<h1>${safe(title)}</h1>`,
    `<p>${safe(lead)}</p>`,
    `<pre>${safe(INSTALL.join("\n"))}</pre>`,
    `<p><a href="${GUIDE}">${safe(install.guide)}</a></p>`,
    "</noscript>",
  ].join("");
}
