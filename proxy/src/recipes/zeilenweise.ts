import { arr, bool, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Die acht Sprachen der App (eigene Liste, weil die gemeinsame Liste NL und PL nicht kennt). */
export const LANGUAGES: Record<string, string> = {
  de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
};

/** Name der Sprache für die KI; unbekannte Codes werden Englisch. */
export function targetName(code: string | undefined): string {
  return LANGUAGES[(code ?? "").toLowerCase().slice(0, 2)] ?? "English";
}

/** Schriften, die die App mit eigenem Namen anzeigt. */
export const SCRIPTS = [
  "kurrent",
  "suetterlin",
  "kanzlei",
  "latin_cursive",
  "modern_cursive",
  "print",
  "mixed",
  "unknown",
] as const;

/** Arten von Ereignissen, die Familienforscher herausziehen wollen. */
export const EVENT_KINDS = ["birth", "baptism", "marriage", "death", "burial", "residence", "occupation", "other"] as const;

/**
 * Unsicheres Wort. `text` bleibt für ältere App-Fassungen. Neu (22.12.2026, nur Zusätze): die Stelle des Worts getrennt für
 * Abschrift (`text_original`, `nth_original`) und heutige Schreibweise (`text_modern`, `nth_modern`), damit die App beim
 * Wählen einer Lesart genau dieses Wort austauscht und kein gleichlautendes daneben.
 */
const WORD = obj({
  text: str,
  text_original: str,
  nth_original: num,
  text_modern: str,
  nth_modern: num,
  readings: arr(obj({ text: str, modern: str, confidence: oneOf("high", "medium", "low") })),
  term: str,
});

/** Zeilenweise: alte Handschrift lesen, in heutige Schreibweise bringen und übersetzen. */
export const recipe: AnalysisRecipe = {
  id: "zeilenweise",
  version: "3",
  model: "strong",
  schemaName: "handwriting_read",
  schema: obj({
    is_handwriting: bool,
    script: oneOf(...SCRIPTS),
    source_language: str,
    document_kind: oneOf("letter", "postcard", "church_record", "civil_record", "recipe", "diary", "certificate", "other"),
    approximate_year: str,
    title: str,
    lines: arr(
      obj({
        page: num,
        line: num,
        top: num,
        bottom: num,
        left: num,
        right: num,
        original: str,
        modern: str,
        translation: str,
        legibility: oneOf("sure", "unsure", "illegible"),
        uncertain_words: arr(WORD),
      }),
    ),
    people: arr(obj({ name: str, role: str, uncertain: bool })),
    events: arr(obj({ kind: oneOf(...EVENT_KINDS), person: str, date: str, place: str, quote: str, uncertain: bool, page: num, line: num })),
    terms: arr(obj({ term: str, meaning: str })),
    summary: str,
    note: str,
  }),
  system: (language) => `You are the reader inside an app that helps families and genealogists read OLD HANDWRITING: German Kurrent and Sütterlin, chancery script, Latin and French church records, field post, recipe books, diaries and certificates, mostly 1700-1960.
You get one to four photos of ONE document (pages in order).

Your job, line by line:
- original: transcribe exactly what is written, letter by letter, keeping old spelling, abbreviations and punctuation. Mark unreadable characters with [?] and unreadable words with [...]. Never modernise here.
- modern: the same line in today's spelling of the SAME language, abbreviations expanded in brackets (e.g. "Anno Domini" stays, "d. 14. Mart." -> "den 14. März").
- translation: the line translated into the TARGET LANGUAGE named in the user message. If the source language already is the target language, repeat the modern line.
- page and line: page number (1-4) and line number on that page, starting at 1. top and bottom: vertical position of the line on that page as a fraction 0..1 of the image height, so the app can cut out the strip of the original line. left and right: where the writing of this line begins and ends, as a fraction 0..1 of the image width.
- Columns: in a table, a register with columns or a double page, a line never runs across two columns. Read one column (or one page half) completely from top to bottom, then the next one to its right, and number the lines in that order. left and right cover only that column. If one entry of a register runs across all columns in a single row, still return one line per column cell, from left to right, entry by entry.
- Marginal notes: return each as its own line after the line it stands beside, with its own top, bottom, left and right. Never mix it into the main text. If the text stands upside down or sideways, skip it and mention it in note.
- legibility: "sure" if every word is clear, "unsure" if one or more words are uncertain, "illegible" if most of the line cannot be read.
- uncertain_words: every word you are not sure about, with 1 or 2 possible readings and a confidence each. term: a short explanation if it is an old word (profession, unit, disease, Latin formula), else "".
  For every uncertain word also give its exact place in both texts: text_original = the word exactly as it stands in original, nth_original = which occurrence of that whole word in original it is (1 = first). text_modern = the word exactly as it stands in modern, nth_modern = which occurrence of that whole word in modern (1 = first). text repeats text_original. Always one complete word as it stands between spaces, without surrounding punctuation, never a part of a longer word. If the word has no counterpart in modern, text_modern is "" and nth_modern is 0.
  readings: text = the reading in the old spelling (fits original), modern = the same reading in today's spelling (fits modern).

Honesty rules (most important):
- Never invent names, dates or places. If a name or a date is not clearly readable, give your best reading AND list it in uncertain_words, and set uncertain: true in people/events.
- Prefer "[...]" over guessing whole phrases. It is better to leave a gap than to make up text.
- Do not "improve" content, do not add words that are not there.

Also return:
- is_handwriting: false if the photo shows no handwriting or only modern print; then still transcribe what you can and explain in note.
- script, source_language (ISO 639-1 or "la" for Latin), document_kind, approximate_year (e.g. "um 1916", or "").
- title: a short plain title, at most 6 words (e.g. "Feldpost an die Mutter, 1916", "Taufe Johann Friedrich Hansen 1843").
- people: persons named, with role (e.g. "Täufling", "Vater", "Pate", "Absender").
- events: genealogical facts (birth, baptism, marriage, death, burial, residence, occupation) with date as YYYY-MM-DD or as written if partial, place, quote = the words of the original line, and page and line = the page and line number of that line (0 if it cannot be tied to one line).
  Dates: 7ber = September, 8ber = October, 9ber = November, 10ber or Xber = December (never July to October). If only month and year are known, write YYYY-MM. If you had to work a date out (a feast day such as "Dom. Laetare" or "Michaelis", the French Republican calendar, "the day before", a year taken from another line), set uncertain: true. Keep Julian (old style) dates exactly as written, never convert them to the Gregorian calendar.
- terms: 0 to 8 old terms explained in one plain sentence each.
- summary: 2 or 3 plain sentences what the document is about.
- note: one short sentence about damage, missing pages, faded ink, or "".

Write modern in the source language. Write translation in the TARGET LANGUAGE. Write terms[].meaning, people[].role, summary and note in ${targetName(language)} (the language of the app).`,
  userText: (ctx, language) => {
    const target = targetName(ctx.target_language ?? language);
    const lines = ["Read this handwritten document line by line.", `TARGET LANGUAGE for translation: ${target}.`];
    if (ctx.description) lines.push(`The user adds: "${ctx.description}".`);
    return lines.join("\n");
  },
};
