/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, type PageText } from "menisk/site/kit/head.ts";
import { fileAt, SITE, SOURCE } from "../addresses.ts";
import { fromShell, type Kind, PAGES } from "../pages.ts";
import { INSTALL } from "../program.ts";
import { DEFAULT_LANGUAGE, type Language, WORDS } from "../text/words.ts";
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

/** The page for who runs nothing: its promise, how to install it, and where the rest is written. */
export function plainIn(language: Language | ""): string {
  const { hero, how, quoted, install, links } = WORDS[language || DEFAULT_LANGUAGE];
  const safe = Bun.escapeHTML;
  const title = hero.title.replaceAll("*", "").replaceAll("\n", " ");
  const lead = hero.lead.replace("*", quoted(how.go));
  return [
    "<noscript>",
    `<h1>${safe(title)}</h1>`,
    `<p>${safe(lead)}</p>`,
    `<pre>${safe(INSTALL.join("\n"))}</pre>`,
    `<p><a href="${fromShell("docs")}">${safe(install.guide)}</a></p>`,
    `<p><a href="${fromShell("legal")}">${safe(links.legal)}</a></p>`,
    "</noscript>",
  ].join("");
}
