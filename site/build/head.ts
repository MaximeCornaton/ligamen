/** What Ligamen says of itself to a search or a shared link: neither runs the page, so it is in its HTML. */
import { join } from "node:path";
import { heads, type PageText } from "menisk/site/kit/head.ts";
import { fileAt, SITE, SOURCE } from "../addresses.ts";
import { type Folder, fromShell, type Kind, PAGES } from "../pages.ts";
import { INSTALL } from "../program.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language, WORDS } from "../text/words.ts";
import { type WrittenPage, writtenPages } from "./written.ts";

const NAME = "Ligamen";
/** The card of a shared link. */
export const IMAGE = { file: "social.png", width: 1280, height: 640 };

const REPOSITORY = join(import.meta.dir, "../..");
const spokenIn = (folder: Folder): Language => folder || DEFAULT_LANGUAGE;
const pagesOfText = (folder: Folder) =>
  writtenPages(
    {
      read: (path) => Bun.file(join(REPOSITORY, path)).text(),
      page: (kind) => fromShell(kind, folder),
      file: fileAt,
    },
    spokenIn(folder),
  );
/** Those of each language folder: their links stay in it. */
const TEXTS = new Map(
  await Promise.all(
    (["", ...LANGUAGE_CODES] as const).map(
      async (folder) => [folder, await pagesOfText(folder)] as const,
    ),
  ),
);
/** What a page of text says; nothing for the home page, which is not one. */
export const writtenIn = (kind: Kind, folder: Folder): WrittenPage | undefined =>
  TEXTS.get(folder)?.get(kind);

/** What a search or a shared link shows of a page. */
export function textOf(kind: Kind, language: Language): PageText {
  const { meta } = WORDS[language];
  const text = writtenIn(kind, language);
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
export function plainIn(folder: Folder): string {
  const { hero, install, links } = WORDS[spokenIn(folder)];
  const safe = Bun.escapeHTML;
  const title = hero.title.replaceAll("*", "").replaceAll("\n", " ");
  return [
    "<noscript>",
    `<h1>${safe(title)}</h1>`,
    `<p>${safe(hero.lead)}</p>`,
    `<pre>${safe(INSTALL.join("\n"))}</pre>`,
    `<p><a href="${fromShell("docs", folder)}">${safe(install.guide)}</a></p>`,
    `<p><a href="${fromShell("legal", folder)}">${safe(links.legal)}</a></p>`,
    "</noscript>",
  ].join("");
}
