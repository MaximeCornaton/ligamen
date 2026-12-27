import {
  afterAll,
  afterEach,
  beforeAll,
  beforeEach,
  describe,
  expect,
  spyOn,
  test,
} from "bun:test";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { keep, kept } from "menisk/site/kit/kept.ts";
import { SCRIPT_STATE, type ScriptState } from "menisk/site/kit/script.ts";
import { build } from "../build.ts";
import { STEP } from "../draw/piece.ts";
import { PAGES, TEXT_KINDS } from "../pages.ts";
import { PLACE_IDS, PLACES } from "../places.ts";
import { LANGUAGE_CODES, LANGUAGES, type Language, WORDS } from "../text/words.ts";

const HOME = "https://example.org/ligamen/";
const at = (language: Language) => `${HOME}${language}/`;

/**
 * The site as it is published, and the program of each kind of page in one file: an import of it runs all of it again,
 * and shares nothing with the last run.
 */
const folder = mkdtempSync(join(tmpdir(), "ligamen-page-"));
const site = join(folder, "site");
const programs = join(folder, "programs");
beforeAll(async () => {
  await build(site);
  await Bun.build({
    entrypoints: ["main", "reading"].map((name) => join(import.meta.dir, `../${name}.ts`)),
    outdir: programs,
    throw: true,
  });
});
afterAll(() => rmSync(folder, { recursive: true }));

/** A browser in memory, in which nothing is laid out. */
function browse(prefersReducedMotion: "reduce" | "no-preference"): void {
  const settings = {
    device: { prefersReducedMotion },
    // The styles and the program that the page asks for are not read from its address.
    handleDisabledFileLoadingAsSuccess: true,
  } as const;
  GlobalRegistrator.register({ url: HOME, settings });
}
// Without a size, what moves has no way to go.
beforeEach(() => browse("reduce"));
afterEach(() => GlobalRegistrator.unregister());

/** The runs so far: each has a name of its own, so that it is not taken for the last one. */
let runs = 0;
/** Opens the page at an address, its script in `state` as it runs. */
async function open(address = HOME, state: ScriptState = "coming"): Promise<void> {
  history.replaceState(null, "", address);
  const html = await Bun.file(
    join(site, location.pathname.slice("/ligamen/".length), "index.html"),
  ).text();
  const page = new DOMParser().parseFromString(html, "text/html");
  document.replaceChildren(page.documentElement);
  document.documentElement.setAttribute(SCRIPT_STATE, state);
  runs += 1;
  await import(`${join(programs, document.body.dataset.page ? "reading" : "main")}.js?run=${runs}`);
}

const stateNow = () => document.documentElement.getAttribute(SCRIPT_STATE);
const all = (selector: string) => [...document.querySelectorAll<HTMLElement>(selector)];
const pressed = (box: ParentNode) =>
  [...box.querySelectorAll('[aria-pressed="true"], [aria-current]')].map((one) => one.textContent);
const press = (box: ParentNode | undefined, name: string) =>
  [...(box?.querySelectorAll<HTMLElement>("button, a") ?? [])]
    .find((one) => one.textContent === name)
    ?.click();
const pressLanguage = (language: Language) => press(all("#languages")[0], LANGUAGES[language]);
/** The reader goes back, forward or to a section: the address is another one, and the page is told. */
const returnTo = (address: string) => {
  history.replaceState(null, "", address);
  dispatchEvent(new PopStateEvent("popstate"));
};
/** What the page says of its language, wherever it says it. */
const said = () => ({
  lang: document.documentElement.lang,
  title: document.title,
  sections: all("section h2").map((title) => title.textContent),
  pressed: pressed(all("#languages")[0] ?? document),
});
const saidIn = (language: Language) => {
  const { meta, how, kept, where, install } = WORDS[language];
  return {
    lang: language,
    title: meta.title,
    sections: [how, kept, where, install].map(({ title }) => title),
    pressed: [LANGUAGES[language]],
  };
};

