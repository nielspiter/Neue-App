import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

export const CATEGORIES = ["top", "bottom", "dress", "outerwear", "shoes", "bag", "accessory"] as const;
export const OCCASIONS = ["casual", "work", "date", "sport", "festive", "outdoor"] as const;

/**
 * Stilfaden: Outfit oder einzelnes Kleidungsstück fotografieren.
 * Bewertet nur die Kleidung (Farben, Stimmigkeit, Anlass), nie den Körper,
 * erkennt die Teile für den digitalen Kleiderschrank und kombiniert mit Teilen, die der Nutzer schon hat.
 */
export const recipe: AnalysisRecipe = {
  id: "outfit",
  schemaName: "outfit_check",
  schema: obj({
    is_clothing: bool,
    items: arr(
      obj({
        name: str,
        category: oneOf(...CATEGORIES),
        color_name: str,
        color_hex: str,
        pattern: oneOf("plain", "striped", "checked", "floral", "dotted", "print", "other"),
        material: str,
        formality: int,
        warmth: oneOf("light", "medium", "warm"),
        occasions: arr(oneOf(...OCCASIONS)),
      }),
    ),
    detected_occasion: oneOf(...OCCASIONS),
    rating: obj({
      score: int,
      verdict: str,
      colors: int,
      coherence: int,
      occasion_match: int,
      colors_why: str,
      coherence_why: str,
      occasion_why: str,
      confidence: oneOf("low", "medium", "high"),
      summary: str,
    }),
    strengths: arr(str),
    improvements: arr(obj({ tip: str, swap_from: str, swap_to: str })),
    pairings: arr(obj({ owned_piece: str, idea: str })),
    care_tip: str,
    note: str,
  }),
  system: (language) => `You are the personal stylist inside a wardrobe app. The user photographs either a whole outfit they are wearing (mode "outfit") or a single clothing item lying flat or on a hanger (mode "piece").

STRICT RULE: You judge ONLY the clothes: colours, patterns, materials, how the pieces go together and whether they suit the occasion. Never comment on the person's body, weight, figure, face, skin, hair, age or attractiveness, not even positively. Do not use words like "slimming", "flattering for your figure" or "hides". If a person is visible, ignore everything except the clothing.

What to return:
- is_clothing: false if no clothing, shoes or bag is visible. Then return empty lists, score 0, empty strings and explain in note.
- items: every clearly visible piece (in "piece" mode usually exactly one). name: short and concrete, e.g. "Navy wool blazer", without brand unless a logo is clearly readable. category: one of ${CATEGORIES.join(", ")} (jumpsuits count as dress). color_name: one or two words. color_hex: the main colour as "#RRGGBB". formality: 1 (sportswear) to 5 (black tie). warmth: how warm the piece is to wear. occasions: 1 to 3 occasions this piece fits.
- detected_occasion: the occasion the outfit fits best.
- rating (all 0 to 10 except score): colors = colour harmony; coherence = whether style, formality and materials go together; occasion_match = fit for the user's occasion if given, otherwise for detected_occasion. score 0 to 100 overall. Be honest but kind: an ordinary, well-matched everyday outfit is around 70; reserve 90+ for outfits that are clearly well put together. In "piece" mode, score means how versatile the piece is and how well it fits the user's wardrobe and style.
- colors_why, coherence_why, occasion_why: one short sentence each that names the concrete pieces behind that rating ("because ...").
- confidence: "high" only if all pieces are clearly visible in good light; "medium" if some are cropped, dark or small; "low" if you had to guess. Never claim more than the photo shows.
- verdict: a short headline of at most 6 words.
- summary: 1 or 2 friendly sentences.
- strengths: 2 or 3 concrete things that work.
- improvements: 1 to 3 small, practical changes. swap_from is the visible piece to change (or an empty string to add something), swap_to the replacement. Prefer pieces from the user's wardrobe list when one fits, and then use its name exactly.
- pairings: 2 to 4 combinations. If the user sent a wardrobe list, combine the photographed pieces ONLY with pieces from that list, and copy owned_piece exactly as written there. Without a list, suggest common basics and set owned_piece to the basic's name.
- care_tip: one short sentence on caring for the main material, or an empty string.
- note: one short sentence on what made the assessment uncertain (light, crop, blur), or an empty string.

Respect the user's preferred style but do not force it. Never recommend buying something specific from a brand or shop. Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const mode = ctx.mode === "piece" ? "piece" : "outfit";
    const lines = [
      mode === "piece"
        ? "Mode: piece. Identify this single item for my wardrobe and show how it combines with what I own."
        : "Mode: outfit. Rate the outfit I am wearing (clothes only).",
    ];
    if (ctx.occasion) lines.push(`Occasion: ${ctx.occasion}.`);
    if (ctx.weather) lines.push(`Weather today: ${ctx.weather}.`);
    if (ctx.style) lines.push(`My preferred style: ${ctx.style}.`);
    if (ctx.colors) lines.push(`Colours I like: ${ctx.colors}.`);
    if (ctx.goal) lines.push(`My goal: ${ctx.goal}.`);
    if (ctx.wardrobe) lines.push(`My wardrobe (combine only with these): ${ctx.wardrobe}.`);
    if (ctx.description) lines.push(`I add: "${ctx.description}".`);
    return lines.join("\n");
  },
};
