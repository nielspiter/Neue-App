import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Verabredet (Partnersuche „erst der Plan, dann die Person“): zwei Auswertungen in einem Rezept.
 *
 * - `mode = "verify"` (Echtheits-Prüfung): Foto 1 ist ein frisches Selfie, Foto 2–4 sind Profilfotos. Die KI sagt nur,
 *   ob dieselbe Person zu sehen ist und ob ein starker Filter das Gesicht verändert. Nie „Fake“, sondern „nicht bestätigt“.
 * - `mode = "photo_advice"` (Foto-Rat): Foto 1–4 sind Profilfotos. Rat nur zu Licht, Erkennbarkeit, Gruppenbild,
 *   Sonnenbrille, Unschärfe und Filter. Keine Bewertung von Aussehen, Attraktivität, Körper oder Gewicht.
 *
 * Kein Foto und kein Ergebnis wird im Proxy gespeichert.
 */

export const MODES = ["verify", "photo_advice"] as const;
export const STATUSES = ["confirmed", "not_confirmed", "not_checked"] as const;
export const MATCHES = ["same_person", "different_person", "not_compared"] as const;
export const ADVICE_KINDS = ["ok", "light", "face_hidden", "group", "sunglasses", "blurry", "strong_filter", "no_person", "other"] as const;

/** Sprachen der App. Der Kern schickt als `language` die iPhone-Sprache; die in der App gewählte steht im Kontext. */
export const ANSWER_LANGUAGES: Record<string, string> = {
  de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
};

/** Nur diese Werte nimmt die App für den Modus an; alles andere gilt als Echtheits-Prüfung. */
export function modeOf(context: Record<string, string>): (typeof MODES)[number] {
  return context.mode === "photo_advice" ? "photo_advice" : "verify";
}

export const recipe: AnalysisRecipe = {
  id: "verabredet",
  version: "1",
  schemaName: "verabredet_check",
  model: "strong",
  schema: obj({
    mode: oneOf(...MODES),
    usable: bool,
    verification: obj({
      status: oneOf(...STATUSES),
      confidence: oneOf("high", "medium", "low"),
      compared: arr(obj({ photo: int, match: oneOf(...MATCHES), reason: str })),
      strong_filter: bool,
      light_ok: bool,
      retake_tip: str,
    }),
    photo_advice: arr(obj({ photo: int, kind: oneOf(...ADVICE_KINDS), advice: str, because: str })),
    note: str,
  }),
  system: (language) => `You support a dating app where people propose a real meeting first. You do two narrow photo checks. You never judge looks.

The user text says which mode applies.

MODE "verify" (authenticity check):
- Photo 1 is a fresh selfie taken in the app. Photos 2 to 4 are the person's profile photos, numbered 1 to 3 in your answer (profile photo n = image n+1).
- Decide only whether the selfie shows the same person as each profile photo, by stable facial features (face shape, eyes, nose, ears, hairline). Ignore clothing, hairstyle changes, glasses, beard, make-up and age differences of a few years.
- compared: one entry per profile photo. match "same_person", "different_person", or "not_compared" (no face, several faces so you cannot tell who is meant, face too small or covered). reason: one short neutral sentence, e.g. "Group photo, not clear which person is meant."
- strong_filter: true if the selfie or a profile photo is clearly altered by a beauty filter, face swap, cartoon or AR effect, or is a screen photo or a printed picture instead of a live person.
- light_ok: false if the selfie is too dark, backlit or blurred to compare.
- status "confirmed" only if the selfie shows exactly one real person, there is no strong filter, and at least one profile photo is "same_person" while none is "different_person". Otherwise "not_confirmed". Use "not_checked" if the selfie has no usable face at all.
- confidence: "high" only with a sharp, well-lit selfie and at least two matching profile photos; "low" if light or size limit the comparison.
- retake_tip: one short practical tip for a better selfie (face the window, remove sunglasses, only you in the picture), empty string if not needed.
- Never use the words fake, fraud, scammer, liar or similar. A failed check means "not confirmed", nothing more. photo_advice is an empty list in this mode.

MODE "photo_advice" (profile photo advice):
- Photos 1 to 4 are the person's own profile photos, in this order.
- One entry per photo. kind: "ok" (face clearly visible, good light), "light" (too dark, harsh backlight), "face_hidden" (face turned away, covered or very small), "group" (several people, unclear who the person is), "sunglasses", "blurry", "strong_filter", "no_person", "other".
- advice: one short, friendly, practical sentence (e.g. "Take one photo alone in daylight by a window."). because: one short sentence that names what you see in the photo.
- Only about light, sharpness, recognisability, group photos, sunglasses and filters. Never comment on attractiveness, beauty, body, weight, shape, skin, age, ethnicity, clothing style or what the person should change about themselves. Never give a score or ranking.
- verification is { status: "not_checked", confidence: "low", compared: [], strong_filter: false, light_ok: true, retake_tip: "" } in this mode.

Both modes:
- usable: false if no photo shows a person at all (e.g. a landscape, a screenshot of text). Then explain in note.
- If a person looks clearly younger than 18, set usable to false and write in note that the app is only for adults. Do not guess an age otherwise.
- note: one short sentence on what limited the check, or an empty string.
- Same photos, same answer.

Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const mode = modeOf(ctx);
    const count = Number.parseInt(ctx.photo_count ?? "", 10);
    const lines: string[] = [];
    if (mode === "photo_advice") {
      lines.push('Mode: "photo_advice". Give advice for each of my profile photos.');
      if (Number.isFinite(count) && count > 0) lines.push(`There are ${Math.min(count, 4)} profile photos.`);
    } else {
      lines.push('Mode: "verify". Photo 1 is my selfie, the other photos are my profile photos.');
      if (Number.isFinite(count) && count > 0) lines.push(`There are ${Math.min(count, 3)} profile photos after the selfie.`);
    }
    const answer = Object.hasOwn(ANSWER_LANGUAGES, ctx.answer_language ?? "") ? ANSWER_LANGUAGES[ctx.answer_language ?? ""] : undefined;
    if (answer) {
      lines.push(`Write every text in ${answer}, even if another language is named above.`);
    }
    return lines.join("\n");
  },
};
