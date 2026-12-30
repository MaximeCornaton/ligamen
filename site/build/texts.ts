// The pages of text of Ligamen's site, made from the Markdown of the repository (menisk/site/kit/build/text-folders.ts):
// which parts each is made of and what draws it, and where the files and the pages are. That engine is the only way from
// Markdown to a page; here is what is Ligamen's.
import { join } from "node:path";
import { callout } from "menisk/site/kit/build/passes/callout.ts";
import { facts } from "menisk/site/kit/build/passes/facts.ts";
import { textFolders } from "menisk/site/kit/build/text-folders.ts";
import type { Source, TextPage } from "menisk/site/kit/build/text-pages.ts";
import { fileAt, SITE } from "../addresses.ts";
import { type Folder, fromShell, type Kind, type TextKind } from "../pages.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language } from "../text/words.ts";

const README = "README.md";
const USAGE = "docs/usage.md";
/** A remark of GitHub is drawn as a box, and a list whose every item begins with its name as short facts. */
const PASSES = [callout, facts];
const MANIFEST: Record<TextKind, Source> = {
  docs: {
    passes: PASSES,
    file: USAGE,
    parts: [
      [README, "install"],
      [README, "use"],
      [README, "where-it-works"],
      [USAGE, "with-codex"],
      [USAGE, "what-is-kept"],
      [USAGE, "what-is-offered"],
      [USAGE, "opening-them-again"],
      [USAGE, "one-work-one-conversation"],
      [USAGE, "after-a-change-of-account"],
      [USAGE, "what-still-runs"],
      [USAGE, "temporary-folders"],
      [USAGE, "permissions"],
      [USAGE, "what-it-does-not-do"],
      [README, "remove-it"],
      [USAGE, "from-a-copy"],
    ],
  },
  recover: { file: "docs/recover.md", passes: PASSES },
  // Its decisions are sentences whose start is in bold, and some go on after it: a list of paragraphs, not facts.
  architecture: { file: "docs/architecture.md", passes: [callout] },
  legal: { file: "site/legal.md", passes: PASSES },
};

/** A page of text as it stands in a language folder. */
const textAt = await textFolders<TextKind, Language>({
  repository: join(import.meta.dir, "../.."),
  first: DEFAULT_LANGUAGE,
  codes: LANGUAGE_CODES,
  manifest: MANIFEST,
  page: fromShell,
  file: fileAt,
  site: SITE,
});

/** What a page of text says in a language folder; nothing for the home page, which is not one. */
export const textPageOf = (kind: Kind, folder: Folder): TextPage | undefined =>
  kind === "home" ? undefined : textAt(kind, folder);
