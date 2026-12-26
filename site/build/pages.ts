/** Every page the build writes, and the shell each is made from. */
import { allPages, pageIn, placeOf, writtenIn } from "./head.ts";
import { withOthers } from "./plain.ts";
import { readingPage } from "./reading.ts";

/** Each page: its file, its address, its shell, and its HTML from that shell as bundled. */
export const PUBLISHED = allPages().map(({ kind, language }) => {
  const { file, url } = placeOf(kind, language);
  const text = writtenIn(kind, language);
  const from = (shell: string) => {
    const page = text ? readingPage(shell, kind, language, text) : shell;
    return pageIn(withOthers(page, kind, language), kind, language).html;
  };
  return { file, url, shell: text ? "reading.html" : "index.html", from };
});
