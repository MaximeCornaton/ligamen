/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, type PageText } from "menisk/site/kit/head.ts";
import { AUTHOR, SITE, SOURCE } from "../addresses.ts";
import { type Kind, PAGES } from "../pages.ts";
import { type Language, WORDS } from "../text/words.ts";
import { textPageOf } from "./texts.ts";

const NAME = "Ligamen";
/** The card of a shared link. */
export const IMAGE = { file: "social.png", width: 1280, height: 640 };

/** What a search or a shared link shows of a page. */
export function textOf(kind: Kind, language: Language): PageText {
  const { meta } = WORDS[language];
  const text = textPageOf(kind, language);
  if (!text) return meta;
  const { title, description } = text;
  return { ...meta, title: title.includes(NAME) ? title : `${title} · ${NAME}`, description };
}

export const { allPages, placeOf, pageIn, sitemap } = heads<Kind, Language>({
  address: SITE,
  name: NAME,
  author: AUTHOR,
  image: IMAGE,
  locales: { en: "en_US", fr: "fr_FR" },
  pages: PAGES,
  theme: await Bun.file(join(import.meta.dir, "../theme.css")).text(),
  paper: "--ground",
  textOf,
  about: (kind, language, { description }, url) =>
    kind !== "home"
      ? undefined
      : {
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
        },
});
