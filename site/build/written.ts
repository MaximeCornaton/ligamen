/**
 * The pages of text, made from the Markdown of the repository: a text has one home, which GitHub and the site both
 * show. The manifest says which parts a page is made of; the rest of this file is the only way from Markdown to a page.
 */
import { posix } from "node:path";
import { type Kind, WRITTEN, type WrittenKind } from "../pages.ts";
import type { Language } from "../text/words.ts";
import { plain } from "./markdown.ts";
import { type Read, type Text, textsIn } from "./translation.ts";

/** One part of a page: a file, and the id of a `## ` heading in it. */
type Part = readonly [file: string, id: string];
interface Source {
  /** Its title and its opening are those of the page. */
  file: string;
  /** In the order of the page; all those of the file when it says none. */
  parts?: readonly Part[];
}

const README = "README.md";
const USAGE = "docs/usage.md";
const MANIFEST: Record<WrittenKind, Source> = {
  docs: {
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
  recover: { file: "docs/recover.md" },
  architecture: { file: "docs/architecture.md" },
  legal: { file: "site/legal.md" },
};
const FILES = [
  ...new Set(
    Object.values(MANIFEST).flatMap(({ file, parts = [] }) => [file, ...parts.map(([one]) => one)]),
  ),
];

export interface WrittenPart {
  id: string;
  title: string;
  html: string;
}
export interface WrittenPage {
  title: string;
  /** The first sentence of its text, with no markup. */
  description: string;
  /** What stands before the first part, the title included. */
  opening: string;
  parts: readonly WrittenPart[];
}

/** Where the files and the pages are. */
export interface Ways {
  read: Read;
  page(kind: WrittenKind): string;
  /** Where to read a file that no page is made of. */
  file(path: string): string;
}

const PART = /^(?=<h2 id=")/m;
const HEADING = /^<h2 id="([^"]+)">(.*)<\/h2>\n/;
const ELSEWHERE = /^[a-z]+:/;

/** What the elements of a piece of HTML are named. */
export const idsIn = (html: string) =>
  [...html.matchAll(/ id="([^"]+)"/g)].map(([, id = ""]) => id);
/** What a page of results has the room to show. */
const FIRST_SENTENCE = /^.*?\.(?= |$)/;

/** A list where each thing begins with its name, in bold and with a full stop of its own. */
const FACT = /<li><strong>((?:(?!<\/strong>).)+)\.<\/strong> ((?:(?!<\/?[uo]l>|<li>).)+)<\/li>\n/gs;
const LIST = /<ul>\n((?:(?!<\/?[uo]l>).)+)<\/ul>/gs;
/** Such a list is drawn as short facts (the kit's docs.css), any other stays as it is. */
const withFacts = (html: string) =>
  html.replace(LIST, (list, items: string) =>
    items.replace(FACT, "") === ""
      ? `<dl class="facts">\n${items.replace(FACT, "<div><dt>$1</dt><dd>$2</dd></div>\n")}</dl>`
      : list,
  );

/** A file, cut at its `## ` headings. */
function cut(path: string, { markdown, html }: Text) {
  const [opening = "", ...parts] = withFacts(html).split(PART);
  const [title, description] = markdown.split("\n\n");
  return {
    title: plain(title?.replace(/^# /, "")),
    description: plain(description).match(FIRST_SENTENCE)?.[0] ?? "",
    opening,
    parts: parts.map((part): WrittenPart => {
      const [heading, id, title] = part.match(HEADING) ?? [];
      if (!heading || !id || !title) throw new Error(`${path} has a heading that is not read`);
      return { id, title, html: `<h2>${title}</h2>\n${part.slice(heading.length)}` };
    }),
  };
}

/** The pages of the manifest, with no link followed yet. */
function gathered(texts: ReadonlyMap<string, Text>) {
  const files = new Map([...texts].map(([path, text]) => [path, cut(path, text)]));
  function fileOf(path: string) {
    const file = files.get(path);
    if (!file) throw new Error(`${path} is not read`);
    return file;
  }
  function partOf([path, id]: Part) {
    const part = fileOf(path).parts.find((one) => one.id === id);
    if (!part) throw new Error(`${path} has no part ${id}`);
    return { ...part, from: path };
  }
  return WRITTEN.map((kind) => {
    const { file, parts } = MANIFEST[kind];
    const { parts: own, ...top } = fileOf(file);
    const taken = parts ?? own.map(({ id }): Part => [file, id]);
    return { ...top, kind, file, parts: taken.map(partOf) };
  });
}

/** Every page of text in a language. A link to what one of them holds goes there, any other to the file itself. */
export async function writtenPages(
  ways: Ways,
  language: Language,
): Promise<ReadonlyMap<Kind, WrittenPage>> {
  const pages = gathered(await textsIn(language, FILES, ways.read));
  type Gathered = (typeof pages)[number];

  const idsOf = ({ parts }: Gathered, from: string) =>
    parts.filter((part) => part.from === from).flatMap(({ id, html }) => [id, ...idsIn(html)]);
  for (const { file, title, description } of pages)
    if (!title || !description) throw new Error(`${file} does not begin with a title and a text`);

  function wayTo(link: string, from: string, on: Gathered): string {
    if (ELSEWHERE.test(link)) return link;
    const [target = "", id = ""] = link.split("#");
    const path = target ? posix.join(posix.dirname(from), target) : from;
    const there = pages.find((one) => (id ? idsOf(one, path).includes(id) : one.file === path));
    const anchor = id && `#${id}`;
    if (there === on && anchor) return anchor;
    return `${there ? ways.page(there.kind) : ways.file(path)}${anchor}`;
  }
  const led = (html: string, from: string, on: Gathered) =>
    new HTMLRewriter()
      .on("a[href]", {
        element: (a) => void a.setAttribute("href", wayTo(a.getAttribute("href") ?? "", from, on)),
      })
      .transform(html);

  return new Map(
    pages.map((page) => [
      page.kind,
      {
        title: page.title,
        description: page.description,
        opening: led(page.opening, page.file, page),
        parts: page.parts.map(({ id, title, html, from }) => ({
          id,
          title,
          html: led(html, from, page),
        })),
      },
    ]),
  );
}
