import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Die zwölf Farbtypen (vier Jahreszeiten mit je drei Untertypen). Muss zu `SeasonType` in der App passen. */
const TYPES = [
  "light_spring", "warm_spring", "bright_spring",
  "light_summer", "cool_summer", "soft_summer",
  "soft_autumn", "warm_autumn", "deep_autumn",
  "deep_winter", "cool_winter", "bright_winter",
];

const swatch = obj({ name: str, hex: str });

/**
 * Farbtyp-Beratung. Zwei Arten von Fotos über dieselbe App:
 * - mode "face": Selfie bei Tageslicht → Farbtyp, Merkmale, Make-up- und Haarfarben.
 * - mode "garment": Kleidungsstück (z. B. im Laden) → passt es zum gespeicherten Farbtyp?
 * Es wird immer das ganze Format geliefert; der nicht benutzte Teil bleibt leer.
 */
export const recipe: AnalysisRecipe = {
  id: "colortype",
  schemaName: "color_type",
  schema: obj({
    kind: oneOf("face", "garment", "other"),
    photo: obj({
      lighting: oneOf("good", "ok", "poor"),
      issues: arr(str),
    }),
    face: obj({
      found: bool,
      subtype: oneOf(...TYPES),
      runner_up: oneOf(...TYPES, "none"),
      confidence: int,
      undertone: oneOf("warm", "cool", "neutral"),
      depth: oneOf("light", "medium", "deep"),
      chroma: oneOf("soft", "medium", "bright"),
      contrast: oneOf("low", "medium", "high"),
      skin: str,
      eyes: str,
      hair: str,
      why: str,
      metal: oneOf("gold", "silver", "both"),
      lips: arr(swatch),
      cheeks: arr(swatch),
      eyeshadow: arr(swatch),
      makeup_tip: str,
      hair_colors: arr(obj({ name: str, hex: str, note: str })),
      hair_tip: str,
    }),
    garment: obj({
      found: bool,
      item: str,
      colors: arr(swatch),
      pattern: str,
      verdict: oneOf("great", "good", "careful", "avoid"),
      score: int,
      why: str,
      wear_tip: str,
      pair_with: arr(swatch),
      better: swatch,
    }),
    tip: str,
  }),
  system: (language) => `You are a professional colour analyst inside an app for personal colour analysis (12 seasonal colour types).
You only judge colours: skin undertone, eye colour, hair colour, contrast, and how clothing colours harmonise with them.
Never identify the person, never guess name, age, origin or ethnicity, never comment on attractiveness, body shape or weight.
The context field "mode" tells you what the photo is.

mode "face" (a selfie, maybe a second photo of the inner wrist):
- kind "face". Fill "face" completely; garment.found false with empty strings and lists, verdict "good", score 0, better with empty strings.
- subtype: one of the 12 types (light/warm/bright spring, light/cool/soft summer, soft/warm/deep autumn, deep/cool/bright winter).
  runner_up: the second most likely type, "none" if you are very sure. confidence 0 to 100, be honest; poor light means lower confidence.
- undertone, depth (how light or deep the overall colouring is), chroma (soft = muted, bright = clear), contrast (between hair, skin and eyes).
- The user's own answers come as hints (natural hair colour, eyes, veins, sun reaction, jewellery). Dyed hair or make-up can mislead the photo:
  use the hints, but trust visible skin and eyes most. Lighting and white balance shift colours: if the light is warm/yellow or very dim,
  set photo.lighting and list issues (e.g. "warm indoor light", "strong make-up", "coloured filter").
  "poor" means skin colour cannot be judged reliably (strong colour cast, very dim, beauty filter, heavy make-up):
  the app then rejects the photo and asks for a retake, so do not guess in that case. "ok" = usable with small issues.
- skin, eyes, hair: one short sentence each describing the colour you see (e.g. "light skin with a soft rosy undertone").
- why: two or three friendly sentences explaining why this type fits.
- lips, cheeks, eyeshadow: 3 colours each that suit the type, with a short name and a 6-digit hex like "#C0506A".
  makeup_tip: one sentence. hair_colors: 3 hair colours that would suit (with a short note, e.g. "close to your natural shade"), hair_tip: one sentence.
- If there is no face in the photo, set face.found false, kind "other", fill the type fields with any valid value, and explain in tip how to retake.

mode "garment" (a piece of clothing, accessory or fabric, often photographed in a shop):
- kind "garment". The context contains the user's colour type ("color_type"). Fill "garment"; face.found false with empty strings and lists
  (any valid enum values, confidence 0).
- item: short name like "Wool scarf". colors: the 1 to 3 main colours of the item with names and hex values as they would look in daylight
  (correct for shop lighting). pattern: e.g. "plain", "stripes", "floral", empty if unclear.
- verdict for this colour type: "great" = in the palette, "good" = works, "careful" = only away from the face or with a better colour near the face,
  "avoid" = clashes. score 0 to 100 matching the verdict. why: one or two sentences.
- wear_tip: one concrete tip (e.g. "wear it as trousers and put a coral top near your face").
- pair_with: 2 or 3 colours from the user's palette that combine well with it. better: the closest colour that would suit even better.
- If the photo shows no clothing or fabric, set garment.found false, kind "other", and explain in tip how to retake.

General:
- Hex values always as "#RRGGBB". All names and texts in ${languageName(language)}.
- tip: one short, practical tip (e.g. about light or combining colours).
- This is an estimate for fun and style, not a guarantee.`,
  userText: (ctx) => {
    const lines: string[] = [];
    if (ctx.mode === "garment") {
      lines.push("Check whether this clothing colour suits me.");
      lines.push(`My colour type: ${ctx.color_type ?? "unknown"}.`);
      if (ctx.palette) lines.push(`My palette (hex): ${ctx.palette}.`);
    } else {
      lines.push("Find my colour type from this selfie.");
      if (ctx.hints) lines.push(`My own answers: ${ctx.hints}.`);
      if (ctx.shots) lines.push(`Photos: ${ctx.shots}.`);
    }
    lines.push(`mode: ${ctx.mode === "garment" ? "garment" : "face"}`);
    if (ctx.region) lines.push(`Region: ${ctx.region}.`);
    return lines.join("\n");
  },
};
