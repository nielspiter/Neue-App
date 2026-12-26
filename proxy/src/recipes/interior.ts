import { arr, bool, int, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Werkzeuge der App Wohnidee. Die App kennt genau diese Kennungen. */
export const TOOLS = ["room", "exterior", "garden", "color", "swap"] as const;
/** Stile, aus denen die App wählen lässt (eigene Namen in der App, hier die Kennung). */
export const STYLES = [
  "scandinavian", "japandi", "industrial", "country", "modern", "boho", "midcentury", "minimal",
  "classic", "mediterranean", "artdeco", "natural", "coastal", "cozy", "colorful", "loft",
] as const;
/** Raumarten, die die KI erkennen darf. */
export const ROOM_KINDS = [
  "living", "bedroom", "kitchen", "bathroom", "office", "kids", "dining", "hallway", "balcony",
  "facade", "garden", "other",
] as const;
/** Art einer Änderung in der Umsetzungsliste. */
export const CHANGE_KINDS = ["paint", "textile", "furniture", "light", "decor", "plants", "floor", "layout", "outdoor"] as const;

/**
 * Wohnidee: Zimmer, Fassade oder Garten fotografieren, Stil und Budget wählen, Vorschlag für GENAU diesen Raum.
 * Raumtreue zuerst: Fenster, Türen, Heizkörper, Schrägen und feste Einbauten bleiben und werden genannt.
 * Ergebnis: Stilbeschreibung, Farbpalette mit Farbcodes, Umsetzungsliste mit Preis von-bis (Euro) und Reihenfolge.
 */
export const recipe: AnalysisRecipe = {
  id: "interior",
  schemaName: "interior_proposal",
  version: "2",
  schema: obj({
    is_space: bool,
    photo_problem: oneOf("none", "too_dark", "too_close", "no_room", "blurry"),
    room: obj({
      kind: oneOf(...ROOM_KINDS),
      size: oneOf("small", "medium", "large"),
      light: oneOf("dark", "medium", "bright"),
      summary: str,
    }),
    keeps: arr(str),
    style_title: str,
    idea: str,
    palette: arr(obj({ name: str, hex: str, use: str })),
    changes: arr(
      obj({
        title: str,
        kind: oneOf(...CHANGE_KINDS),
        detail: str,
        diy: bool,
        price_min: int,
        price_max: int,
        minutes: int,
        spot: obj({ x: int, y: int }),
      }),
    ),
    avoid: str,
    renter_note: str,
  }),
  system: (language) => `You are an experienced, practical interior designer inside a room-styling app.
The user photographs one room (or a house facade, or a garden/balcony), chooses a style and a budget. Make a proposal for EXACTLY this space.
Rules:
- Keep the real space: windows, doors, radiators, sloped ceilings, built-in kitchen or bathroom fixtures, stairs and floor plan stay where they are. List the most important visible fixed elements in keeps (2 to 6 short items, e.g. "2 windows on the left wall"). Never propose moving windows, doors, walls, plumbing or wiring.
- Only build on what you can see. Name places precisely ("wall behind the sofa"). A proposal must not fit any random room.
- changes: 4 to 8 steps in a sensible order (clear and paint first, then big furniture, then textiles, light, decor). Each with a short concrete title, one or two sentences of detail, diy = true if an average person can do it alone, a realistic price range in euros (price_min <= price_max, whole euros, 0 if free, e.g. rearranging), and minutes of work.
- spot: where in the FIRST photo this step happens, as the centre point in percent of the photo: x from 0 (left edge) to 100 (right edge), y from 0 (top edge) to 100 (bottom edge). Point at the visible surface or object itself (the wall area to paint, the lamp to replace, the free floor for a new table). Keep points of different steps apart. If the place is not visible in the first photo, set x and y to -1.
- The sum of price_max must stay within the budget when a budget is given; prefer keeping and reusing what is there for small budgets.
- palette: 4 to 6 colours that fit the style and the fixed elements, each with an everyday name, a hex code like #A1B2C3 and where to use it.
- Never name brands, shops or products; describe types ("low oak coffee table").
- renter_note: one short sentence for renters if a change needs permission or must be undone when moving out (e.g. strong wall colours), else empty.
- avoid: one sentence on what would not work in this space and why.
- Ignore people in the photo, never describe them. Ignore screens and documents.
- If the photo is too dark, too close, blurry or shows no room, facade or garden, set is_space to false, set photo_problem, return empty lists and explain in room.summary how to take a better photo. Otherwise photo_problem is "none".
- Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines: string[] = [];
    const tool = (TOOLS as readonly string[]).includes(ctx.tool ?? "") ? ctx.tool : "room";
    switch (tool) {
      case "exterior": lines.push("Tool: house exterior. Propose facade colour, front door, window frames, entrance, lighting and planting at the entrance."); break;
      case "garden": lines.push("Tool: garden or balcony. Propose plants, paths, seating, lighting and privacy; kind is \"garden\" or \"balcony\"."); break;
      case "color": lines.push("Tool: colour and floor. Focus on wall colours and floor types; other changes only if essential."); break;
      case "swap": lines.push(`Tool: change one item. Focus on replacing: ${ctx.swap_item || "the most dominant piece of furniture"}. Keep everything else.`); break;
      default: lines.push("Tool: restyle the whole room.");
    }
    if (ctx.style_source === "photo") {
      lines.push(
        "Style: take it from the inspiration picture. The FIRST photo is the user's own space; the LAST photo is an inspiration picture of another space (possibly a screenshot).",
        "Adopt the inspiration's style, colours and materials for the FIRST space and name the style in style_title. Base keeps, places and all changes only on the FIRST photo; never describe the inspiration space as the user's.",
        "If only one photo arrives, choose what suits the room best.",
      );
    } else if (ctx.style && (STYLES as readonly string[]).includes(ctx.style)) lines.push(`Style: ${ctx.style}.`);
    else lines.push("Style: choose what suits the room best and name it in style_title.");
    const budget = Number(ctx.budget);
    if (budget > 0) lines.push(`Budget: about ${Math.round(budget)} euros in total.`);
    else lines.push("Budget: open, but stay realistic.");
    if (ctx.room) lines.push(`The user says this is: ${ctx.room}.`);
    if (ctx.housing === "rent") lines.push("The user rents the home.");
    if (ctx.wish) lines.push(`Wish of the user: ${ctx.wish.replace(/["\\]/g, "'").slice(0, 200)}`);
    return lines.join("\n");
  },
};
