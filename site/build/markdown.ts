/** Markdown as HTML, with the names that lead to its headings. */

/** Rendered at once, before anything reads it: a line of code never passes for a heading. */
export const htmlOf = (markdown: string): string =>
  Bun.markdown.html(markdown, { headings: { ids: true } });

/** With no markup. */
export const plain = (markdown = ""): string =>
  Bun.markdown.render(markdown).replaceAll("\n", " ").trim();

/** The headings of a page: the id of each, and what GitHub names it, which keeps its accents and numbers those that are
    named alike. */
export function headingsOf(html: string): { id: string; name: string }[] {
  const named = new Map<string, number>();
  return [...html.matchAll(/<h\d id="([^"]*)">(.*?)<\/h\d>/g)].map(([, id = "", title = ""]) => {
    const name = title
      .replace(/<[^>]*>|&#?\w+;/g, "")
      .toLowerCase()
      .replace(/[^\p{L}\p{N}_ -]/gu, "")
      .replaceAll(" ", "-");
    const before = named.get(name) ?? 0;
    named.set(name, before + 1);
    return { id, name: before ? `${name}-${before}` : name };
  });
}
