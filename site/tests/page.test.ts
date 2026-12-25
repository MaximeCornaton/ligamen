import { afterAll, beforeAll, describe, expect, test } from "bun:test";
import { join } from "node:path";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { STORE } from "../light.ts";
import { LANGUAGE_CODES, LANGUAGES, type Language, WORDS } from "../text/words.ts";

const HOME = "https://example.org/ligamen/";

/** The whole page, opened once in a browser in memory: each test finds it as the one before left it. */
beforeAll(async () => {
  // Nothing is laid out here: what moves has no length to move by.
  const settings = { device: { prefersReducedMotion: "reduce" } } as const;
  GlobalRegistrator.register({ url: HOME, settings });
  const html = await Bun.file(join(import.meta.dir, "../index.html")).text();
  document.body.innerHTML = html.slice(html.indexOf("<header"), html.indexOf("</body>"));
  await import("../main.ts");
});
afterAll(() => GlobalRegistrator.unregister());

const all = (selector: string) => [...document.querySelectorAll<HTMLElement>(selector)];
const titles = () => all("#how h2, #kept h2, #where h2, #install h2").map((one) => one.textContent);
const titlesIn = (language: Language) => {
  const { how, kept, where, install } = WORDS[language];
  return [how, kept, where, install].map(({ title }) => title);
};
const press = (language: Language) =>
  all("#languages button")
    .find((button) => button.textContent === LANGUAGES[language])
    ?.click();
/** The reader goes back, forward or to a section: the address is another one, and the page is told. */
const returnTo = (path: string) => {
  history.replaceState(null, "", path);
  dispatchEvent(new PopStateEvent("popstate"));
};

test("the page opens in the language of a reader who chose none", () => {
  expect(titles()).toEqual(titlesIn("en"));
  expect(STORE.kept("language")).toBeNull();
});

test("the two windows and the way between them stand there before any choice", () => {
  const parts = all("#where .bridge > *").map((part) => part.classList[0]);
  expect(parts).toEqual(["terminal", "joint", "terminal"]);
});

test.each(["#lights", "#languages", "#where .choice"])("%s shows what is chosen", (switches) => {
  const boxes = all(switches);
  expect(boxes.length).toBeGreaterThan(0);
  for (const box of boxes) expect(box.querySelectorAll('[aria-pressed="true"]')).toHaveLength(1);
});

describe("the language", () => {
  test("a link to a section keeps the one on the screen, whatever another tab chose", () => {
    STORE.keep("language", "fr");
    returnTo(`${HOME}#kept`);
    expect(titles()).toEqual(titlesIn("en"));
  });
  test.each([...LANGUAGE_CODES].reverse())("a press on %s is said, addressed and kept", (code) => {
    press(code);
    expect(titles()).toEqual(titlesIn(code));
    expect(location.pathname).toBe(`/ligamen/${code}/`);
    expect(STORE.kept("language")).toBe(code);
  });
  test("a press on the one shown is a choice too", () => {
    STORE.keep("language", "fr");
    press("en");
    expect(STORE.kept("language")).toBe("en");
  });
  test("going back to an address says the page in its language, and keeps nothing", () => {
    returnTo(`${HOME}fr/`);
    expect(titles()).toEqual(titlesIn("fr"));
    expect(STORE.kept("language")).toBe("en");
  });
});
