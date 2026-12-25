/**
 * A text of the repository in another language: the same Markdown file beside the first (usage.fr.md), read on GitHub and
 * on the site. The first one leads. Its translation says on its last line which state of the first it was made from, and
 * has the same blocks in the same order, with the same code, links and numbers in each. What the words mean is for
 * whoever writes it: no program checks that.
 */
import { posix } from "node:path";
import { DEFAULT_LANGUAGE, LANGUAGE_CODES, type Language } from "../text/words.ts";
import { headingsOf, htmlOf } from "./markdown.ts";

export type Read = (path: string) => Promise<string>;
export interface Text {
  markdown: string;
  html: string;
}

const others = LANGUAGE_CODES.filter((code) => code !== DEFAULT_LANGUAGE);
const VARIANT = new RegExp(`\\.(?:${others.join("|")})\\.md$`);
/** The file of a text in a language, and the first file of any of them. */
const fileIn = (path: string, language: Language) => path.replace(/\.md$/, `.${language}.md`);
const firstOf = (path: string) => path.replace(VARIANT, ".md");

/** The last line of a translation. */
export const stampOf = (path: string, markdown: string) =>
  `<!-- From ${path}, ${new Bun.CryptoHasher("sha256").update(markdown).digest("hex").slice(0, 12)} -->`;

const BLOCK = /<(h\d|p|ul|ol|li|table|tr|t[dh]|pre|blockquote)\b[^>]*>/;
/** The blocks of a page in their order, each said by what does not change with the language: its kind, and the code, the
    links and the numbers in it. */
function blocksOf(html: string): string[] {
  const [, ...cut] = html.split(BLOCK);
  return Array.from({ length: cut.length / 2 }, (_, at) => {
    const [kind = "", inside = ""] = cut.slice(2 * at);
    const all = (text: string, pattern: RegExp) =>
      [...text.matchAll(pattern)].map(([, one = ""]) => one);
    const words = inside.replace(/<code[^>]*>[^<]*|<[^>]*>|&#?\w+;/g, " ");
    const held = [
      ...all(inside, /<code[^>]*>([^<]*)/g),
      ...all(inside, /<a [^>]*href="([^"]*)"/g),
      ...all(words, /(\d+(?:[.,]\d+)*)/g).map((number) => number.replaceAll(",", ".")),
    ];
    return `${kind} [${held.toSorted().join(", ")}]`;
  });
}

/** The first block where a translation is not made as the first file; nothing when there is none. */
function apart(first: readonly string[], translated: readonly string[]): string {
  const longest = first.length > translated.length ? first : translated;
  const at = longest.findIndex((_, place) => first[place] !== translated[place]);
  if (at < 0) return "";
  const [there = "nothing", here = "nothing"] = [first[at], translated[at]];
  return `its block ${at + 1} is ${here}, that of the first is ${there}`;
}

/** Every file of `paths` in a language, its headings and its links named as in the first: a link holds in all. */
export async function textsIn(
  language: Language,
  paths: readonly string[],
  read: Read,
): Promise<ReadonlyMap<string, Text>> {
  const firsts = await Promise.all(
    paths.map(async (path) => {
      const markdown = await read(path);
      return { path, markdown, html: htmlOf(markdown) };
    }),
  );
  if (language === DEFAULT_LANGUAGE) return new Map(firsts.map((first) => [first.path, first]));

  const translated = await Promise.all(
    firsts.map(async (first) => {
      const file = fileIn(first.path, language);
      const markdown = await read(file);
      const stamp = stampOf(first.path, first.markdown);
      if (!markdown.endsWith(`\n${stamp}\n`))
        throw new Error(
          `${file} is behind ${first.path}: once it says the same, it ends with ${stamp}`,
        );
      return { first, file, markdown, html: htmlOf(markdown.slice(0, -stamp.length - 1)) };
    }),
  );
  /** What each heading of a translation is named, on GitHub, and its name in the first file. */
  const names = new Map(
    translated.flatMap(({ first, file, html }) => {
      const own = headingsOf(html);
      return headingsOf(first.html).map(({ id }, at) => [`${file}#${own[at]?.name}`, id] as const);
    }),
  );
  function linkOf(link: string, file: string): string {
    if (/^[a-z]+:/.test(link)) return link;
    const [target = "", name = ""] = link.split("#");
    const path = target ? posix.join(posix.dirname(file), target) : file;
    // Its own first file is where its reader changes language; any other would leave them there with no notice.
    if (VARIANT.test(file) && paths.includes(path) && path !== firstOf(file))
      throw new Error(`${file} leads to ${path}, which is in another language`);
    const id = names.get(`${path}#${decodeURIComponent(name)}`) ?? name;
    const way = target && posix.relative(posix.dirname(file), firstOf(path));
    return id ? `${way}#${id}` : way;
  }
  const led = (html: string, file: string) =>
    html.replace(/(<a [^>]*href=")([^"]*)/g, (_, tag, link) => `${tag}${linkOf(link, file)}`);

  return new Map(
    translated.map(({ first, file, markdown, html }) => {
      const ids = headingsOf(first.html).map(({ id }) => id);
      const text = led(html, file).replace(
        /(<h\d) id="[^"]*"/g,
        (_, tag) => `${tag} id="${ids.shift()}"`,
      );
      const differs = apart(blocksOf(led(first.html, first.path)), blocksOf(text));
      if (differs) throw new Error(`${file} is not made as ${first.path}: ${differs}`);
      return [first.path, { markdown, html: text }] as const;
    }),
  );
}
