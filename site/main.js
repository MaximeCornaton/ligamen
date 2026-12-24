import { showDemo } from "./demo-view.js";
import { fr } from "./fr.js";

const root = document.documentElement;
const texts = [...document.querySelectorAll("[data-text]")];
const english = Object.fromEntries(texts.map((one) => [one.dataset.text, one.innerHTML]));
const PAGES = { en: english, fr };
const COPIED = { en: "Copied", fr: "Copié" };
const COPIED_MS = 1600;

// A browser that keeps nothing still shows the page.
function kept(name) {
  try {
    return localStorage.getItem(name);
  } catch {
    return null;
  }
}
function keep(name, value) {
  try {
    localStorage.setItem(name, value);
  } catch {}
}

/** A row of buttons of which one is pressed, kept for the next visit. */
function choice(id, first, use) {
  const buttons = [...document.querySelectorAll(`#${id} button`)];
  const choose = (value) => {
    for (const button of buttons) button.setAttribute("aria-pressed", String(button.value === value));
    use(value);
  };
  for (const button of buttons) {
    button.onclick = () => {
      keep(id, button.value);
      choose(button.value);
    };
  }
  const before = kept(id);
  choose(buttons.some(({ value }) => value === before) ? before : first);
}

const speakDemo = showDemo(document.querySelector("#demo"));

choice("lights", "", (light) => {
  root.dataset.light = light;
});
choice("languages", navigator.language.startsWith("fr") ? "fr" : "en", (language) => {
  root.lang = language;
  for (const one of texts) one.innerHTML = PAGES[language][one.dataset.text];
  speakDemo(language);
});

const copy = document.querySelector("#copy");
copy.onclick = async () => {
  await navigator.clipboard.writeText(document.querySelector("#commands").textContent);
  copy.textContent = COPIED[root.lang];
  setTimeout(() => {
    copy.textContent = PAGES[root.lang].copy;
  }, COPIED_MS);
};
