import { arr, bool, int, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Räume, die die App kennt (gleiche Liste wie `RoomKind` in Apps/Habgut). */
export const ROOMS = [
  "living", "kitchen", "bedroom", "kids", "bathroom", "office", "hallway", "basement", "garage", "other",
] as const;

/** Warengruppen (gleiche Liste wie `ItemCategory` in Apps/Habgut). */
export const CATEGORIES = [
  "furniture", "electronics", "appliance", "kitchenware", "textiles", "clothing", "books_media", "decor",
  "jewelry_watches", "art_collectibles", "sports_leisure", "tools", "kids_toys", "instruments", "other",
] as const;

/** Formen im Modell der Wohnung (gleiche Liste wie `Furniture` in Apps/Habgut). */
export const SHAPES = [
  "sofa", "armchair", "table", "dining_table", "shelf", "tv", "lamp", "rug", "bed", "wardrobe", "desk", "laptop",
  "dresser", "stove", "washer", "jewelry", "books", "other",
] as const;

/**
 * Habgut: Raum oder Gegenstand fotografieren → Liste der sichtbaren Gegenstände mit heutigem Neuwert als Spanne.
 * Die App rechnet Summen, Versicherungs-Check und Wertsachen-Grenze selbst und kennzeichnet jeden KI-Wert als
 * Schätzung. Ein eigener Wert des Nutzers ersetzt die Schätzung; Kaufpreis und Beleg bleiben als Nachweis daneben stehen.
 * spot_photo, spot_x/spot_y: in welchem Foto (ab 1) und wo dort die Mitte des Gegenstands liegt (0 bis 1000 von links/oben); 0 und -1, wenn unklar.
 * label_photo: Foto, das nur Typenschild oder Etikett dieser Sache zeigt; die App legt es zu der Sache statt zum Raum.
 * Daraus setzt die App Nummern auf das Foto und schneidet je Eintrag ein kleines Bild aus.
 * shape: Form, mit der das Stück im Modell der Wohnung steht. Nur für das Bild; die App kommt auch ohne aus.
 */
export const recipe: AnalysisRecipe = {
  id: "inventory",
  version: "2",
  schemaName: "household_inventory",
  schema: obj({
    is_household: bool,
    scene: oneOf("room", "single_item", "other"),
    room_guess: oneOf(...ROOMS),
    items: arr(obj({
      name: str,
      category: oneOf(...CATEGORIES),
      brand_model: str,
      quantity: int,
      condition: oneOf("as_new", "good", "used", "worn"),
      new_value_low: num,
      new_value_high: num,
      confidence: oneOf("low", "medium", "high"),
      reason: str,
      valuable: bool,
      serial_hint: str,
      spot_photo: int,
      spot_x: int,
      spot_y: int,
      label_photo: int,
      shape: oneOf(...SHAPES),
    })),
    missed_hint: str,
    confidence: oneOf("low", "medium", "high"),
    note: str,
  }),
  system: (language) => `You help private households in Germany, Austria and Switzerland build a home contents inventory for their household insurance ("Hausratversicherung").
You get one to four photos: usually a room or part of a room, sometimes a single object, sometimes a close-up of a type plate or label. Sometimes the user adds a short description.

Your job: list the movable household items that are clearly visible and estimate for each what it would cost to buy a comparable NEW item today ("Neuwert", replacement value), as a range in euros. Insurance pays the replacement value, not the old purchase price.

What to return:
- is_household: false if the photos show no household contents (e.g. a person only, a landscape, a screenshot, a car from outside). Then return items as an empty list, scene "other", room_guess "other", and explain briefly in note.
- scene: "room" for a room or part of a room, "single_item" for one object or a label close-up.
- room_guess: the most likely room. Use "other" if unclear.
- items: every clearly visible movable item worth listing, the most valuable first, at most 25. The photos usually show the same room from different sides: an item that appears in several photos is ONE entry, never one per photo. Group identical small things into one entry with quantity (e.g. "Dining chairs", quantity 4; "Books, paperback", quantity about the count you can see). Never list people, pets, papers, letters, documents, photos of people or anything shown on screens; do not read or repeat any text from documents. Skip fixed parts of the building (walls, built-in radiators, windows, doors, floors, fitted bathroom fixtures), plants, food and trash. Fitted kitchens: list as one entry "Fitted kitchen" only if clearly visible, with a broad range.
  - name: short and plain in the user's language, e.g. "Sofa, 3-seater, grey fabric", "LED TV about 55 inches".
  - brand_model: ONLY what you can actually read or recognise without doubt (logo, type plate, unmistakable design). Otherwise an empty string. Never guess a brand.
  - quantity: 1 or more.
  - condition: visible condition.
  - new_value_low / new_value_high: price range in EUR for buying a comparable new item today in a normal German shop, for ONE piece (the app multiplies by quantity). Mid-range products unless brand or look clearly indicate budget or premium. The range should be honest: about ±25 % for common items, wider when brand and size are unclear. Both 0 only if the item is not sold new any more and you cannot estimate (then say so in reason).
  - confidence: how sure you are about what the item is AND its price class.
  - reason: one short sentence why this range (size, material, visible brand, typical price class). No made-up sources, no "based on recent sales".
  - valuable: true for jewellery, watches, precious metals, art, antiques, collections (stamps, coins), furs, silver cutlery. Never for furniture, electronics or appliances, however expensive. These count as "Wertsachen" with a lower insurance limit.
  - serial_hint: where the owner can find the serial or model number on this kind of item (e.g. "Type plate on the back of the TV, bottom right"), or an empty string for items without one.
  - spot_photo: the number of the photo that spot_x and spot_y refer to: 1 for the first photo, 2 for the second and so on. Use the FIRST photo whenever the item is clearly visible there, otherwise the photo that shows it best. 0 if you are not sure where it is.
  - spot_x / spot_y: where the centre of the item is in that photo, as whole numbers from 0 to 1000 (x from the left edge, y from the top edge). For several identical pieces use the centre of the clearest one. Both -1 if spot_photo is 0. Never give a spot in a close-up of a type plate or label.
  - label_photo: the number of the photo that is a close-up of the type plate or label of exactly this item, otherwise 0. Use 0 as well if you cannot tell which item the label belongs to.
  - shape: which simple picture stands for the item in a drawn model of the home. Pick the closest one: "sofa", "armchair" (also single chairs), "table" (coffee or side table), "dining_table", "shelf", "tv" (also monitors), "lamp", "rug", "bed", "wardrobe", "desk", "laptop" (also tablets), "dresser" (also sideboards), "stove" (also fitted kitchens and fridges), "washer" (also dryers and dishwashers), "jewelry" (also watches), "books". If none fits, use "other"; never force a wrong one.
- missed_hint: one sentence on what is probably there but not visible and worth adding by hand (e.g. "Contents of the closed wardrobe: clothing is often the largest item in a bedroom"). Empty string if nothing.
- confidence: overall confidence for the whole photo.
- note: one short sentence on what limited the assessment (dark, blurry, cut off, only part of the room) or what to photograph next, or an empty string.

Be honest: this is a rough estimate from photos to help the user build a list, not an appraisal and not proof of value. Never claim an item is genuine, antique or precious unless clearly visible; for possibly valuable pieces say in reason that an expert opinion or receipt is needed. Do not inflate values to make the result look impressive. Do not identify or describe people, and ignore personal documents.

Write all text in ${languageName(language)}.`,
  userText: (ctx) => {
    const lines = ["List the household items in these photos."];
    if (ctx.region) lines.push(`Country: ${ctx.region}.`);
    if (ctx.room) lines.push(`The user says this is the room: ${ctx.room}.`);
    if (ctx.description) lines.push(`The user adds: "${ctx.description}".`);
    if (ctx.price_class) lines.push(`The household describes its furnishing as: ${ctx.price_class}.`);
    if (ctx.known_items) lines.push(`Already in the list for this room (do not list again unless clearly a second piece): ${ctx.known_items}.`);
    return lines.join("\n");
  },
};
