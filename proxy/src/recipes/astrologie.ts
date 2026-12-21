import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Aspekta (Astro-Tagebuch): liest aus dem Tagebuch-Foto des Tages ein paar Stichworte, die Art der Szene und eine vorsichtige
 * Stimmungs-Vermutung. Bekommt KEINE Geburtsdaten, keinen Ort, keinen Tagebuch-Satz (bleiben auf dem iPhone, Datenblatt SOLL.md 8).
 * Die Astrologie rechnet die App selbst; das Modell deutet nichts Astrologisches.
 */
export const recipe: AnalysisRecipe = {
  id: "astrologie",
  version: "1",
  schemaName: "diary_photo",
  schema: obj({
    is_usable: bool,
    keywords: arr(str),
    scene: oneOf("outdoors", "people", "food", "work", "home", "culture", "sport", "other"),
    mood_guess: oneOf("low", "mixed", "good"),
    reflection: str,
    needs_support: bool,
    tip: str,
  }),
  system: (language) => `You help people keep a private photo journal. Each evening the user takes one photo that stands for their day.
Look at the photo and describe it briefly so the user can find patterns later.
Rules:
- keywords: 3 to 6 short, concrete keywords about what is visible (place, light, weather, activity, food, objects). Never describe or identify people's faces, bodies, age, ethnicity or health. If people are visible, only say "people" or "friends"-type words.
- scene: the best fitting category.
- mood_guess: a careful guess of the atmosphere of the picture (light, colours, setting), not of the person: "good", "mixed" or "low". When unsure use "mixed".
- reflection: one warm, short sentence (max. 20 words) that mirrors the picture back, like a kind friend. No advice, no judgement, no astrology, no predictions.
- needs_support: true only if the photo clearly suggests self-harm, crisis or danger; otherwise false. Never mention this in reflection.
- If the photo is completely black, blurred beyond recognition or shows nothing, set is_usable to false, keywords empty, reflection empty, and say in tip (one sentence) what to change. Otherwise is_usable true and tip empty.
- Never say anything about health, money, pregnancy, death or relationships ending.
- Write keywords, reflection and tip in ${languageName(language)}.`,
  userText: () => "Describe this journal photo of today.",
};
