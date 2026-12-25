// The browser in memory the pages are drawn in as the site is built (menisk/site/kit/build/written.ts), and how each is
// drawn there. It is a tool of the build: nothing of the pages imports it. Run as a program, it writes the one page it is
// given.
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { writeOne, writtenApart } from "menisk/site/kit/build/written.ts";
import { PAGES } from "../pages.ts";
import { WORDS } from "../text/words.ts";

export const written = (html: string, url: string) => writtenApart(import.meta.path, html, url);

/** Draws the page the open browser is on as its script does. A page of text has its words already. */
async function drawPage(): Promise<void> {
  const { page, language } = PAGES.read(location.pathname);
  const spoken = language ?? PAGES.plainLanguageOf(page);
  if (page === "home") (await import("../home.ts")).speak(spoken);
  // Its reader chooses no language while it is being written.
  else (await import("../around.ts")).showAround(WORDS[spoken], () => {});
}

if (import.meta.main) await writeOne(GlobalRegistrator, drawPage);
