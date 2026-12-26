import { heading, make } from "menisk/site/kit/dom.ts";

/** What opens a section with controls: the end of its lead, which asks to use them, is shown with them. */
export function opening({ title, lead, act }: Record<"title" | "lead" | "act", string>) {
  const box = heading(title, lead);
  box.lastElementChild?.append(" ", make("span.scripted", act));
  return box;
}
