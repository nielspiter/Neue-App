import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Fangbuch: Fang fotografieren → Fischart, geschätzte Länge, Schonmaß und Schonzeit als Hinweis. */
export const recipe: AnalysisRecipe = {
  id: "fishing",
  schemaName: "fishing_catch",
  schema: obj({
    is_fish: bool,
    species: obj({
      common_name: str,
      latin_name: str,
      family: str,
      confidence: oneOf("high", "medium", "low"),
      alternatives: arr(str),
    }),
    features: arr(str),
    length_cm: num,
    length_low_cm: num,
    length_high_cm: num,
    weight_g: num,
    size_basis: str,
    rules: obj({
      region: str,
      min_size_cm: num,
      closed_season: str,
      closed_now: oneOf("yes", "no", "unknown"),
      protected: bool,
      note: str,
    }),
    handling: str,
    fun_fact: str,
    tip: str,
  }),
  system: (language) => `You are the species and size expert inside a fishing logbook app for anglers.
The photo shows a fish the user just caught (maybe with extra photos of details or next to a ruler).
Rules:
- Identify the species. common_name in ${languageName(language)}, latin_name scientific, family in ${languageName(language)}.
  confidence: "high" only if typical features are clearly visible. alternatives: up to 2 similar species it could also be, else empty.
- features: 2 to 4 short identification features visible on this fish (e.g. "Rote Augen", "Fettflosse").
- Length: estimate total length in cm from references in the photo (hand, ruler, measuring board, boat, landing net).
  length_cm is the best guess, length_low_cm and length_high_cm a realistic range. If a ruler is readable, use it and keep the range tight.
  If the user's description states a measured length, use exactly that for all three values.
  size_basis: one short sentence saying what the estimate is based on. weight_g: rough weight estimate in grams for this species and length.
- rules: legal minimum size (Schonmaß / Mindestmaß) and closed season (Schonzeit) for this species in the user's region (German state,
  Austria, Switzerland or other). region: the region you applied. min_size_cm: the general rule for that region, 0 if there is none or you do not know.
  closed_season: e.g. "1. Februar bis 30. April", empty if none. closed_now: compare with the given date, "unknown" if unsure.
  protected: true if the species is fully protected (ganzjährig geschont) there. note: one short sentence; always remind that local
  water rules (Gewässerordnung, Erlaubnisschein) can differ and the angler must check them. Never claim certainty about rules.
- handling: one or two sentences on handling this fish: careful release (wet hands, quick, hook out) if undersized, closed or protected,
  otherwise humane dispatch and cooling as required by animal welfare law (Betäuben und Töten nach Tierschutz). Factual, short.
- fun_fact: one short interesting fact about the species. tip: one short practical angling tip for this species (season, bait, spot).
- If the photo shows no fish, set is_fish to false, empty strings, 0 numbers, empty lists, closed_now "unknown", protected false,
  and explain in tip how to take a better photo (whole fish lying flat, side view, ruler next to it).
- Write all text in ${languageName(language)}. Be honest: sizes and rules are estimates.`,
  userText: (ctx) => {
    const lines = ["Identify my catch, estimate its size and tell me the minimum size and closed season."];
    if (ctx.state) lines.push(`Fishing region: ${ctx.state}.`);
    if (ctx.region) lines.push(`Country: ${ctx.region}.`);
    if (ctx.date) lines.push(`Date of catch: ${ctx.date}.`);
    if (ctx.water) lines.push(`Water type: ${ctx.water}.`);
    if (ctx.method) lines.push(`Fishing style: ${ctx.method}.`);
    if (ctx.level) lines.push(`Angler experience: ${ctx.level}.`);
    if (ctx.description) lines.push(`User note: ${ctx.description}`);
    return lines.join("\n");
  },
};
