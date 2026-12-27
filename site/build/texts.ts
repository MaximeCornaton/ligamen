// The pages of text of Ligamen's site, made from the Markdown of the repository (menisk/site/kit/build/text-pages.ts):
// which parts each is made of and what draws it, how each language writes its numbers, and where the files and the pages are. That engine
// is the only way from Markdown to a page; here is what is Ligamen's.
import { join } from "node:path";
import { callout } from "menisk/site/kit/build/passes/callout.ts";
import { facts } from "menisk/site/kit/build/passes/facts.ts";
import { type Source, type TextPage, textPages } from "menisk/site/kit/build/text-pages.ts";
import { translations } from "menisk/site/kit/build/translation.ts";
import { fileAt, SITE } from "../addresses.ts";
import { type Folder, fromShell, type Kind, spokenIn, type TextKind } from "../pages.ts";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language, WORDS } from "../text/words.ts";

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
      [USAGE, "one-work-one-conversation"],
      [USAGE, "what-still-runs"],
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

const { textsIn } = translations<Language>({
  first: DEFAULT_LANGUAGE,
  codes: LANGUAGE_CODES,
  numbers: {
    en: { group: ",", decimal: "." },
    // A version keeps its stop in French.
    fr: { group: " \u00a0\u202f", decimal: ",." },
  },
});

const pagesIn = textPages({ manifest: MANIFEST, textsIn });

const REPOSITORY = join(import.meta.dir, "../..");
const read = (path: string) => Bun.file(join(REPOSITORY, path)).text();

/** Every page of text as it stands in a language folder: its links stay in that folder. */
function textsOf(folder: Folder) {
  const language = spokenIn(folder);
  const ways = {
    read,
    page: (kind: TextKind) => fromShell(kind, folder),
    file: fileAt,
    site: SITE,
  };
  return pagesIn(language, ways, WORDS[language]);
}

const BUILT = new Map(
  await Promise.all(
    (["", ...LANGUAGE_CODES] as const).map(
      async (folder) => [folder, await textsOf(folder)] as const,
    ),
  ),
);

const isText = (kind: Kind): kind is TextKind => Object.hasOwn(MANIFEST, kind);

/** What a page of text says in a language folder; nothing for the home page, which is not one. */
export function textPageOf(kind: Kind, folder: Folder): TextPage | undefined {
  if (!isText(kind)) return undefined;
  const page = BUILT.get(folder)?.get(kind);
  if (!page) throw new Error(`no page of text is built for "${kind}"`);
  return page;
}
