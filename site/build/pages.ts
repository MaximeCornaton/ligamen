/** Every page the build writes, and the shell each is made from. */
import { readingPage } from "menisk/site/kit/build/reading-page.ts";
import { type Folder, fromShell, type Kind, spokenIn } from "../pages.ts";
import { WORDS } from "../text/words.ts";
import { allPages, pageIn, placeOf } from "./head.ts";
import { textPageOf } from "./texts.ts";

/** The pages that lead to each other at their top, and the name of each. */
const SWITCH = [
  ["docs", "guide"],
  ["architecture", "made"],
] as const;

/** What stands around the text of a page: the switch, on a page that is in it, and what it and the rail are called. */
function around(kind: Kind, folder: Folder) {
  const { links: names } = WORDS[spokenIn(folder)];
  const links = SWITCH.some(([one]) => one === kind)
    ? SWITCH.map(([one, name]) => ({
        name: names[name],
        href: fromShell(one, folder),
        current: one === kind,
      }))
    : [];
  return { links, switchName: names.docs, railName: names.here };
}

/** Each page: its file, its address, its shell, and its HTML from that shell as bundled. */
export const PUBLISHED = allPages().map(({ kind, language }) => {
  const { file, url } = placeOf(kind, language);
  const text = textPageOf(kind, language);
  const from = (shell: string) => {
    const page = text ? readingPage(shell, text, around(kind, language)) : shell;
    return pageIn(page, kind, language).html;
  };
  return { file, url, shell: text ? "reading.html" : "index.html", from };
});
