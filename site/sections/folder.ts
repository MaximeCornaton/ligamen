import { make, writeText } from "menisk/site/kit/dom.ts";
import type { Kept } from "../demo.ts";
import type { Words } from "../text/words.ts";

export interface Folder {
  box: HTMLElement;
  /** Where the work waits, once its conversation stopped. */
  mouth: HTMLElement;
  /** The request and the last answer are always there; how it stopped comes out of the folder, or goes back into it. */
  show: (kept: Kept) => void;
}

/** A sheet of the folder: its name, what is written on it, and its classes: its place in the folder, its tone, `out` when it shows. */
function sheet(name: string, place = "") {
  const title = make("b", name);
  const text = make("p");
  return { title, text, box: make(`div.sheet${place}`, title, text) };
}

/** The folder where Ligamen keeps a conversation, with what it holds now. */
export function drawFolder(words: Words): Folder {
  const { how } = words;
  const end = sheet("", ".end.stops");
  const answer = sheet(how.sheets.answer, ".answer.done.out");
  const request = sheet(how.sheets.request, ".asks.out");
  writeText(request.text, how.ask);
  const mouth = make("div.mouth");
  const front = make("div.front", mouth, make("b", how.folder), make("code", "~/.ligamen"));
  return {
    box: make("div.folder", make("div.back"), end.box, answer.box, request.box, front),
    mouth,
    show({ answer: step, end: stopped }) {
      writeText(answer.text, `✓ ${how.steps[step] ?? ""}`);
      end.box.classList.toggle("out", stopped !== undefined);
      if (!stopped) return;
      writeText(end.title, how.ends[stopped].sheet);
      writeText(end.text, how.ends[stopped].text);
    },
  };
}
