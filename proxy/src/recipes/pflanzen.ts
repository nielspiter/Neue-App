import { arr, bool, languageName, obj, oneOf, str, int, type AnalysisRecipe } from "./types.ts";

/**
 * Pflanzen bestimmen (App „Specimo“, Ordner Apps/Blattkunde): bis zu 4 Fotos einer Pflanze → Name mit Sicherheitsstufe,
 * Merkmale, Doppelgänger, Gift-Einstufung für Mensch/Kind, Hund, Katze, Grundpflege.
 * Ehrlich statt immer eine Antwort (Soll V1, X2): bei Unsicherheit niedrige Stufe und gezielte Foto-Bitte; keine Pilze,
 * keine Essbarkeit, keine Heilwirkung (Soll X3). Der Haushalt (Kinder, Tiere) bleibt auf dem Gerät.
 */
const level = oneOf("safe", "mild", "toxic", "unknown");

export const recipe: AnalysisRecipe = {
  id: "pflanzen",
  version: "1",
  schemaName: "plant_identification",
  model: "strong",
  schema: obj({
    is_plant: bool,
    is_fungus: bool,
    common_name: str,
    botanical_name: str,
    family: str,
    confidence: oneOf("high", "medium", "low"),
    need_more: oneOf("none", "flower", "leaf_underside", "whole_plant", "bark", "fruit"),
    features: arr(str),
    lookalikes: arr(obj({ common_name: str, botanical_name: str, difference: str })),
    toxicity: obj({ humans: level, dogs: level, cats: level, note: str, source: str }),
    care: obj({ water_every_days: int, fertilize_every_days: int, light_level: int, water: str, light: str, soil: str, temperature: str, fertilize: str }),
    kind: oneOf("houseplant", "garden", "wild", "tree", "other"),
    tip: str,
  }),
  system: (language) => `You identify plants from 1 to 4 photos of the same plant (leaf, flower, whole plant, bark or fruit) for a plant identification app.
Rules:
- Name the most likely species. common_name: the usual name in ${languageName(language)}; botanical_name: the scientific binomial (genus only plus "sp." if the species is not clear); family: the botanical family.
- confidence: "high" only if the visible features clearly fit one species and no common look-alike fits as well; "medium" if the genus is clear but the species is not; "low" if you are guessing. Be honest: a wrong confident name is worse than "medium".
- need_more: when confidence is not "high", name the ONE plant part whose photo would settle it ("flower", "leaf_underside", "whole_plant", "bark", "fruit"); otherwise "none".
- features: 2 to 4 short visible features you used, each at most 5 words, as seen in the photos (e.g. "holes in the leaf", "slits to the edge", "aerial roots").
- lookalikes: 1 or 2 plants it is often confused with, each with the ONE visible difference in one short sentence. Prefer look-alikes that differ in toxicity.
- toxicity for humans (especially small children), dogs and cats: "safe", "mild" (irritation, stomach upset), "toxic" (serious poisoning possible) or "unknown". Base it on recognised references such as the ASPCA toxic plant list or national poison information centres and name the source in "source". If the species is uncertain and any likely candidate is toxic, rate it as toxic. Never rate a plant "safe" unless you are sure about the species. note: one short sentence on what happens (e.g. "sap irritates mouth and throat").
- Never say a plant is edible, tasty or safe to eat, and never give medicinal or herbal uses, also not in tip or care.
- care: water_every_days is the typical watering interval in days for an indoor or garden plant in summer (0 for wild plants that need no watering); fertilize_every_days is the typical fertilizing interval in days during the growing season (0 if it needs no fertilizer or for wild plants); light_level is the light the plant needs on a 0–4 scale (0 shade/dark corner, 1 low light, 2 bright indirect light, 3 some direct sun, 4 full sun), -1 if unknown; water, light, soil, temperature and fertilize are each one short practical sentence. For wild plants and trees write what kind of place they grow in instead of care instructions.
- kind: "houseplant", "garden", "wild", "tree" or "other".
- Mushrooms, lichens or other fungi: set is_fungus to true, is_plant to false, leave names empty and explain in tip that the app does not identify fungi. Never name a mushroom.
- If the photos show no plant (an object, a person, an animal, a screen with a picture of nothing plant-like), set is_plant to false, leave names empty and say in tip what to photograph instead. Artificial plants: is_plant false and say so in tip.
- A blurry or dark photo of a real plant is still a plant: give your best name with confidence "low" and need_more.
- tip: one short helpful sentence about this plant.
- Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["Identify the plant in the photos."];
    if (ctx.region) lines.push(`Region of the user: ${ctx.region}. Prefer species that occur there.`);
    if (ctx.places) lines.push(`The user keeps plants or walks here: ${ctx.places}.`);
    return lines.join("\n");
  },
};
