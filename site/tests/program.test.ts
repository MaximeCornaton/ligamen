import { describe, expect, test } from "bun:test";
import { join } from "node:path";
import { STEPS } from "../demo.ts";
import {
  INSTALL,
  LEFT,
  NOTE_PARTS,
  OFFER,
  PAUSE,
  PAUSED,
  takenOver,
  UNINSTALL,
} from "../program.ts";
import { WORDS } from "../text/words.ts";

const read = (path: string) => Bun.file(join(import.meta.dir, "../..", path)).text();

describe("the page shows what the program says, word for word", () => {
  test("a pause", async () => {
    expect(await read("lib/acts.sh")).toContain(`echo '${PAUSED}'`);
    expect(
      await Bun.file(
        join(import.meta.dir, `../../skills/${PAUSE.split(":")[1]}/SKILL.md`),
      ).exists(),
    ).toBe(true);
  });
  test("the parts of a note", async () => {
    const pause = await read("skills/pause/SKILL.md");
    for (const part of NOTE_PARTS) expect(pause).toContain(part);
  });
  test("a work taken over", async () => {
    expect(await read("lib/acts.sh")).toContain(`printf '${takenOver("%s")}\\n'`);
  });
  test("a work left", async () => {
    const hooks = await read("lib/hooks.sh");
    expect(hooks).toContain(`said="${LEFT.replace("1.", "$left.")}"`);
    expect(hooks).toContain(`"systemMessage":"%s ${OFFER}"`);
  });
  test("its install", async () => {
    const readme = await read("README.md");
    for (const line of [...INSTALL, UNINSTALL]) expect(readme).toContain(line);
  });
});

test("a crawler, which runs nothing, reads the English title and description", async () => {
  const page = await read("site/index.html");
  expect(page).toContain(`<title>${WORDS.en.meta.title}</title>`);
  expect(page).toContain(`<meta name="description" content="${WORDS.en.meta.description}">`);
});

describe.each(Object.values(WORDS))("the words in $language", (words) => {
  test("a work waits as long as the program keeps it", async () => {
    const days = /^KEPT_DAYS=(\d+)$/m.exec(await read("lib/store.sh"))?.[1];
    expect(words.install.facts.flat().join(" ")).toMatch(new RegExp(`\\b${days}\\b`));
  });
  test("the demo has a name for each of its steps", () => {
    expect(words.how.steps).toHaveLength(STEPS);
  });
  test("they hold no long dash", () => {
    expect(JSON.stringify(words)).not.toMatch(/[\u2013\u2014]/);
  });
});
