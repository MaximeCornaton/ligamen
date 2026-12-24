/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, paperOf } from "menisk/site/kit/head.ts";
import { SITE, SOURCE } from "../addresses.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language, WORDS } from "../text/words.ts";

const NAME = "Ligamen";
/** The card of a shared link. */
export const IMAGE = { file: "social.png", width: 1280, height: 640 };

export const { allPages, pageIn, robots, sitemap } = heads<"home", Language>({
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
    codeRepository: SOURCE,
  }),
});
