import { make, writeText } from "menisk/site/kit/dom.ts";
import type { Kept } from "../demo.ts";
import type { Words } from "../text/words.ts";

export interface Folder {
  box: HTMLElement;
  /** Where the work waits, once its conversation stopped. */
  mouth: HTMLElement;
  /** The sheets that are kept come out of the folder, the others go back into it. */
  show: (kept: Kept | undefined) => void;
}

/** A sheet of the folder: its name, what is written on it, and its class when others come before it. */
function sheet(name: string, place = "") {
  const title = make("b", name);
  const text = make("p");
  return { title, text, box: make(`div.sheet${place}`, title, text) };
}

/** The folder where Ligamen keeps a conversation, with what it holds now. */
export function drawFolder(words: Words): Folder {
  const { how } = words;
  const end = sheet("", ".end");
  const answer = sheet(how.sheets.answer, ".answer");
  const request = sheet(how.sheets.request);
  writeText(request.text, how.ask);
  const mouth = make("div.mouth");
  const front = make("div.front", mouth, make("b", how.folder), make("code", "~/.ligamen"));
  return {
    box: make("div.folder", make("div.back"), end.box, answer.box, request.box, front),
    mouth,
    show(kept) {
      for (const { box } of [request, answer]) box.classList.toggle("out", kept !== undefined);
      end.box.classList.toggle("out", kept?.end !== undefined);
      if (!kept) return;
      writeText(answer.text, `✓ ${how.steps[kept.answer] ?? ""}`);
      if (!kept.end) return;
      writeText(end.title, how.ends[kept.end].sheet);
      writeText(end.text, how.ends[kept.end].text);
    },
  };
}
