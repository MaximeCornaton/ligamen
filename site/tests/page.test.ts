import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, test } from "bun:test";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { GlobalRegistrator } from "@happy-dom/global-registrator";
import { build } from "../build.ts";
import { STORE } from "../light.ts";
import { PAGES, WRITTEN } from "../pages.ts";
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
beforeEach(() => {
  const settings = {
    // Without a size, what moves has no way to go.
    device: { prefersReducedMotion: "reduce" },
    // The styles and the program that the page asks for are not read from its address.
    handleDisabledFileLoadingAsSuccess: true,
  } as const;
  GlobalRegistrator.register({ url: HOME, settings });
});
afterEach(() => GlobalRegistrator.unregister());

/** The runs so far: each has a name of its own, so that it is not taken for the last one. */
let runs = 0;
async function open(address = HOME): Promise<void> {
  history.replaceState(null, "", address);
  const html = await Bun.file(join(site, address.slice(HOME.length), "index.html")).text();
  const page = new DOMParser().parseFromString(html, "text/html");
  document.replaceChildren(page.documentElement);
  runs += 1;
  await import(`${join(programs, document.body.dataset.page ? "reading" : "main")}.js?run=${runs}`);
}

const all = (selector: string) => [...document.querySelectorAll<HTMLElement>(selector)];
const pressed = (box: ParentNode) =>
  [...box.querySelectorAll('[aria-pressed="true"]')].map((button) => button.textContent);
const press = (box: ParentNode | undefined, name: string) =>
  [...(box?.querySelectorAll("button") ?? [])].find((one) => one.textContent === name)?.click();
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
  });
  // Every box of a written page is drawn again by its script: one drawn onto what it holds would say it twice.
  test.each(["", "en/", "fr/", "docs/", "legal/"])(
    "at /%s, drawing it again changes nothing of what it says",
    async (address) => {
      const served = await Bun.file(join(site, address, "index.html")).text();
      const written = new DOMParser().parseFromString(served, "text/html");
      await open(`${HOME}${address}`);
      const boxes = [...written.querySelectorAll("[data-written]")];
      expect(boxes.length).toBeGreaterThan(2);
      for (const box of boxes)
        expect([box.id, document.getElementById(box.id)?.innerHTML]).toEqual([
          box.id,
          box.innerHTML,
        ]);
    },
  );
  test("it uses what was chosen on an earlier visit", async () => {
    STORE.keep("language", "fr");
    STORE.keep("light", "night");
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

describe("the language", () => {
  test("a link to a section keeps the one on the screen, whatever another tab chose", async () => {
    await open();
    STORE.keep("language", "fr");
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
      expect(STORE.kept("language")).toBe(other);
      returnTo(at(one));
      expect(said()).toEqual(saidIn(one));
      expect(STORE.kept("language")).toBe(other);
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
    expect(STORE.kept("language")).toBe("fr");
  });
});

describe("a page of text", () => {
  const drawn = () => all("#nav, #lights, #footer, #footer-links, .seam");
  test.each([...WRITTEN])(
    "%s is its HTML, and its program draws what stands around",
    async (kind) => {
      const address = `${HOME}${PAGES.folderOf(kind, "")}`;
      await open(address);
      expect(document.documentElement.lang).toBe("en");
      expect(all("#languages button")).toHaveLength(0);
      expect(drawn()).toHaveLength(5);
      for (const part of drawn()) expect(part.innerHTML).not.toBe("");
      const rail = all("#docs-rail a").map((link) => link.getAttribute("href"));
      expect(rail).toEqual(all("#docs-text .part").map(({ id }) => `#${id}`));
      // Where the reader is in the page is read at the next frame, once the page is on the screen.
      await new Promise(requestAnimationFrame);
      expect(all("#docs-rail [aria-current]")).toHaveLength(1);
    },
  );
  test("every link to a page of the site is whole, from wherever it is drawn", async () => {
    for (const from of ["", "fr/", "docs/", "docs/architecture/", "legal/"]) {
      await open(`${HOME}${from}`);
      const links = all("#footer-links a").map((link) => link.getAttribute("href"));
      for (const kind of WRITTEN) expect(links).toContain(`/ligamen/${PAGES.folderOf(kind, "")}`);
    }
  });
  test.each([...WRITTEN])(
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
  test("the legal page names all that a reader's choices keep", async () => {
    await open(at("en"));
    press(all("#lights")[0], WORDS.en.lights.night);
    pressLanguage("fr");
    const kept = Object.keys(localStorage);
    expect(kept).toHaveLength(2);
    await open(`${HOME}legal/`);
    const named = all("#privacy-of-this-site code").map((name) => name.textContent);
    expect(named.toSorted()).toEqual([...kept, "localStorage"].toSorted());
  });
  test("every link inside a page leads to a place that is there", async () => {
    for (const from of ["en/", "fr/", "docs/", "docs/architecture/", "legal/"]) {
      await open(`${HOME}${from}`);
      const inside = all('a[href^="#"]').map((link) => link.getAttribute("href") ?? "");
      expect(inside.length).toBeGreaterThan(0);
      for (const to of inside)
        expect([from, to, document.getElementById(to.slice(1)) !== null]).toEqual([from, to, true]);
    }
  });
  test("the guide is one press away from the lines to install", async () => {
    await open(at("fr"));
    expect(all("a.guide").map((link) => link.getAttribute("href"))).toEqual(["/ligamen/docs/"]);
  });
  test("the foot names the sections for what they are there: of this page, or of the home page", async () => {
    const { here, home } = WORDS.en.links;
    const first = () => all("#footer-links h3")[0]?.textContent;
    await open(at("en"));
    expect(first()).toBe(here);
    await open(`${HOME}docs/`);
    expect(first()).toBe(home);
  });
  test("a reader who chose French goes back to a home page that speaks it", async () => {
    STORE.keep("language", "fr");
    await open(`${HOME}docs/architecture/`);
    const [brand] = all("a.brand");
    const home = new URL(brand?.getAttribute("href") ?? "", location.href).href;
    expect(home).toBe(HOME);
    await open(home);
    expect(said()).toEqual(saidIn("fr"));
  });
});