describe("the page as it opens", () => {
  test.each([...LANGUAGE_CODES])("at an address in %s, it speaks that language", async (code) => {
    await open(at(code));
    expect(said()).toEqual(saidIn(code));
  });
  test.each([
    ["en-GB", "en"],
    ["fr-FR", "fr"],
    ["de-DE", "en"],
  ] as const)("in a browser in %s and at no language, it speaks %s", async (browser, language) => {
    Object.defineProperty(navigator, "language", { value: browser });
    await open();
    expect(said()).toEqual(saidIn(language));
  });
  test("it keeps nothing of a reader who chose nothing", async () => {
    await open();
    expect(localStorage).toHaveLength(0);
  });
  test("every part of it is drawn", async () => {
    await open();
    const parts = all("#nav, #promise h1, #scene, section, #footer, #footer-links");
    expect(parts).toHaveLength(9);
    for (const part of parts) expect(part.innerHTML).not.toBe("");
    expect(stateNow()).toBe("ran");
  });
  test("it uses what was chosen on an earlier visit", async () => {
    keep("language", "fr");
    keep("light", "night");
    await open();
    expect(said()).toEqual(saidIn("fr"));
    expect(pressed(all("#lights")[0] ?? document)).toEqual([WORDS.fr.lights.night]);
    expect(document.documentElement.dataset.light).toBe("night");
  });
  test.each(["#lights", "#languages", "#where .choice"])("%s has one choice made", async (name) => {
    await open();
    const boxes = all(name);
    expect(boxes.length).toBeGreaterThan(0);
    for (const box of boxes) expect(pressed(box)).toHaveLength(1);
  });
});

test("the two windows are those of the places chosen, before any choice and after each", async () => {
  await open();
  const parts = () => all("#where .bridge > *");
  const chosen = () => all("#where .choice").flatMap(pressed);
  const drawn = () => all("#where .bridge .bar b").map((name) => name.textContent ?? "");
  expect(parts().map((part) => part.classList[0])).toEqual(["terminal", "joint", "terminal"]);
  expect(drawn()).toEqual(chosen());
  for (const box of [0, 1])
    for (const { name } of PLACE_IDS.map((id) => PLACES[id])) {
      press(all("#where .choice")[box], name);
      expect(drawn()[box]).toBe(name);
      expect(drawn()).toEqual(chosen());
    }
});

test("a conversation has one hue: that of its piece, wherever the demo names it", async () => {
  await open();
  const hueOf = (one: Element | undefined) =>
    one?.getAttribute("style")?.match(/--piece: ([^;]+)/)?.[1];
  const hues = new Set<string | undefined>();
  // The last act that the demo offers stops a conversation, opens the next one or takes the work over: it goes on.
  for (let act = 0; act < 12; act++) {
    all("#how .acts button").at(-1)?.click();
    const named = hueOf(all("#how .bar .who")[0]);
    expect(named).toBe(hueOf(all("#how .chain .piece").at(-1)));
    hues.add(named);
  }
  expect(hues.size).toBeGreaterThan(1);
  expect(hues).not.toContain(undefined);
});

describe("what moves", () => {
  /** What was animated since it was last asked, from what, and when. */
  let started: { moved: Element; from: Keyframe | undefined; timing: KeyframeAnimationOptions }[] =
    [];
  const newlyStarted = () => started.splice(0);
  beforeEach(async () => {
    await GlobalRegistrator.unregister();
    browse("no-preference");
    started = [];
    Object.defineProperty(Element.prototype, "animate", {
      value(this: Element, [from]: Keyframe[], timing: KeyframeAnimationOptions) {
        started.push({ moved: this, from, timing });
        return { finished: new Promise(() => {}), pause() {}, play() {}, cancel() {} };
      },
    });
  });

  test("the parts come in with a page drawn before its reader, and the work goes over once", async () => {
    await open();
    const works = newlyStarted().filter(({ moved }) => moved.classList.contains("passes"));
    expect(works.map(({ from }) => from)).toEqual([{ offset: 0, offsetDistance: "0%" }]);
  });
  // Its reader has the page as the build wrote it: what the script draws in its place does not come in again.
  test("nothing comes in again when the script is late, then what is new does", async () => {
    await open(HOME, "settled");
    expect(stateNow()).toBe("ran");
    expect(newlyStarted()).toHaveLength(0);

    // The last act stops the conversation, then opens the next one: it grows, its edge with its face.
    const act = () => all("#how .acts button").at(-1)?.click();
    act();
    expect(newlyStarted()).toHaveLength(0);
    act();
    const fitted = newlyStarted();
    const last = all("#how .chain .piece:last-child > g");
    expect(last).toHaveLength(2);
    expect(fitted).toHaveLength(2);
    expect(last.every((one, at) => one === fitted[at]?.moved)).toBe(true);
    for (const { from } of fitted)
      expect(from).toEqual({ offset: 0, scale: "0", translate: "40px -60px" });

    press(all("#where .choice")[0], PLACES.jetbrains.name);
    expect(newlyStarted().map(({ moved }) => moved.getAttribute("class"))).toEqual(["passes"]);
  });
  test("the work goes over once the windows are there, and rests on the second conversation", async () => {
    await open();
    newlyStarted();
    document.documentElement.style.setProperty("--rise-time", "321ms");
    press(all("#where .choice")[0], PLACES.jetbrains.name);
    const [over] = newlyStarted();
    // Until then it waits where it starts, not where it rests.
    expect(over?.timing).toMatchObject({ delay: 321, fill: "backwards" });

    const css = await Bun.file(join(import.meta.dir, "../page.css")).text();
    const [, start, end, rest] =
      css.match(/offset-path: path\("M(\S+) 0H(\S+)"\);[^}]*offset-distance: (\S+)%;/) ?? [];
    const stands = Number(start) + ((Number(end) - Number(start)) * Number(rest)) / 100;
    const radius = Number(over?.moved.querySelector("circle")?.getAttribute("r"));
    expect(Math.abs(stands - STEP)).toBeLessThan(radius);
  });
  test("the work of the demo has one place once the page is laid out, and leaves it at a stop", async () => {
    const laidOut: (() => void)[] = [];
    Object.defineProperty(globalThis, "ResizeObserver", {
      value: class {
        constructor(tell: () => void) {
          laidOut.push(tell);
        }
        observe() {}
        disconnect() {}
      },
    });
    await open();
    const placed = () => all("#how .play > .work");
    expect(placed()).toHaveLength(0);
    for (const tell of [...laidOut, ...laidOut]) tell();
    expect(placed()).toHaveLength(1);
    const across = () => Number.parseFloat(placed()[0]?.style.translate ?? "");
    const working = across();
    // Nothing else is laid out: only the folder stands far from where the conversations are.
    const FOLDER_AT = 1000;
    const [mouth] = all("#how .mouth");
    if (!mouth) throw new Error("the folder has no mouth");
    mouth.getBoundingClientRect = () => new DOMRect(FOLDER_AT, 0);
    all("#how .acts button").at(-1)?.click();
    expect(placed()).toHaveLength(1);
    expect(across()).toBeGreaterThan(working + FOLDER_AT / 2);
  });
  test("another language draws the page in place: nothing comes in again", async () => {
    await open(at("en"));
    newlyStarted();
    pressLanguage("fr");
    expect(newlyStarted()).toHaveLength(0);
  });
});

