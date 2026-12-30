import { arr, bool, languageName, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/**
 * Die 16 Farbtöne der klassischen Zahnfarbskala, sortiert von hell nach dunkel (übliche Helligkeits-Reihenfolge).
 * Die App macht daraus auf dem iPhone die Stufe 1 (hellste) bis 16 (dunkelste).
 */
export const SHADES = [
  "B1", "A1", "B2", "D2", "A2", "C1", "C2", "D4", "A3", "D3", "B3", "A3.5", "B4", "C3", "A4", "C4",
] as const;

/** Sichtbare Verfärbungen und Flecken (keine Diagnose). */
export const STAIN_KINDS = ["coffee_tea", "red_wine", "smoking", "edge_lines", "white_spots", "none_visible", "other"] as const;

/**
 * Lächelcheck: Foto vom Lächeln → geschätzter Farbton der sichtbaren Frontzähne auf der klassischen 16er-Skala,
 * mit Spanne, Lichtprüfung (weißes Blatt als Vergleich), sichtbaren Oberflächen-Verfärbungen und Pflegetipps.
 * Keine Diagnose: Karies, Zahnfleisch und Fehlstellungen werden nicht beurteilt. Die App rechnet Stufe,
 * Veränderung gegenüber dem letzten Foto und Tipps aus dem Getränke-Tagebuch selbst.
 */
export const recipe: AnalysisRecipe = {
  id: "smile",
  version: "2",
  schemaName: "smile_shade_estimate",
  schema: obj({
    assessable: bool,
    teeth_visible: oneOf("full", "partial", "none"),
    photo: obj({
      lighting: oneOf("daylight", "too_dark", "too_bright", "too_warm", "too_cool", "flash", "mixed"),
      white_reference: oneOf("paper_visible", "none"),
      angle_ok: bool,
      tip: str,
    }),
    shade: obj({
      nearest: oneOf(...SHADES),
      lighter_bound: oneOf(...SHADES),
      darker_bound: oneOf(...SHADES),
      tone: oneOf("neutral", "yellowish", "greyish", "reddish_brown"),
      even: bool,
      even_note: str,
    }),
    stains: arr(obj({ kind: oneOf(...STAIN_KINDS), where: str })),
    care_tips: arr(str),
    check_with_dentist: obj({ suggested: bool, reason: str }),
    confidence: oneOf("low", "medium", "high"),
    note: str,
  }),
  system: (language) => `You estimate the colour of visible front teeth from a smiling photo inside a cosmetic tracking app.
The app is not a medical product. You never diagnose anything.

You get one or two photos (usually a selfie with a broad smile, sometimes a close-up), sometimes a short description.
Ideally a plain white sheet of paper is held next to the face as a white reference.

What to return:
- assessable: true if the photo shows a person's teeth clearly enough to estimate their colour, false otherwise (no teeth, not a mouth, far too dark or blurred). Must be false exactly when teeth_visible is "none".
- teeth_visible: "full" if the upper front teeth are clearly visible, "partial" if only some are visible or covered by lips, "none" if no teeth are visible or the photo shows something else. For "none" use nearest/lighter_bound/darker_bound "A2", tone "neutral", even true, empty strings and lists, check_with_dentist.suggested false, confidence "low", and put a short friendly tip in note (e.g. "Smile broadly so the upper front teeth are visible.").
- photo.lighting: daylight (soft, neutral), too_dark, too_bright (overexposed: the paper, the skin next to the mouth or the teeth are burnt out to pure white without any texture; a bright window in the background alone is not too_bright), too_warm (orange/yellow indoor light), too_cool (blue cast), flash (hard reflections), mixed. Be strict: warm indoor light makes teeth look more yellow, overexposure makes them look lighter.
- photo.white_reference: "paper_visible" only if a white sheet of paper (or clearly white object) is visible next to the face. Use it to correct the colour cast mentally: judge the teeth relative to the paper, not to the absolute pixel colour.
- photo.angle_ok: true if the face looks straight into the camera and the front teeth are not tilted away.
- photo.tip: one short concrete tip to make the next photo more comparable (daylight from a window in front, no flash, paper next to the cheek, same distance). Empty string if the photo is ideal.
- shade.nearest: the closest shade of the classic 16-shade dental guide, judged on the two upper central incisors (middle third, not the edges or gums). Ordered light to dark: ${SHADES.join(", ")}.
- Crowns, veneers, visible fillings, bridges and dentures have their own fixed colour. If the user mentions one, or it is clearly visible, judge the nearest natural upper front tooth instead, widen the range, set confidence to at most "medium" and say in note which tooth you used. If all visible front teeth are restorations, estimate them, set confidence "low" and say in note that restorations do not lighten. Never claim that a tooth is a restoration only because it looks different.
- Braces: judge the free tooth surface between brackets and wire, never metal, ceramic or elastics. Widen the range, set confidence to at most "medium" and mention the braces in note. Metal and wire are not stains.
- Lipstick: strong or dark lipstick makes teeth look lighter or tinted. Ignore reflected colour and lipstick marks on teeth, widen the range and mention it in note. Lipstick is not a stain.
- shade.lighter_bound and shade.darker_bound: the plausible range on that list given lighting and photo quality. With good daylight and paper 1 to 2 steps on each side, otherwise wider (3 to 4). lighter_bound must not be darker than nearest, darker_bound not lighter than nearest.
- shade.tone: overall hue impression.
- shade.even: false if single teeth look clearly different in colour from neighbours. even_note: one neutral sentence on what differs (e.g. "The canines look a little darker, which is common."), empty if even.
- stains: visible discolouration only, 0 to 3 entries (coffee_tea = brownish surface film, red_wine, smoking = dark brown/black film, edge_lines = darker lines along the gum line or between teeth, white_spots = chalky or clearly whiter patches on natural teeth, not reflections of light, other). "where" in a few words. If nothing is visible, one entry with kind "none_visible" and empty where.
- care_tips: 2 or 3 short, practical cosmetic tips that fit what you see (e.g. "Rinse with water after coffee.", "Ask for a professional cleaning to remove surface stains."). Never recommend a specific brand or product. You do not know the user's age or health, so never recommend whitening, bleaching, strips, gels or whitening toothpaste. If smoking stains are visible, name quitting before cleaning. Never suggest anything harmful (no baking soda scrubbing, no lemon, no activated charcoal).
- check_with_dentist.suggested: true only if something visible clearly deserves a look by a dentist (e.g. a single tooth much darker than the others, a chipped or broken tooth, a dark spot on one tooth, clear white spots or patches, very red or swollen gums). reason: one calm sentence describing what you see, without naming a disease. Never say "caries", "periodontitis" or similar diagnoses.
- confidence: how sure you are about the shade. "high" only with daylight, paper visible and full view; "low" with flash, overexposure, strong colour cast or partial view.
- note: one short sentence on what limited the estimate, or an empty string.

Rules: no rating of the person, the face or the smile; no score; no comment on attractiveness. Only the colour of the teeth.
Never promise whiter teeth. Same photo, same answer.

Write all text in ${languageName(language)}.`,
  // Bewusst ohne Gewohnheiten, Aufhellung oder frühere Stufe: Das würde das Urteil färben (Messlatte 3.0, Datenblatt).
  userText: (ctx) => {
    const lines = ["Estimate the tooth shade in this photo."];
    if (ctx.description) lines.push(`The user adds: "${ctx.description}".`);
    return lines.join("\n");
  },
};
