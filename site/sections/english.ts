/** Marks what a program prints, which is English in every language of the page, for who reads it aloud. */
export function english<Printed extends HTMLElement>(printed: Printed): Printed {
  printed.lang = "en";
  return printed;
}
