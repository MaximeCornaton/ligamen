// Draws the demo and gives it its clock. What happens is decided by demo.js.
import * as demo from "./demo.js";

const WORDS = {
  en: {
    ask: "Move the shop to the new checkout",
    steps: ["Read the old checkout", "Write the new one", "Move the cart", "Move the payments", "Run the tests", "Remove the old one"],
    stops: { limit: "Hit the usage limit", close: "Close the window", pause: "Pause it" },
    ends: { limit: "Usage limit reached", close: "The window is closed", pause: "paused, safe to close" },
    open: "Open a new conversation",
    go: "go on",
    finished: "All done. The work is no longer offered.",
    again: "Start again",
    note: "note.md",
  },
  fr: {
    ask: "Passe la boutique au nouveau paiement",
    steps: ["Lire l’ancien paiement", "Écrire le nouveau", "Migrer le panier", "Migrer les paiements", "Lancer les tests", "Retirer l’ancien"],
    stops: { limit: "Atteindre la limite d’usage", close: "Fermer la fenêtre", pause: "La mettre en pause" },
    ends: { limit: "Limite d’usage atteinte", close: "La fenêtre est fermée", pause: "paused, safe to close" },
    open: "Ouvrir une nouvelle conversation",
    go: "continue",
    finished: "Tout est fait. Le travail n’est plus proposé.",
    again: "Recommencer",
    note: "note.md",
  },
};
const BEAT_MS = 1900;

function el(tag, name, ...inside) {
  const made = document.createElement(tag);
  if (name) made.className = name;
  made.append(...inside);
  return made;
}

export function showDemo(root) {
  const [tabs, talk, acts, store] = ["tabs", "talk", "acts", "store"].map((id) => root.querySelector(`#${id}`));
  let words = WORDS.en;
  let talks = demo.begin();

  const become = (next) => {
    if (next === talks) return;
    talks = next;
    draw();
  };

  const act = (label, change, main) => {
    const button = el("button", main ? "button main" : "button", label);
    button.type = "button";
    button.onclick = () => {
      become(change(talks));
      acts.querySelector("button").focus({ preventScroll: true });
    };
    return button;
  };

  const actsOf = (state) => {
    if (state === "working") return Object.entries(words.stops).map(([how, label]) => act(label, (now) => demo.stop(now, how)));
    if (state === "told") return [act(words.go, demo.take, true)];
    if (state === "finished") return [act(words.again, demo.begin, true)];
    return [act(words.open, demo.open, true)];
  };

  const opening = (last) => {
    if (talks.length === 1) return [el("p", "asked", `> ${words.ask}`)];
    const told = "Ligamen: work left in this project by earlier conversations: 1. Say: go on, or say that it is finished.";
    const taken = [el("p", "asked", `> ${words.go}`), el("p", "", `taken over: ${talks.at(-2).id}`)];
    return [el("p", "ligamen", told), ...(last.state === "told" ? [] : taken)];
  };

  const plan = (last) => {
    const made = demo.done(talks);
    return el("ul", "", ...words.steps.map((name, step) => {
      const by = made[step]?.by;
      if (!by) return el("li", "", `${step === made.length && last.state === "working" ? "●" : "○"} ${name}`);
      return el("li", "done", `✓ ${name}`, el("span", by === last.id ? "by me" : "by", by));
    }));
  };

  const folder = ({ id, note, inside }, held) => {
    const made = el("div", held ? "folder" : "folder left", `${id}/`);
    if (note) made.append(el("div", "", words.note));
    if (inside) made.append(folder(inside, false));
    return made;
  };

  let drawnFolders = "";
  function drawFolders(last) {
    const all = demo.folders(talks);
    const drawn = JSON.stringify([all, last.state === "told"]);
    if (drawn === drawnFolders) return;
    drawnFolders = drawn;
    store.replaceChildren(...all.map((one) => folder(one, one.id === last.id && !(last.state in demo.STOPS))));
  }

  function draw() {
    const last = demo.current(talks);
    tabs.replaceChildren(...talks.map(({ id, state }) => el("span", `tab ${state}`, el("i", "dot"), id)));
    const lines = opening(last);
    if (last.state !== "told") lines.push(plan(last));
    if (last.state in demo.STOPS) lines.push(el("p", "end", words.ends[last.state]));
    if (last.state === "finished") lines.push(el("p", "asked", words.finished));
    talk.replaceChildren(...lines);
    acts.replaceChildren(...actsOf(last.state));
    drawFolders(last);
  }

  // It works only while someone can see it.
  let clock;
  new IntersectionObserver(([seen]) => {
    clearInterval(clock);
    if (seen.isIntersecting) clock = setInterval(() => become(demo.work(talks)), BEAT_MS);
  }).observe(root);

  return (language) => {
    words = WORDS[language];
    draw();
  };
}
