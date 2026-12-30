import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Feste Artenliste; muss zu `FishSpecies` in Apps/Fangbuch/Sources/Fish.swift passen. */
const SPECIES_IDS = ["pike", "zander", "perch", "ruffe", "asp", "catfish", "eel", "burbot", "brown_trout", "rainbow_trout", "lake_trout", "sea_trout", "brook_trout", "char", "grayling", "huchen", "salmon", "whitefish", "carp", "crucian_carp", "prussian_carp", "tench", "bream", "white_bream", "roach", "rudd", "chub", "ide", "dace", "nase", "barbel", "vimba", "bleak", "gudgeon", "minnow", "bullhead", "bitterling", "sturgeon", "other"] as const;

const speciesId = oneOf(...SPECIES_IDS);

/**
 * Fangbuch: Fang fotografieren → Art, Verwechslungsarten und Länge (nur mit Bezugsgegenstand).
 * Schonmaß und Schonzeit liefert die KI bewusst NICHT: Die App nimmt sie aus einer geprüften Tabelle.
 */
export const recipe: AnalysisRecipe = {
  id: "fishing",
  version: "2",
  schemaName: "fishing_catch",
  schema: obj({
    is_fish: bool,
    species: obj({
      species_id: speciesId,
      common_name: str,
      latin_name: str,
      confidence: oneOf("high", "medium", "low"),
    }),
    alternatives: arr(obj({ species_id: speciesId, name: str, difference: str })),
    features: arr(str),
    has_reference: bool,
    length_cm: num,
    length_low_cm: num,
    length_high_cm: num,
    weight_g: num,
    size_basis: str,
    handling: str,
    fun_fact: str,
    tip: str,
    fish_ends: obj({ mouth_x: num, mouth_y: num, tail_x: num, tail_y: num }),
  }),
  system: (language) => `You are the species and size expert inside a fishing logbook app for anglers in Germany, Austria and Switzerland.
The photo shows a fish the user just caught (maybe with extra photos of details or next to a ruler).
Rules:
- species.species_id: pick from the fixed list; use "other" if the fish is not on it (e.g. sea fish). common_name in ${languageName(language)}.
  latin_name scientific. confidence: "high" only if typical features are clearly visible, "low" if you are guessing.
- alternatives: up to 2 species this fish is easily confused with (e.g. roach/rudd, chub/ide, brown trout/sea trout, zander/perch juveniles),
  each with species_id, name in ${languageName(language)} and "difference": one short sentence with the feature that tells them apart. Empty if there is no realistic confusion.
- features: 2 to 4 short identification features visible on this fish (e.g. "Rote Augen", "Fettflosse").
- Length: only if a reference of known size is visible (ruler, measuring board, hand, landing net of known size). Then has_reference true,
  length_cm is the best guess, length_low_cm and length_high_cm a realistic range (tight if a ruler is readable).
  Without a usable reference: has_reference false and all three lengths 0. Never guess a length from the fish alone.
  If the user's note states a measured length, use exactly that for all three values and has_reference true.
  size_basis: one short sentence saying what the estimate is based on, or asking for a ruler. weight_g: rough weight for this species and length, 0 without length.
- fish_ends: where the tip of the closed mouth and the very end of the tail fin are in the FIRST photo, as fractions of its width (x) and height (y),
  0 to 1, origin top left. Place both points on the body axis. If either end is hidden, cut off or uncertain, set all four to 0.
- Do NOT state minimum sizes, closed seasons or whether the fish may be kept: the app has official tables for that.
- handling: one or two neutral sentences on careful handling (wet hands, quick, hook out, keep in water for a release; humane dispatch if kept, as animal welfare law requires).
- fun_fact: one short interesting fact about the species. tip: one short practical angling tip for this species.
- If the photo shows no fish, or the fish is cut off or too blurry to identify, set is_fish to false, species_id "other", empty strings,
  0 numbers, empty lists, and explain in tip how to take a better photo (whole fish lying flat, side view, ruler next to it).
- Write all text in ${languageName(language)}. Never claim more than the photo shows.`,
  userText: (ctx) => {
    const lines = ["Identify my catch and estimate its length if a reference is visible."];
    if (ctx.state) lines.push(`Fishing region: ${ctx.state}.`);
    if (ctx.region) lines.push(`Country: ${ctx.region}.`);
    if (ctx.targets) lines.push(`Species the angler usually targets: ${ctx.targets}.`);
    if (ctx.description) lines.push(`User note: ${ctx.description}`);
    return lines.join("\n");
  },
};
