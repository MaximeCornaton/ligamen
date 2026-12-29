/**
 * What the real Ligamen says for the film (film.ts): bin/ligamen run as Claude Code and its skill run it, in a home made
 * for this and removed after. The adapter between the film and the program: of the environment only PATH is passed, so
 * nothing of who runs it, neither its ~/.ligamen nor its conversation, is read or written.
 */
import { mkdirSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { takenOver } from "../program.ts";

const PROGRAM = join(import.meta.dir, "../../bin/ligamen");

/** A command as the agent runs it, and what it prints. */
export interface Ran {
  command: string;
  output: string;
}

export interface Said {
  /** What the person reads when the new conversation opens: not what only its agent is told. */
  offer: string;
  /** The look at the work before it is taken over, then the take. */
  read: Ran;
  take: Ran;
}

/** Reads what a run of the program printed: nothing when it is not what was expected. */
type Reading<T> = (printed: string) => T | undefined;

const silence: Reading<string> = (printed) => (printed === "" ? printed : undefined);

/** The message for the person, of what a hook prints at the start of a conversation. */
const messageOf: Reading<string> = (printed) => {
  try {
    const said: unknown = JSON.parse(printed);
    if (typeof said === "object" && said && "systemMessage" in said)
      return typeof said.systemMessage === "string" ? said.systemMessage : undefined;
  } catch {
    return undefined;
  }
  return undefined;
};

/**
 * The work of conversation `first`, cut in the middle of a turn by its window being closed, then taken over by `next`,
 * which opens in the same project.
 */
export function saidBy(first: string, next: string, ask: string, go: string): Said {
  const home = mkdtempSync(join(tmpdir(), "ligamen-film-"));
  try {
    const project = join(home, "project");
    mkdirSync(project);
    /** A hook exits 0 even when it fails: what it printed tells, and what it said on its error output. */
    const run = <T>(id: string, args: readonly string[], read: Reading<T>, input: object = {}) => {
      const { exitCode, stdout, stderr } = Bun.spawnSync([PROGRAM, ...args], {
        cwd: project,
        env: { HOME: home, PATH: process.env.PATH ?? "", CLAUDE_CODE_SESSION_ID: id },
        stdin: Buffer.from(JSON.stringify(input)),
      });
      const printed = stdout.toString().trim();
      const error = stderr.toString().trim();
      const said = exitCode === 0 && !error ? read(printed) : undefined;
      if (said === undefined)
        throw new Error(`ligamen ${args.join(" ")} (exit ${exitCode}): ${error || printed}`);
      return said;
    };
    const hook = <T>(id: string, event: string, read: Reading<T>, input?: object) =>
      run(id, ["hook", "claude", event], read, input);
    const agent = (args: readonly string[], read: Reading<string>): Ran => ({
      command: `ligamen ${args.join(" ")}`,
      output: run(next, args, read),
    });

    // The first of a home that is new: told that Ligamen is on, which the film does not show.
    hook(first, "SessionStart", messageOf, { source: "startup" });
    hook(first, "UserPromptSubmit", silence, { prompt: ask });
    hook(first, "SessionEnd", silence);
    const offer = hook(next, "SessionStart", messageOf, { source: "startup" });
    hook(next, "UserPromptSubmit", silence, { prompt: go });
    return {
      offer,
      read: agent(["read", first], (printed) =>
        printed.startsWith("state: ") ? printed : undefined,
      ),
      take: agent(["take", first], (printed) =>
        printed === takenOver(first) ? printed : undefined,
      ),
    };
  } finally {
    rmSync(home, { recursive: true, force: true });
  }
}