describe("the language", () => {
  test("a link to a section keeps the one on the screen, whatever another tab chose", async () => {
    await open();
    keep("language", "fr");
    returnTo(`${HOME}#kept`);
    expect(said()).toEqual(saidIn("en"));
  });
  test.each([
    ["en", "fr"],
    ["fr", "en"],
  ] as const)(
    "from %s, a press on %s is said, addressed and kept; Back undoes the first two",
    async (one, other) => {
      await open(at(one));
      pressLanguage(other);
      expect(said()).toEqual(saidIn(other));
      expect(location.href).toBe(at(other));
      expect(kept("language")).toBe(other);
      returnTo(at(one));
      expect(said()).toEqual(saidIn(one));
      expect(kept("language")).toBe(other);
    },
  );
  test("another language keeps the places chosen", async () => {
    await open(at("en"));
    press(all("#where .choice")[0], PLACES.jetbrains.name);
    pressLanguage("fr");
    expect(pressed(all("#where .choice")[0] ?? document)).toEqual([PLACES.jetbrains.name]);
  });
  test("a press on the one shown is a choice too", async () => {
    await open(at("fr"));
    pressLanguage("fr");
    expect(kept("language")).toBe("fr");
  });
});

describe("a page of text", () => {
  const drawn = () => all("#nav, #lights, #footer, #footer-links, .seam");
  test.each([...TEXT_KINDS])(
    "%s is its HTML, and its program draws what stands around",
    async (kind) => {
      const address = `${HOME}${PAGES.folderOf(kind, "")}`;
      await open(address);
      expect(document.documentElement.lang).toBe("en");
      expect(pressed(all("#languages")[0] ?? document)).toEqual([LANGUAGES.en]);
      expect(drawn()).toHaveLength(5);
      expect(stateNow()).toBe("ran");
      for (const part of drawn()) expect(part.innerHTML).not.toBe("");
      const rail = all("#docs-rail a").map((link) => link.getAttribute("href"));
      expect(rail).toEqual(all("#docs-text .part").map(({ id }) => `#${id}`));
      // Where the reader is in the page is read at the next frame, once the page is on the screen.
      await new Promise(requestAnimationFrame);
      expect(all("#docs-rail [aria-current]")).toHaveLength(1);
    },
  );
  test("every link to a page of the site is whole, from wherever it is drawn", async () => {
    for (const [from, folder] of [
      ["", ""],
      ["fr/", "fr"],
      ["docs/", ""],
      ["fr/docs/architecture/", "fr"],
      ["en/legal/", "en"],
    ] as const) {
      await open(`${HOME}${from}`);
      const links = all("#footer-links a").map((link) => link.getAttribute("href"));
      for (const kind of TEXT_KINDS)
        expect(links).toContain(`/ligamen/${PAGES.folderOf(kind, folder)}`);
    }
  });
  test.each([...TEXT_KINDS])(
    "%s is in the light that was chosen, and keeps nothing by itself",
    async (kind) => {
      const address = `${HOME}${PAGES.folderOf(kind, "")}`;
      await open(address);
      expect(localStorage).toHaveLength(0);
      press(all("#lights")[0], WORDS.en.lights.night);
      document.documentElement.removeAttribute("data-light");
      await open(address);
      expect(document.documentElement.dataset.light).toBe("night");
    },
  );
  test.each(["", "docs/"])("/%s follows the light chosen in another tab", async (path) => {
    keep("light", "night");
    await open(`${HOME}${path}`);
    keep("light", "day");
    dispatchEvent(new StorageEvent("storage", { key: "light" }));
    expect(document.documentElement.dataset.light).toBe("day");
    expect(pressed(all("#lights")[0] ?? document)).toEqual([WORDS.en.lights.day]);
  });
  test("the legal page names all that a reader's choices keep", async () => {
    await open(at("en"));
    press(all("#lights")[0], WORDS.en.lights.night);
    pressLanguage("fr");
    const names = Object.keys(localStorage);
    expect(names).toHaveLength(2);
    await open(`${HOME}legal/`);
    const named = all("#privacy-of-this-site code").map((name) => name.textContent);
    expect(named.toSorted()).toEqual([...names, "localStorage"].toSorted());
  });
  test("every link inside a page leads to a place that is there", async () => {
    for (const from of ["en/", "fr/", "docs/", "fr/docs/", "docs/architecture/", "fr/legal/"]) {
      await open(`${HOME}${from}`);
      const inside = all('a[href^="#"]').map((link) => link.getAttribute("href") ?? "");
      expect(inside.length).toBeGreaterThan(0);
      for (const to of inside)
        expect([from, to, document.getElementById(to.slice(1)) !== null]).toEqual([from, to, true]);
    }
  });
  test("the guide is one press away from the lines to install", async () => {
    await open(at("fr"));
    expect(all("a.guide").map((link) => link.getAttribute("href"))).toEqual(["/ligamen/fr/docs/"]);
  });
  test("the foot names the sections for what they are there: of this page, or of the home page", async () => {
    const { here, home } = WORDS.en.links;
    const first = () => all("#footer-links h3")[0]?.textContent;
    await open(at("en"));
    expect(first()).toBe(here);
    await open(`${HOME}docs/`);
    expect(first()).toBe(home);
  });
  /** Where the page sends its reader, which a browser in memory does not follow. */
  const sentTo = () => spyOn(location, "replace").mockImplementation(() => {});
  test("at no language, a reader of French is sent to the French page, at the same part", async () => {
    const sent = sentTo();
    keep("language", "fr");
    await open(`${HOME}docs/architecture/#decisions`);
    expect(sent.mock.calls).toEqual([["/ligamen/fr/docs/architecture/#decisions"]]);
    expect(stateNow()).toBe("leaving");
    // It is on its way: nothing more is drawn of a page in another language.
    const file = Bun.file(join(site, "docs/architecture/index.html"));
    const served = new DOMParser().parseFromString(await file.text(), "text/html");
    expect(document.body.innerHTML === served.body.innerHTML).toBe(true);
  });
  test("at an address that says its language, or in that of the reader, none is sent away", async () => {
    const sent = sentTo();
    await open(`${HOME}docs/`);
    keep("language", "fr");
    await open(`${HOME}en/docs/`);
    expect(all("#docs-opening h1")[0]?.textContent).toBe("Using Ligamen");
    expect(sent).not.toHaveBeenCalled();
  });
  test("a press on the other language is kept and addressed, then the page is asked again", async () => {
    const asked = spyOn(location, "reload").mockImplementation(() => {});
    await open(`${HOME}en/docs/#permissions`);
    pressLanguage("fr");
    expect(location.href).toBe(`${HOME}fr/docs/#permissions`);
    expect(kept("language")).toBe("fr");
    expect(asked).toHaveBeenCalledTimes(1);
  });
  test("back at an address in another language, the page is asked again; at another part of it, not", async () => {
    const asked = spyOn(location, "reload").mockImplementation(() => {});
    await open(`${HOME}en/docs/`);
    returnTo(`${HOME}en/docs/#permissions`);
    expect(asked).not.toHaveBeenCalled();
    returnTo(`${HOME}fr/docs/`);
    expect(asked).toHaveBeenCalledTimes(1);
  });
});
