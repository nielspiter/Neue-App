import { arr, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Sprachen der App; der Kern kennt nur einen Teil davon beim Namen. */
const APP_LANGUAGES: Record<string, string> = {
  de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
};

/**
 * Vorfahrt (Führerschein-Theorie), Schild-Kamera: Foto eines Verkehrszeichens → Name, Bedeutung, was zu tun ist.
 * Die App ordnet die erkannte Zeichen-Nummer selbst ihren Übungsfragen zu (auf dem iPhone). Gespeichert wird nichts.
 */
export const recipe: AnalysisRecipe = {
  id: "fuehrerschein",
  schemaName: "traffic_sign",
  version: "2",
  schema: obj({
    found: oneOf("sign", "several", "none"),
    signs: arr(obj({
      number: str,
      name: str,
      category: oneOf("danger", "regulatory", "priority", "direction", "additional", "other"),
      meaning: str,
      what_to_do: str,
      certainty: oneOf("high", "medium", "low"),
    })),
    country_hint: oneOf("DE", "AT", "CH", "other", "unclear"),
    confidence: num,
    note: str,
  }),
  system: (language) => `You help a learner driver in Germany understand traffic signs. The photo shows one or more road signs (real street,
a book, a screen or a drawing).

Rules:
- found: "sign" for one clear sign, "several" if more (list each, main sign first, additional panels as their own entry with category "additional"),
  "none" if no traffic sign is visible (then signs is empty and note says so kindly).
- number: the official number of the German StVO sign catalogue (Anlage 1–3 StVO, e.g. "205" Vorfahrt gewähren, "206" Halt. Vorfahrt gewähren.,
  "274-30" speed limit 30, "1020-30" for an additional panel). Empty string if unsure. Never invent a number.
- name: the official German name (short), translated into the user's language in brackets if that is not German.
- meaning: one or two plain sentences, as a driving instructor would say it to a 17-year-old.
- what_to_do: one sentence: what the driver must do or must not do at this sign.
- certainty: "low" if the sign is partly hidden, blurry, faded or could be confused with a similar sign; then say which one in note.
- country_hint: where the sign design comes from, if it is visible (Austrian and Swiss signs differ in details).
- confidence: 0 to 1, overall.
- No legal advice beyond the meaning of the sign. Do not mention people, number plates or places in the photo.

Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Which traffic sign is this and what does it mean for a car driver (class B)?"];
    // In der App gewählte Sprache (kann von der iPhone-Sprache abweichen, die der Kern mitschickt).
    const wanted = APP_LANGUAGES[ctx.answer_language ?? ""];
    if (wanted) lines.push(`Write all text in ${wanted}, even if another language was named before.`);
    if (ctx.description) lines.push(`The learner adds: "${ctx.description}".`);
    return lines.join("\n");
  },
};
