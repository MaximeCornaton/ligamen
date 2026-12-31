import { describe, expect, test } from "bun:test";
import { join } from "node:path";
import { STEPS } from "../demo.ts";
import {
  INSTALL,
  KEPT_DAYS,
  LEFT,
  NEEDS,
  NOTE_PARTS,
  OFFER,
  PAUSE,
  PAUSED,
  RELOAD,
  REOPEN,
  takenOver,
  UNINSTALL,
} from "../program.ts";
import { WORDS } from "../text/words.ts";

const read = (path: string) => Bun.file(join(import.meta.dir, "../..", path)).text();

describe("the page shows what the program says, word for word", () => {
  test("a pause", async () => {
    expect(await read("lib/acts.sh")).toContain(`echo '${PAUSED}'`);
  });
  test.each([PAUSE, REOPEN])("the skill %s", async (skill) => {
    const name = skill.split(":")[1];
    expect(await read(`skills/${name}/SKILL.md`)).toContain(`\nname: ${name}\n`);
  });
  test("the days that a work waits", async () => {
    expect(await read("lib/store.sh")).toMatch(new RegExp(`^KEPT_DAYS=${KEPT_DAYS}$`, "m"));
  });
  test("the parts of a note", async () => {
    const pause = await read("skills/pause/SKILL.md");
    for (const part of NOTE_PARTS) expect(pause).toContain(part);
  });
  test("a work taken over", async () => {
    expect(await read("lib/acts.sh")).toContain(`printf '${takenOver("%s")}\\n'`);
  });
  test("an unfinished work", async () => {
    const hooks = await read("lib/hooks.sh");
    const goOn = /^GO_ON='(.*)'$/m.exec(await read("lib/basics.sh"))?.[1];
    expect(hooks).toContain(`said="${LEFT.replace("1.", "$left.")}"`);
    expect(hooks).toContain(`"systemMessage":"%s ${OFFER.replace(String(goOn), "%s")}"`);
  });
  test("its install", async () => {
    const readme = await read("README.md");
    for (const line of [...INSTALL, ...UNINSTALL]) expect(readme).toContain(line);
    expect(readme).toContain(`it needs version ${NEEDS} or later`);
    expect(readme).toContain(`type \`${RELOAD}\` in a conversation`);
  });
});

describe.each(Object.values(WORDS))("the words in $language", (words) => {
  test("the demo has a name for each of its steps", () => {
    expect(words.how.steps).toHaveLength(STEPS);
  });
  test("they hold no long dash", () => {
    expect(JSON.stringify(words)).not.toMatch(/[\u2013\u2014]/);
  });
});
