/** A page of text, from its shell (reading.html): what is read stands in the HTML, with no script to wait for. */
import { type Folder, fromShell, type Kind } from "../pages.ts";
import { DEFAULT_LANGUAGE, WORDS, type Words } from "../text/words.ts";
import { idsIn, type WrittenPage } from "./written.ts";

/** The pages that lead to each other at their top, and the name of each. */
const SWITCH = [
  ["docs", "guide"],
  ["architecture", "made"],
] as const;

function switchOn(kind: Kind, folder: Folder, links: Words["links"]): string {
  if (!SWITCH.some(([one]) => one === kind)) return "";
  return SWITCH.map(([one, name]) => {
    const current = one === kind ? ' aria-current="page"' : "";
    return `<a href="${fromShell(one, folder)}"${current}>${links[name]}</a>`;
  }).join("");
}

export function readingPage(
  shell: string,
  kind: Kind,
  folder: Folder,
  { opening, parts }: WrittenPage,
): string {
  const { links } = WORDS[folder || DEFAULT_LANGUAGE];
  const inside = {
    "docs-switch": switchOn(kind, folder, links),
    "docs-opening": opening,
    "docs-rail": parts.map(({ id, title }) => `<a href="#${id}">${title}</a>`).join(""),
    "docs-text": parts
      .map(({ id, html }) => `<section class="part prose" id="${id}">${html}</section>`)
      .join(""),
  };
  const page = new HTMLRewriter();
  for (const [id, html] of Object.entries(inside))
    page.on(`#${id}`, { element: (box) => void box.setInnerContent(html, { html: true }) });
  const named = { "docs-switch": links.docs, "docs-rail": links.here };
  for (const [id, name] of Object.entries(named))
    page.on(`#${id}`, { element: (box) => void box.setAttribute("aria-label", name) });
  const html = page.transform(shell);
  const twice = idsIn(html).find((id, at, ids) => ids.indexOf(id) !== at);
  if (twice) throw new Error(`the page ${kind} has two elements named ${twice}`);
  return html;
}
