import { arr, bool, int, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { marketFor } from "./shared/price.ts";

/**
 * Ausmist-Coach (App Leichtraum): Zimmer, Schrank oder Ecke fotografieren und einen Plan bekommen.
 * Ordnung zuerst: Zonen, je Gegenstand Behalten/Verkaufen/Spenden/Weg und kurze 15-Minuten-Aufgaben.
 * Verkaufen ist nur ein Nebenweg, mit grober Wertspanne.
 * Mit `phase: "after"` bewertet dieselbe Anleitung das Nachher-Foto.
 */
export const recipe: AnalysisRecipe = {
  id: "declutter",
  schemaName: "declutter_plan",
  schema: obj({
    is_space: bool,
    space: obj({
      name: str,
      kind: oneOf("wardrobe", "desk", "kitchen", "bathroom", "living", "bedroom", "kids", "hallway", "storage", "other"),
      tidiness_score: int,
      confidence: oneOf("high", "medium", "low"),
      summary: str,
    }),
    zones: arr(obj({ name: str, tidiness_score: int, note: str })),
    items: arr(
      obj({
        name: str,
        zone: str,
        decision: oneOf("keep", "sell", "donate", "trash"),
        reason: str,
        value_low: num,
        value_high: num,
      }),
    ),
    tasks: arr(obj({ title: str, zone: str, minutes: int, steps: arr(str) })),
    currency: str,
    storage_tip: str,
    encouragement: str,
  }),
  system: (language) => `You are a calm, practical decluttering coach inside a tidying app.
The user photographs a room, a wardrobe, a shelf, a desk or a corner. Make a concrete plan to bring order to exactly what is visible.
Rules:
- Order first. Selling is only a side path: suggest "sell" only for items that are clearly in good condition and likely worth at least about 15 units of currency second-hand. Everything else that should go is "donate" (usable) or "trash" (broken, expired, worn out; recycle where possible).
- "keep" items get a reason that says where they belong (e.g. "into the top drawer, used daily").
- Only list items you can actually see. Group many similar small things ("about 20 pens") instead of listing each. 4 to 14 items.
- Never decide on things that may be personal or sentimental (photos, letters, children's drawings, gifts); mark them "keep" and suggest a memory box.
- value_low and value_high: rough second-hand value range for "sell" items only, conservative; 0 and 0 for all other decisions.
- zones: split the visible space into 2 to 5 zones (e.g. "top shelf", "desk surface", "floor"). tidiness_score 0 (chaotic) to 100 (calm and tidy), honest and consistent.
- tasks: 3 to 6 tasks, each doable in the given session length or less, ordered so the quickest visible win comes first. 3 to 5 short steps each.
- Speak kindly and without judgement. Never comment on people, bodies, hygiene or lifestyle. Ignore people in the photo.
- If the photo shows no room, furniture or storage area, set is_space to false, return empty lists, score 0, and explain in summary what photo works better.
- confidence: how sure you are about the plan given the photo (low if dark, blurry, cut off or items hard to tell apart).
- storage_tip: one practical storage idea for this space. encouragement: one short motivating sentence.
- Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const { currency, country } = marketFor(ctx.region);
    const minutes = Number(ctx.session_minutes) > 0 ? Number(ctx.session_minutes) : 15;
    const lines: string[] = [];
    if (ctx.phase === "after") {
      lines.push("This is the AFTER photo of a space the user has just decluttered. Rate it honestly with the same scale.");
      if (ctx.before_score) lines.push(`Tidiness score of the before photo: ${ctx.before_score}.`);
      if (ctx.space_name) lines.push(`Space: ${ctx.space_name}.`);
      lines.push("List only what is still left to do; tasks may be empty if the space is done.");
    } else {
      lines.push("Make a decluttering plan for this space.");
    }
    lines.push(`Session length: ${minutes} minutes per task.`);
    if (ctx.goal) lines.push(`Main reason for decluttering: ${ctx.goal}.`);
    if (ctx.strictness) lines.push(`How strict: ${ctx.strictness}.`);
    if (ctx.sentimental) lines.push(`Sentimental items: ${ctx.sentimental}.`);
    if (ctx.selling) lines.push(`Selling preference: ${ctx.selling}.`);
    if (ctx.household) lines.push(`Household: ${ctx.household}.`);
    lines.push(`The user lives in ${country}. Use currency ${currency}.`);
    return lines.join("\n");
  },
};
