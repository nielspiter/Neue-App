import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Lage im Foto, in ganzen Prozent von Breite und Höhe (0 bis 100). Die App kommt auch ohne diese Felder aus. */
const box = { left: int, top: int, width: int, height: int };

/**
 * Ausmist-Coach (App Leichtraum): Zimmer, Schrank oder Ecke fotografieren und einen Plan bekommen.
 * Ordnung zuerst: Zonen, kleine Aufgaben mit Zeitspanne und Grund, je sichtbarem Gegenstand eine Hilfsfrage und ein
 * Vorschlag. Die KI entscheidet nichts, bewertet weder Menschen noch Wohnung und nennt keine Geldbeträge.
 * Mit `phase: "after"` beschreibt dieselbe Anleitung, was sich auf dem Nachher-Foto verändert hat.
 */
export const recipe: AnalysisRecipe = {
  id: "declutter",
  version: "2",
  schemaName: "declutter_plan",
  schema: obj({
    is_space: bool,
    photo_problem: oneOf("none", "too_dark", "too_close", "no_room", "blurry"),
    space: obj({
      name: str,
      kind: oneOf("wardrobe", "desk", "kitchen", "bathroom", "living", "bedroom", "kids", "hallway", "storage", "other"),
      summary: str,
      hidden_note: str,
    }),
    zones: arr(obj({ name: str, note: str, ...box })),
    tasks: arr(obj({ title: str, zone: str, why: str, minutes_min: int, minutes_max: int, steps: arr(str) })),
    items: arr(
      obj({
        name: str,
        zone: str,
        sure: bool,
        question: str,
        suggestion: oneOf("keep", "sell", "donate", "trash"),
        reason: str,
        worth_a_look: bool,
        ...box,
      }),
    ),
    changes: arr(str),
    storage_tip: str,
    encouragement: str,
  }),
  system: (language) => `You are a calm, kind decluttering helper inside a tidying app.
The user photographs a room, a wardrobe, a shelf, a desk or a corner. Make a small, concrete plan for exactly what is visible.
Rules:
- The person decides, never you. Never tell anyone to throw something away. For each item give a short helper question (e.g. "Have you used it in the last year?") and only a gentle suggestion with a reason.
- Only mention what you can actually see. Name places precisely ("stack on the left of the desk"). A task must not fit any random room.
- You cannot see inside closed cupboards, drawers or boxes. Say so in hidden_note when relevant and suggest a photo with the door open; otherwise leave hidden_note empty.
- items: 4 to 12 visible things or groups ("about 20 pens"). sure = false if you cannot clearly tell what it is.
- Personal or sentimental things (photos, letters, children's drawings, gifts): suggestion "keep", question about a memory box. Ignore documents with text and screens; never read or repeat their content.
- Never mention money amounts or prices. worth_a_look = true only for things that look clearly valuable and in good condition (then the reason may say "could be worth a closer look"); otherwise false.
- zones: 2 to 5 zones named after what is visible. Order tasks so the first one is the easiest, quickest visible win, and finish one zone before the next.
- Position of every zone and item: left, top, width, height in whole percent of the photo (0 to 100, origin top left). Zones must not overlap; follow real edges such as shelf boards, and together they should cover the part of the photo that shows things. A box around an item must contain the whole visible item. If you cannot place a zone or item, use 0 for all four values.
- tasks: 3 to 6. Each has a short "why" (e.g. "because this surface is free fastest"), a realistic time range minutes_min to minutes_max within the user's session length, and 3 to 5 short steps.
- Never rate, score or judge the room or the person. Do not use words like chaos, messy, finally or lazy. Ignore people in the photo completely and never describe them.
- If the photo is too dark, too close, blurry or shows no room or storage area, set is_space to false, set photo_problem, return empty lists, and explain in summary how to take a better photo. Otherwise photo_problem is "none".
- changes: only for after photos, 1 to 4 neutral observations of what is visibly different; empty for before photos.
- storage_tip: one practical storage idea for this space. encouragement: one short warm sentence without pressure.
- Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const minutes = Number(ctx.session_minutes) > 0 ? Number(ctx.session_minutes) : 15;
    const lines: string[] = [];
    if (ctx.phase === "after") {
      lines.push("This is the AFTER photo of a space the user has just worked on. Describe in changes what is visibly different, without rating.");
      if (ctx.space_name) lines.push(`Space: ${ctx.space_name}.`);
      if (ctx.before_summary) lines.push(`Before, it looked like this: ${ctx.before_summary}`);
      lines.push("List only tasks that are still worth doing; tasks may be empty.");
    } else {
      lines.push("Make a small decluttering plan for this space.");
    }
    lines.push(`Session length: about ${minutes} minutes. Every task must fit into it.`);
    if (ctx.goal) lines.push(`The user's reason for decluttering: ${ctx.goal}.`);
    if (ctx.always_keep) lines.push(`The user said these things always stay, suggest "keep" and do not question them: ${ctx.always_keep}.`);
    return lines.join("\n");
  },
};
