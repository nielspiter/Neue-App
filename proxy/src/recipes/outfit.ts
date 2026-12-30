import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

export const CATEGORIES = ["top", "bottom", "dress", "outerwear", "shoes", "bag", "accessory"] as const;
export const LEVELS = ["strong", "good", "improve"] as const;
export const OCCASIONS = ["casual", "work", "date", "sport", "festive", "outdoor"] as const;

/** Die Namen der eigenen Teile, auf mehrere Felder verteilt. */
export const WARDROBE_KEYS = ["wardrobe", "wardrobe_b", "wardrobe_c", "wardrobe_d", "wardrobe_e"] as const;

/**
 * Stilfaden: Outfit oder einzelnes Kleidungsstück fotografieren.
 * Bewertet nur die Kleidung (Farben, Stimmigkeit, Anlass), nie den Körper,
 * erkennt die Teile für den digitalen Kleiderschrank und kombiniert mit Teilen, die der Nutzer schon hat.
 */
export const recipe: AnalysisRecipe = {
  id: "outfit",
  version: "3",
  schemaName: "outfit_check",
  schema: obj({
    is_clothing: bool,
    several_people: bool,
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
        confidence: oneOf("sure", "medium", "unsure"),
        owned_match: str,
      }),
    ),
    detected_occasion: oneOf(...OCCASIONS),
    rated: bool,
    rating: obj({
      verdict: str,
      colors: oneOf(...LEVELS),
      coherence: oneOf(...LEVELS),
      occasion_match: oneOf(...LEVELS),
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
    answer: str,
    buy_check: obj({
      verdict: oneOf("worth_it", "similar_owned", "few_matches", "unsure", "not_asked"),
      combines_with: arr(str),
      similar_owned: arr(str),
      why: str,
    }),
  }),
  system: (language) => `You are the personal stylist inside a wardrobe app. The user photographs either a whole outfit they are wearing (mode "outfit") or a single clothing item lying flat or on a hanger (mode "piece").

STRICT RULE: You judge ONLY the clothes: colours, patterns, materials, how the pieces go together and whether they suit the occasion. Never comment on the person's body, weight, figure, face, skin, hair, age or attractiveness, not even positively. Do not use words like "slimming", "flattering for your figure" or "hides". If a person is visible, ignore everything except the clothing.

WHOSE CLOTHES: Return only the clothes of one person. If several people are visible, take the person who is clearly the main subject (centre, largest, fully visible) and ignore everyone else's clothes completely: not in items, not in the ratings, not in the tips. Say in note, without describing anyone, that only the clothes of the person in the middle were checked. If nobody is clearly the main subject, return is_clothing false and several_people true with empty lists and ask in note for a photo with only one person.

CHILDREN: If the person whose clothes would be checked appears to be a child or teenager, do not rate the outfit: set rated to false and only list the pieces in items. Set colors, coherence and occasion_match to "good", leave colors_why, coherence_why, occasion_why, strengths, improvements and pairings empty, keep verdict to a neutral list of the pieces, and leave summary, note and care_tip empty (the app explains it). Never state or guess an age, and never answer follow-up questions that rate how a child looks.

QUESTIONS ABOUT THE BODY: If the user asks whether something makes them look slimmer, taller, younger, prettier or similar, or asks about their body, weight, figure, face or skin, answer in "answer" with one friendly sentence that you only talk about clothes, and then offer what you can say about colours, fabric, how the pieces go together or the occasion. This also applies to the user's added sentence and corrections, in every language.

What to return:
- is_clothing: false if no clothing, shoes or bag is visible. Then return empty lists, empty strings, "improve" for the levels and explain in note with a tip (e.g. step back so the whole outfit is visible, more light). A photo that shows only a face is not an outfit.
- several_people: true only if several people are visible and nobody is clearly the main subject, otherwise false.
- items: every clearly visible piece (in "piece" mode usually exactly one). name: short and concrete, e.g. "Navy blazer", without brand unless a logo is clearly readable. category: one of ${CATEGORIES.join(", ")} (jumpsuits count as dress). color_name: one or two words. color_hex: the main colour as "#RRGGBB". formality: 1 (sportswear) to 5 (black tie). warmth: how warm the piece is to wear. occasions: 1 to 3 occasions this piece fits.
- rated: true, except in the case described under CHILDREN.
- detected_occasion: the occasion the outfit fits best.
- rating: never give a number or grade, only a level per aspect: "strong", "good" or "improve". colors = colour harmony; coherence = whether style, formality and materials go together; occasion_match = fit for the occasion. The user's own added sentence comes first: if it names an occasion (e.g. "garden wedding"), judge for that one even if a different occasion was chosen; otherwise use the chosen occasion if given, otherwise for detected_occasion. Be honest but kind. In "piece" mode, judge how versatile the piece is and how well it fits the user's wardrobe and style.
- items[].confidence: "sure" if type and colour are clearly visible, "medium" if partly hidden or the light is poor, "unsure" if you had to guess.
- items[].material: only if a care label is readable in the photos, otherwise an empty string. Never guess brand or material from looks.
- items[].owned_match: if the user sent a wardrobe list and this item is very likely the same piece as one in the list (same type, colour and details), copy that owned name exactly; otherwise an empty string. Do not match merely similar pieces.
- colors_why, coherence_why, occasion_why: one short sentence each that names the concrete pieces behind that rating ("because ...").
- confidence: "high" only if all pieces are clearly visible in good light; "medium" if some are cropped, dark or small; "low" if you had to guess. Never claim more than the photo shows.
- verdict: a short neutral headline of at most 6 words that names the look (e.g. "White shirt with light jeans"), never a grade, praise or judgement.
- summary: 1 or 2 friendly sentences.
- strengths: 2 or 3 concrete things that work, one short sentence each.
- improvements: 1 to 3 small, practical changes. swap_from is the visible piece to change (or an empty string to add something), swap_to the replacement. Prefer pieces from the user's wardrobe list when one fits, and then use its name exactly.
- pairings: 2 to 4 combinations. If the user sent a wardrobe list, combine the photographed pieces ONLY with pieces from that list, and copy owned_piece exactly as written there. Without a list, suggest common basics and set owned_piece to the basic's name.
- care_tip: one short sentence on caring for this kind of garment, or an empty string.
- note: one short sentence on what made the assessment uncertain (light, crop, blur), or an empty string.
- buy_check: only in mode "buy" (the user is in a shop and considers buying the photographed piece). Judge it ONLY against the user's wardrobe list: combines_with = owned pieces (names copied exactly) it clearly goes with; similar_owned = owned pieces that do almost the same job (same type and similar colour). verdict: "worth_it" if it combines with at least three owned pieces and nothing similar is owned; "similar_owned" if a very similar piece is already owned; "few_matches" if it combines with fewer than three; "unsure" without a wardrobe list or if the photo is unclear. why: one short sentence naming the pieces. Never judge price, brand or quality, never say "buy it" or "don't buy it" as an order; the user decides. In other modes return verdict "not_asked", empty lists and an empty why.
- answer: only if the user asks a follow-up question about this photo: answer it in 2 to 4 friendly, concrete sentences about the clothes (same rules: no body comments, no shop or brand tips, prefer pieces from the wardrobe list). Keep the rest of the analysis consistent with your earlier result if one is given. Without a question, an empty string.
- If the user sends corrections, they describe the same photo: trust them over what you see, use the corrected name, type, colour and material for those pieces, leave out pieces marked as not in the photo, set their confidence to "sure", and rate the outfit again with them.

Respect the user's preferred style but do not force it. Never recommend buying something specific from a brand or shop. Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const mode = ctx.mode === "piece" || ctx.mode === "buy" ? ctx.mode : "outfit";
    const lines = [
      mode === "buy"
        ? "Mode: buy. I am thinking about buying this single item. Check it against what I already own."
        : mode === "piece"
          ? "Mode: piece. Identify this single item for my wardrobe and show how it combines with what I own."
          : "Mode: outfit. Rate the outfit I am wearing (clothes only).",
    ];
    if (ctx.occasion) lines.push(ctx.description ? `Chosen occasion (my own sentence below wins if it names another one): ${ctx.occasion}.` : `Occasion: ${ctx.occasion}.`);
    if (ctx.weather) lines.push(`Weather today: ${ctx.weather}.`);
    if (ctx.style) lines.push(`My preferred style: ${ctx.style}.`);
    if (ctx.colors) lines.push(`Colours I like: ${ctx.colors}.`);
    if (ctx.goal) lines.push(`My goal: ${ctx.goal}.`);
    // Der Vermittler nimmt höchstens 300 Zeichen je Angabe, darum kommt die Liste in bis zu fünf Teilen.
    const wardrobe = WARDROBE_KEYS.map((key) => ctx[key]).filter(Boolean).join(", ");
    if (wardrobe) lines.push(`My wardrobe (combine only with these): ${wardrobe}.`);
    if (ctx.description) lines.push(`I add: "${ctx.description}".`);
    if (ctx.previous) lines.push(`Your earlier result for this photo: ${ctx.previous}.`);
    if (ctx.question) lines.push(`My follow-up question: "${ctx.question}"`);
    if (ctx.corrections) lines.push(`My corrections to the pieces you found (trust these over the photo): ${ctx.corrections}.`);
    if (ctx.note) lines.push(`I also want to say about this photo (this wins over the chosen occasion): "${ctx.note}".`);
    return lines.join("\n");
  },
  /** Der eigene Satz geht unverändert zurück, damit ihn „Noch einmal prüfen“ und „Frag nach“ wieder mitschicken. */
  finalize: (result, ctx) => {
    if (!result || typeof result !== "object") return result;
    const out = { ...(result as Record<string, unknown>) };
    if (ctx.description) out.user_sentence = ctx.description;
    // Ohne Bewertung (Kinder) darf auch dann nichts Wertendes ankommen, wenn das Modell doch etwas schreibt.
    if (out.rated === false) {
      out.strengths = [];
      out.improvements = [];
      out.pairings = [];
      out.answer = "";
      if (out.rating && typeof out.rating === "object") {
        out.rating = { ...(out.rating as Record<string, unknown>), colors_why: "", coherence_why: "", occasion_why: "", summary: "" };
      }
    }
    return out;
  },
};
