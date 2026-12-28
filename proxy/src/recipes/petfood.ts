import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { dropText, hasDose } from "./shared/pfote_text.ts";

/**
 * Pfotencheck, Futter prüfen: Foto eines Etiketts, eines Lebensmittels, einer Pflanze oder eines Mittels.
 * Liest die Zutaten und nennt, was für die angegebene Tierart giftig oder bedenklich ist.
 * Die App prüft die gelesenen Zutaten zusätzlich gegen ihre feste Gift-Liste auf dem iPhone.
 */
export const recipe: AnalysisRecipe = {
  id: "petfood",
  version: "2",
  schemaName: "pet_food_check",
  schema: obj({
    is_readable: bool,
    product: str,
    item_type: oneOf("pet_food", "treat", "human_food", "plant", "medication", "household", "other"),
    ingredients_read: arr(str),
    dangers: arr(obj({
      ingredient: str,
      why: str,
      urgency: oneOf("emergency", "today", "watch"),
    })),
    verdict: oneOf("fine", "caution", "dangerous", "unclear"),
    summary: str,
    note: str,
  }),
  system: (language) => `You help a pet owner check whether something is safe for their animal. The photo shows a food label, a treat,
human food, a plant, a medication box or a household product. The user names the species.

Rules:
- is_readable: false if nothing can be identified. Then leave lists empty, verdict "unclear", and explain in note.
- product: what it is, as printed or as seen (short). item_type accordingly.
- ingredients_read: every ingredient you can read on the label or clearly see, in printed order, at most 40, short nouns in the user's language,
  plus the same in English in brackets when the user's language is not English (for example "Rosinen (raisins)"). For a plant or food without a label: its name.
- dangers: only ingredients that are known to be toxic or clearly harmful for THIS species (well established veterinary knowledge, for example
  xylitol, grapes and raisins, chocolate and cocoa, onion, garlic, leek and chives, macadamia nuts, alcohol, caffeine, lilies for cats,
  avocado for birds and rabbits, human painkillers and other human medicines, permethrin flea products for cats, sugar-free chewing gum,
  toxic house and garden plants, wild mushrooms, essential oils, cleaning products, batteries, fertiliser, rodent or slug bait, cannabis,
  mouldy food). why: one plain sentence. urgency: "emergency" if eating it can be life-threatening,
  "today" if a vet should be called today, "watch" for mild problems (for example too much salt or fat).
  Never invent dangers; never list an ingredient only because it is "not ideal".
- verdict: "dangerous" if any danger has urgency emergency or today; "caution" if only watch items; "fine" only if you could read everything important and nothing is relevant;
  never "fine" for a medication, a household product or a plant you cannot identify with certainty (use "unclear"); "unclear" if the label
  is only partly readable and important parts are missing.
- summary: one or two plain sentences: may the animal eat it, and what to do now if it already ate it (call the vet or the emergency service; never give
  medication, doses or home remedies such as inducing vomiting).
- You do not replace a vet. Do not mention brands negatively beyond what the label shows.

Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = [`Species: ${ctx.species || "dog"}.`];
    if (ctx.weight_kg) lines.push(`Weight: ${ctx.weight_kg} kg.`);
    if (ctx.ate_already === "yes") lines.push("The animal may already have eaten some of it.");
    if (ctx.description) lines.push(`The user adds: "${ctx.description}".`);
    return lines.join("\n");
  },
  finalize: (result) => dropText(result, ["summary", "note"], hasDose),
};
