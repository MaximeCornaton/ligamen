/** The browser in memory the pages are drawn in as the site is built (menisk/site/kit/build/written.ts). It is a tool of
    the build: nothing of the pages imports it. Run as a program, it writes the one page it is given. */
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { type Unwritten, writeOne, writtenApart } from "menisk/site/kit/build/written.ts";

export const written = (page: Unwritten) => writtenApart(import.meta.path, page);

if (import.meta.main) await writeOne(GlobalRegistrator);
