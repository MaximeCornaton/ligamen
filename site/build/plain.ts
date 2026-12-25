/** What a page says only to who runs no script: the way to each of its other languages, whose choice a script draws at
    its foot. */
import { fromShell, type Kind, spokenIn, type Folder } from "../pages.ts";
import { LANGUAGE_CODES, LANGUAGES } from "../text/words.ts";

/** `shell` with those ways where it keeps their place. */
export function withOthers(shell: string, kind: Kind, folder: Folder): string {
  const ways = LANGUAGE_CODES.filter((code) => code !== spokenIn(folder))
    .map(
      (code) => `<p><a href="${fromShell(kind, code)}" lang="${code}">${LANGUAGES[code]}</a></p>`,
    )
    .join("");
  return new HTMLRewriter()
    .on("#other-languages", {
      element: (place) => void place.setInnerContent(ways, { html: true }),
    })
    .transform(shell);
}
