/** What a page says to who runs no script. */
import { type Folder, fromShell, type Kind, spokenIn } from "../pages.ts";
import { INSTALL } from "../program.ts";
import { LANGUAGE_CODES, LANGUAGES, WORDS } from "../text/words.ts";

/** The way to a page in each of the other languages, whose choice a script draws at its foot. */
export const inOthers = (kind: Kind, folder: Folder): string =>
  LANGUAGE_CODES.filter((code) => code !== spokenIn(folder))
    .map(
      (code) => `<p><a href="${fromShell(kind, code)}" lang="${code}">${LANGUAGES[code]}</a></p>`,
    )
    .join("");

/** The home page: its promise, how to install, and where the rest is written. */
export function plainIn(folder: Folder): string {
  const { hero, install, links } = WORDS[spokenIn(folder)];
  const safe = Bun.escapeHTML;
  const title = hero.title.replaceAll("*", "").replaceAll("\n", " ");
  return [
    `<h1>${safe(title)}</h1>`,
    `<p>${safe(hero.lead)}</p>`,
    `<pre>${safe(INSTALL.join("\n"))}</pre>`,
    `<p><a href="${fromShell("docs", folder)}">${safe(install.guide)}</a></p>`,
    `<p><a href="${fromShell("legal", folder)}">${safe(links.legal)}</a></p>`,
    inOthers("home", folder),
  ].join("");
}
