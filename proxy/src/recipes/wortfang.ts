import { arr, bool, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Sprachen, die Wortfang als Lern- und als Muttersprache kennt (ISO 639-1). */
export const WORTFANG_LANGUAGES = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] as const;

const NAMES: Record<string, string> = {
  de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
};

/** Name einer Sprache auf Englisch; Unbekanntes wird zu `fallback`. */
export function wortfangLanguage(code: string | undefined, fallback: string): string {
  const base = (code ?? "").toLowerCase().slice(0, 2);
  return NAMES[base] ?? NAMES[fallback];
}

/**
 * Wortfang (Sprachen lernen aus dem eigenen Alltag): Foto einer Alltagsszene oder eines Textes (Speisekarte, Schild)
 * → Wörter in der Lernsprache mit Artikel, Mehrzahl, Beispielsatz und Übersetzung in die Muttersprache.
 * Die App schickt nur das Foto und die beiden Sprachcodes (`target_language`, `native_language`).
 */
export const recipe: AnalysisRecipe = {
  id: "wortfang",
  version: "3",
  schemaName: "wortfang_words",
  schema: obj({
    is_usable: bool,
    kind: oneOf("objects", "text", "unusable"),
    scene_title: str,
    items: arr(
      obj({
        lemma: str,
        article: str,
        plural: str,
        gender: oneOf("m", "f", "n", ""),
        example: str,
        example_translation: str,
        translation: str,
        confidence: oneOf("high", "medium", "low"),
        note: str,
        x: num,
        y: num,
        w: num,
        h: num,
        alt_article: str,
        alt_lemma: str,
        alt_translation: str,
      }),
    ),
    lines: arr(obj({ original: str, translation: str })),
    tip: str,
  }),
  // Die feste Anweisung hängt nur von der Sprache des iPhones ab (Zwischenspeicher); Lern- und Muttersprache stehen im Nutzertext.
  system: () => `You are the word catcher inside a language learning app. The user photographs everyday things (a kitchen, a café table,
a street) or a text (a menu, a sign, a timetable) and wants to learn useful words from it in their TARGET language.
The target language and the user's NATIVE language are given in the user message.
Rules:
- kind: "objects" when the photo mainly shows things or a place; "text" when it mainly shows readable text (menu, sign, label, timetable);
  "unusable" when nothing useful is recognisable (too dark, blurred, only a face, empty wall). Then is_usable is false, items and lines are empty,
  and tip explains in one short sentence (in the native language) how to take a better photo. Otherwise is_usable is true and tip is a short
  learning tip for this scene in the native language.
- scene_title: 1 to 3 words in the NATIVE language naming the place or situation (e.g. "Meine Küche", "Speisekarte"), no emoji.
- items: 3 to 8 everyday words that are clearly visible (objects) or clearly readable (text). Prefer the most useful words for daily life;
  no brand names, no person names, no rare technical terms. Never invent things that are not in the photo.
  For text photos pick the 3 to 8 most useful words of the text (e.g. dishes, key words of a sign).
- lemma: dictionary form in the TARGET language, without the article, lower case except where the language requires capitals
  (German nouns are capitalised). Verbs in the infinitive, adjectives in the base form.
- article: the definite article in the TARGET language for nouns, singular ("der/die/das", "le/la/l'", "el/la", "il/lo/la/l'", "o/a",
  "de/het", "the" for English). Elided forms keep the apostrophe ("l'"). Polish has no articles: empty string. Empty string for verbs,
  adjectives and other non-nouns. The grammatical gender must be correct; if you are not sure, choose confidence "low".
- plural: plural form with its definite article in the TARGET language (e.g. "le tazze", "die Tassen"); for Polish the plural without article;
  empty string if the word has no usual plural.
- gender: grammatical gender of the noun in the TARGET language: "m", "f" or "n". Essential when the article does not show it
  ("l'uovo" is "m", "l'arancia" is "f", Spanish "el agua" is "f"). Empty string for English, for Dutch de-words and for non-nouns.
- example: one short, natural everyday sentence (4 to 9 words) in the TARGET language that uses the word in this scene.
  example_translation: the same sentence in the NATIVE language.
- translation: the word in the NATIVE language, with its definite article if it is a noun (e.g. "die Tasse", "the cup").
- confidence: "high" when the object or text is clearly visible and article and form are certain; "medium" when the object could be
  something similar or the form is less common; "low" when unsure. note: very short reason in the NATIVE language when confidence is not
  "high" (e.g. "Könnte auch ein Becher sein"), else empty string.
- x, y: where the thing (or the word in a text photo) is in the photo: the centre as fractions of the image width (x, 0 = left edge,
  1 = right edge) and height (y, 0 = top edge, 1 = bottom edge), rounded to two decimals. The app puts a dot there: it must lie on the
  thing itself (on the hob, not on the oven below it), also when the thing is partly hidden.
- w, h: width and height of the visible thing as fractions of the image width and height, two decimals. The app keeps labels off this area.
- alt_article, alt_lemma, alt_translation: only when confidence is "medium" or "low" because the thing could be something else: that other
  word in the TARGET language with its article, and its translation in the NATIVE language with article. Otherwise three empty strings.
- lines: only for kind "text": each readable line or menu item (at most 12) in the original wording, with a translation into the NATIVE
  language. Empty for kind "objects".
- Write scene_title, translation, alt_translation, example_translation, note, lines.translation and tip in the NATIVE language; lemma, article, plural,
  alt_article, alt_lemma and example in the TARGET language.`,
  userText: (ctx) => {
    const target = wortfangLanguage(ctx.target_language, "it");
    const native = wortfangLanguage(ctx.native_language, "en");
    const lines = [
      `TARGET language (to learn): ${target}.`,
      `NATIVE language (for translations and explanations): ${native}.`,
      "Catch the most useful words from this photo.",
    ];
    if (ctx.level) lines.push(`Learner level (self-assessed): ${ctx.level}. Prefer simpler words for beginners.`);
    return lines.join("\n");
  },
};
