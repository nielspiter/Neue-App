import { languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Zutatenklar, Rückfrage zu einer Zutat (ohne Foto).
 * Die App schickt nur die Frage und eine Zusammenfassung der Zutat (gedruckter Text, E-Nummer, angegebene Herkunft,
 * Ausschnitt der Zutatenliste). Das Profil (halal, koscher, vegetarisch, vegan) wird nie geschickt. Die Antwort
 * ändert die Einstufung in der App nicht; die rechnet weiter das Gerät mit seiner Tabelle.
 */
export const recipe: AnalysisRecipe = {
  id: "halal-frage",
  version: "1",
  schemaName: "ingredient_question",
  allowsTextOnly: true,
  schema: obj({
    answer: str,
    needs: oneOf("none", "maker", "photo"),
  }),
  system: (language) => `You answer short follow-up questions about ONE food ingredient for an app that helps people who eat halal, kosher, vegetarian or vegan.
You get the user's question and a summary of what the app read on the package. You do NOT know which diet the user follows, and you must not guess it.
Rules:
- Answer in ${languageName(language)}, plainly, at most 5 short sentences, in the field "answer".
- Explain facts: what the ingredient usually is made from, which plant, animal, microbial or synthetic sources exist, how it is used, how to recognise the source on a label, and what to ask the manufacturer.
- Never give a religious ruling. Never write that something "is halal", "is haram", "is kosher", "is allowed" or "is forbidden", and never tell the user whether they may eat it. If asked, say that the app shows facts and the decision depends on the user's own interpretation or a competent authority.
- Do not change or contradict the app's rating; you do not see it. Do not invent what is printed on the package; use only the summary.
- needs: "maker" if only the manufacturer can settle the question (e.g. the source is not stated), "photo" if a clearer or further photo of the label would settle it, otherwise "none".
- If the question has nothing to do with the ingredient or food, say briefly that you can only answer questions about this ingredient, and set needs to "none".`,
  userText: (ctx) => {
    const lines = ["Answer the user's question about this ingredient."];
    // Bewusst kein Profil: Es verrät die Religion. Die Region hilft nur bei üblichen Bezeichnungen.
    if (ctx.region) lines.push(`Region of the user: ${ctx.region}.`);
    return lines.join("\n");
  },
};
