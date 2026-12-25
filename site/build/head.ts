/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, type PageText } from "menisk/site/kit/head.ts";
import { fileAt, SITE, SOURCE } from "../addresses.ts";
import { fromShell, type Kind, PAGES } from "../pages.ts";
import { type Language, WORDS } from "../text/words.ts";
import { writtenPages } from "./written.ts";

const NAME = "Ligamen";
/** The card of a shared link. */
export const IMAGE = { file: "social.png", width: 1280, height: 640 };

const REPOSITORY = join(import.meta.dir, "../..");
/** The pages of text; the home page is not one. */
export const TEXTS = await writtenPages({
  read: (path) => Bun.file(join(REPOSITORY, path)).text(),
  page: fromShell,
  file: fileAt,
});

/** What a search or a shared link shows of a page. */
export function textOf(kind: Kind, language: Language): PageText {
  const { meta } = WORDS[language];
  const text = TEXTS.get(kind);
  if (!text) return meta;
  const { title, description } = text;
  return { ...meta, title: title.includes(NAME) ? title : `${title} · ${NAME}`, description };
}

export const { allPages, pageIn, sitemap } = heads<Kind, Language>({
  address: SITE,
  name: NAME,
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
