// The rules of the demo, and what the site says of the program. Run by node, which the plugin does not need.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import * as demo from "../site/demo.js";
import { fr } from "../site/fr.js";

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), "utf8");
const page = read("site/index.html");

const times = (count, act, start) => Array.from({ length: count }).reduce(act, start);

test("work goes on from the step where each conversation stopped, until it is finished", () => {
  let talks = times(2, demo.work, demo.begin());
  for (const how of Object.keys(demo.STOPS)) {
    talks = demo.stop(talks, how);
    assert.equal(demo.work(talks), talks, "a stopped one does nothing more");
    talks = demo.open(talks);
    assert.equal(demo.work(talks), talks, "one that is only told does nothing yet");
    talks = demo.work(demo.take(talks));
  }
  talks = times(demo.STEPS, demo.work, talks);
  assert.deepEqual(demo.done(talks).map(({ step }) => step), [...Array(demo.STEPS).keys()]);
  assert.equal(demo.current(talks).state, "finished");
  assert.equal(new Set(talks.map(({ id }) => id)).size, talks.length);
});

test("to take over moves the folder into that of the taker, and only then", () => {
  const paused = demo.stop(demo.begin(), "pause");
  const told = demo.open(paused);
  const [old, mine] = told.map(({ id }) => id);
  const left = { id: old, note: true, inside: null };
  assert.deepEqual(demo.folders(paused), [left]);
  assert.deepEqual(demo.folders(told), [left, { id: mine, note: false, inside: null }]);
  assert.deepEqual(demo.folders(demo.take(told)), [{ id: mine, note: false, inside: left }]);
});

test("the site speaks as the program does", () => {
  const rules = read("lib/conversation.sh");
  for (const words of Object.values(demo.STOPS)) assert.ok(rules.includes(words), words);
  const view = read("site/demo-view.js");
  const hook = read("lib/hooks.sh");
  assert.ok(view.includes("work left in this project by earlier conversations: 1. Say: go on, or say that it is finished."));
  assert.ok(hook.includes("work left in this project by earlier conversations: $left.") && hook.includes("Say: go on, or say that it is finished."));
  for (const line of page.match(/<pre id="commands">([^<]*)/)[1].split("\n")) assert.ok(read("README.md").includes(`    ${line}\n`), line);
});

test("each text of the page is said in French, and nothing more", () => {
  const named = [...page.matchAll(/data-text="(\w+)"/g)].map(([, name]) => name);
  assert.deepEqual([...named].sort(), Object.keys(fr).sort());
});
