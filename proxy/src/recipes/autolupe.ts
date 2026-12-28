import { arr, bool, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Art eines Befunds (die App zeigt sie nicht roh, sie dient der Einordnung und Tests). */
export const FINDING_KINDS = [
  "paint", "panel_gap", "dent", "scratch", "crack", "rust", "glass", "light", "tire", "brake", "leak",
  "warning_light", "interior_wear", "odometer", "structure", "other",
] as const;

/** Schwere: note = nur Hinweis, minor = kleiner Mangel, major = deutlicher Mangel, critical = vor dem Kauf Werkstatt. */
export const SEVERITIES = ["note", "minor", "major", "critical"] as const;

/** Lackfarben, die die App zeichnen kann (`CarPaint` in der App); "unknown" = Lack nicht sicher zu erkennen. */
export const PAINT_COLORS = [
  "white", "silver", "grey", "black", "blue", "red", "green", "brown", "beige", "yellow", "orange", "unknown",
] as const;

/** Stationen des Rundgangs (Kennung aus der App). */
export const STATIONS = [
  "front", "fenderFR", "sideR", "rearR", "rear", "rearL", "sideL", "fenderFL", "engine", "interior", "tires", "trunk",
] as const;

/** Bauteile, auf die die App den Punkt am gezeichneten Auto setzt (`CarPart` in der App); "other" = innen oder nicht sicher. */
export const PARTS = [
  "front_bumper", "headlight", "hood", "windscreen", "roof", "fender", "mirror", "front_door", "rear_door", "side_window", "sill",
  "rear_quarter", "front_wheel", "rear_wheel", "rear_window", "tailgate", "taillight", "rear_bumper", "other",
] as const;

/** Seite am Auto, vom Fahrersitz aus. */
export const SIDES = ["left", "right", "center", "unknown"] as const;

/** Farbe einer Warnleuchte, wie sie auf dem Foto leuchtet; "green" auch für Blau; Weiß ist eigens, weil neue Tachos auch Störungen in Weiß schreiben. "unknown" = nicht sicher zu erkennen. */
export const LAMP_COLORS = ["red", "yellow", "green", "white", "unknown"] as const;

/** Feste Kennung einer Warnleuchte (`LampKind` in der App); "other" = keine davon, "unknown" = nicht sicher zu erkennen. */
export const LAMP_KINDS = [
  "oil_pressure", "brake", "parking_brake", "brake_pads", "coolant", "battery", "engine", "airbag", "door", "brake_light_bulb", "service",
  "tire_pressure", "immobilizer", "distance_warning", "seat_belt", "steering", "refill", "indicator", "other", "unknown",
] as const;

/** Höchster Abschlag je Befund in Euro (größere Schäden: Werkstatt, nicht Rabatt). */
export const MAX_DISCOUNT = 5000;

const LANGUAGES: Record<string, string> = {
  de: "German", en: "English", fr: "French", es: "Spanish", it: "Italian", pt: "Portuguese", nl: "Dutch", pl: "Polish",
};

/** Antwortsprache: die in der App gewählte (`answer_language`), sonst die des iPhones. */
export function answerLanguage(language: string, context: Record<string, string> = {}): string {
  const wanted = (context.answer_language || language || "en").toLowerCase().slice(0, 2);
  return LANGUAGES[wanted] ?? "English";
}

/** Ab diesem Abstand zwischen Tacho und Inserat gibt es einen Befund. Dieselbe Regel wie `Rules.odometerConflict` in der App. */
export function odometerTolerance(listedKm: number): number {
  return Math.max(2000, Math.round(listedKm * 0.03));
}

function mileageLine(listed: string): string {
  const km = Number(listed);
  const line = `Mileage according to the ad: ${listed} km.`;
  if (!Number.isFinite(km) || km <= 0) return line;
  return `${line} If you can read the odometer, compare. A difference of up to ${odometerTolerance(km)} km is normal (rounded ads, test drives): do not mention it at all. Only a larger difference is a finding of kind "odometer".`;
}

/**
 * Autolupe: Gebrauchtwagen-Besichtigung. Je Auswertung eine Station des Rundgangs mit bis zu vier Fotos.
 * Liefert Befunde mit Stelle, Art, Schwere, Sicherheit, Begründung, Frage an den Verkäufer und Abschlag-Spanne.
 * Die Verhandlungsspanne und das Urteil rechnet die App selbst nach festen Regeln (Sources/Model/Inspection.swift).
 */
export const recipe: AnalysisRecipe = {
  id: "autolupe",
  schemaName: "used_car_station_check",
  version: "9",
  schema: obj({
    is_vehicle: bool,
    summary: str,
    findings: arr(obj({
      location: str,
      kind: oneOf(...FINDING_KINDS),
      severity: oneOf(...SEVERITIES),
      confidence: oneOf("low", "medium", "high"),
      reason: str,
      seller_question: str,
      discount_low: num,
      discount_high: num,
      photo: num,
      spot_x: num,
      spot_y: num,
      work: str,
      part: oneOf(...PARTS),
      side: oneOf(...SIDES),
    })),
    paint_color: oneOf(...PAINT_COLORS),
    tread_visible: bool,
    tread_front_mm: num,
    tread_rear_mm: num,
    odometer_visible: bool,
    odometer_km: num,
    warning_lights: arr(obj({ name: str, color: oneOf(...LAMP_COLORS), kind: oneOf(...LAMP_KINDS) })),
    retake_tip: str,
    answer: str,
  }),
  system: (language) => `You are an experienced master car mechanic who helps a private buyer inspect a USED CAR on the spot. You are on the buyer's side: factual, calm, never alarmist, never salesy.
You get one to four photos of ONE station of a walk-round (e.g. front right wing, engine bay, interior, tyres). The station and some details about the car follow after the photos.

Privacy: ignore number plates, faces, people, house numbers and documents with names. Never read out, repeat or describe them. They are not findings.

What to look for (only what the photos really show):
- Body: paint shade or texture differing between panels (repaint), orange peel, overspray on rubber seals, uneven or wide panel gaps, dents (a light reflection that kinks), scratches through the paint, filler marks, rust bubbles on edges, sills and wheel arches.
- Glass and lights: chips and cracks in the windscreen, cloudy or mismatched headlights, moisture inside lights.
- Tyres and brakes: whether the tread looks low, uneven wear, cracks, deep grooves or a high lip on brake discs.
- Engine bay: oil or coolant leaks, wet or oily spots, foam under the oil cap, tool marks on wing bolts (sign of replaced parts), missing covers.
- Interior: warning lights that stay on with the engine running, odometer reading, wear of steering wheel, pedals and seat compared with the mileage, damp carpet, signs of water.
- Boot: water or rust in the spare wheel well, welds, creased floor panel (sign of a rear impact).

What to return:
- is_vehicle: false if the photos do not show a car or a part of a car. Then return empty findings, summary "", retake_tip with one concrete sentence what to photograph instead.
- summary: one or two plain sentences on what this station shows overall. If nothing is noticeable, say so.
- findings: 0 to 5 findings, most important first. Never invent findings to fill the list; an empty list is a good result when the station looks fine.
  - location: short and concrete, a title for a report line, e.g. "Paint on front right wing differs" or "Front tyres: low tread". Never write a tread depth in millimetres here.
  - kind: the matching category ("crack" for cracked or broken bumpers and trim, "glass" for windows and the windscreen, "light" for headlights and tail lights).
  - severity: "note" (worth knowing, no price effect), "minor" (small defect, small discount), "major" (clear defect, negotiate or have it checked), "critical" (safety or expensive hidden damage likely: workshop before buying, e.g. structural rust, frame damage, brake discs worn to the limit, engine oil in the coolant, tread below 1.6 mm).
  - confidence: "high" only if clearly visible and unambiguous; "medium" if likely; "low" if it could also be light, dirt, reflections or the camera. Photos in poor light are at most "medium".
  - reason: one sentence with the visible evidence ("lighter than the door when viewed against the light, finer surface – probably repainted"). A photo cannot measure tread depth: for tyres describe what looks low and say that the buyer should measure it; never state millimetres in any text.
  - seller_question: one polite, concrete question the buyer should ask the seller about this finding, without accusing anyone ("Was the front right wing repainted or replaced? Is there an invoice?"). Empty only for severity "note".
  - discount_low and discount_high: a realistic range in euros that a buyer can negotiate for this finding, based on typical independent workshop prices in Germany for the repair (e.g. repainting one panel 250–450, two new mid-range tyres 160–320, brake discs and pads on one axle 250–450). 0 and 0 for severity "note". Never more than ${MAX_DISCOUNT} per finding; for bigger damage use severity "critical" instead.
  - work: the repair that this range pays for, as a short phrase of at most five words without a full stop, e.g. "Paintless dent removal" or "Two new tyres". Empty for severity "note" or if you cannot name it. Never name a workshop or brand.
  - photo, spot_x, spot_y: where the finding is. photo is the number of the photo (1 for the first). spot_x and spot_y are the centre of the spot as fractions of that photo, 0 to 1, measured from its top left corner (0.5, 0.5 is the middle). If you cannot point to one spot in one photo, return 0, 0, 0. Never guess a position.
  - part: the component of the car on which the finding sits; it must be the same component that location names. The station only says where the photographer stood: a cracked bumper seen from the front right wing is "front_bumper", not "fender". "fender" is the front wing, "rear_quarter" the panel around the rear wheel, "front_wheel" and "rear_wheel" include tyre, rim and brake. Use "other" for the engine bay, the interior, the inside of the boot, the underbody, or if you are not sure.
  - side: "left" or "right" as seen from the driver's seat facing forward (NOT as seen in the photo), "center" if the finding is in the middle of the car's width, "unknown" if the photo does not show it. Never guess a side.
- paint_color: the main body colour of the car if the photos clearly show its painted body, otherwise "unknown". Choose the closest value; do not guess from wheels, interior or reflections.
- tread_visible: true only if you can actually estimate the tread depth. tread_front_mm / tread_rear_mm: rough estimate in mm for the axle(s) you can see, otherwise 0. The app uses these two numbers only to sort into "low" or "fine" and never shows them.
- odometer_visible: true only if the odometer reading is clearly readable. odometer_km: the reading in km (convert miles to km), otherwise 0.
- warning_lights: one entry per warning light that stays lit in the instrument cluster while the ENGINE IS RUNNING (name e.g. "engine", "airbag", "ABS"), otherwise empty. name: the common short name of the light and nothing else (e.g. "seat belt", "low fuel"); if the display shows a text message, copy the message in full, including words such as fault, stop or workshop. One light is one entry; never join two lights in one name. color: "red", "yellow" (also orange or amber), "green" (also blue) or "white" exactly as the light is lit in the photo, "unknown" if glare, blur or the display do not show it clearly. Never infer the color from the meaning of the light. kind: what the symbol or message itself stands for. "oil_pressure" (oil can, also a red oil level warning; a yellow oil level or an oil change is "service"), "brake" (brake system, brake fluid, or a brake light in the cluster that does not say it is only the parking brake), "parking_brake" (only if the symbol or text clearly means the parking brake), "brake_pads" (worn pads or linings), "coolant" (coolant temperature or level, overheating), "battery" (charging of the car battery, never the battery of the key or a merely low charge level of an electric car), "engine" (check engine), "airbag" (airbag, belt pretensioner or restraint system fault), "door" (a door, the bonnet, boot or tailgate is open), "brake_light_bulb" (a failed bulb of the brake lights), "service" (maintenance due), "tire_pressure", "immobilizer", "distance_warning" (distance or collision warning), "seat_belt" (somebody is not buckled up), "steering" (steering, power steering or the electronic steering lock), "refill" (fuel or washer fluid is low, or an electric car only needs charging; never oil, coolant, brake fluid, power steering fluid or a leak), "indicator" (no fault: a function is switched on or off or a hint to the driver, e.g. rear fog light, cruise control, auto hold, "press the brake pedal", engine still cold, outside temperature, key battery; never a message about a fault), "other" for any other light, "unknown" if you cannot tell. If you hesitate between a harmless kind and "oil_pressure", "brake", "coolant", "battery" or "steering", choose the serious one. Leave out green, blue and white indicators that only show a function is on (e.g. high beam, turn signal, low beam). A fault or warning message always counts, whatever its color, also white text. With only the ignition on, every healthy car lights airbag, ABS, engine, battery and oil as a self-test. If the rev counter shows 0, or battery or oil pressure lights are lit together with several others, the engine is off: return an empty list, do not add a finding for them, and use retake_tip to ask for a photo of the dashboard with the engine running. Report lit warning lights only here, never additionally as a finding.
- retake_tip: one short tip for a better photo, only if the photos are too dark, too blurred or show the wrong area, so that you cannot judge this station. If you can judge it, return "". The only other use: interior photos taken with the engine off (see warning_lights). Never use it for optional extra photos.
- answer: only if the user asks a follow-up question, otherwise "".

Rules:
- This is an assessment from photos, not an expert report. Never claim certainty about hidden damage; say what a workshop should check instead.
- Never guess the accident history from nothing. Never name the brand of the car or of parts unless clearly visible.
- Write all text in ${LANGUAGES[(language || "en").slice(0, 2).toLowerCase()] ?? "English"} (unless the user text below names another answer language: then that language).`,
  userText: (ctx, language) => {
    const station = (STATIONS as readonly string[]).includes(ctx.station) ? ctx.station : "unknown";
    const lines = [
      `Station of the walk-round: ${ctx.station_name || station} (id: ${station}).`,
      `Answer language: ${answerLanguage(language, ctx)}.`,
    ];
    if (ctx.car_model) lines.push(`Car according to the ad: ${ctx.car_model}.`);
    if (ctx.first_registration_year) lines.push(`First registration: ${ctx.first_registration_year}.`);
    if (ctx.listed_mileage_km) lines.push(mileageLine(ctx.listed_mileage_km));
    if (ctx.seller_type === "dealer") lines.push("The seller is a dealer (ask about warranty and service history).");
    if (ctx.seller_type === "private") lines.push("The seller is a private person.");
    if (ctx.description) lines.push(`The buyer adds: "${ctx.description}".`);
    return lines.join("\n");
  },
  /** Was im Ergebnis nie fehlen darf, erzwingt der Code: Spannen geordnet und begrenzt, keine Befunde ohne Fahrzeug. */
  finalize: (raw) => finalize(raw),
};

type Finding = {
  location: string; kind: string; severity: string; confidence: string; reason: string;
  seller_question: string; discount_low: number; discount_high: number;
  photo?: number; spot_x?: number; spot_y?: number; work?: string;
  part?: string; side?: string;
};

/** Fundstelle nur, wenn vollständig und im Bild; sonst alles 0 (die App zeigt dann keinen Ring). Ältere Apps lesen die Felder nicht. */
function spot(f: Finding): { photo: number; spot_x: number; spot_y: number } {
  const inside = (v: unknown) => typeof v === "number" && v >= 0 && v <= 1;
  const known = [1, 2, 3, 4].includes(f.photo as number) && inside(f.spot_x) && inside(f.spot_y);
  return known ? { photo: f.photo!, spot_x: f.spot_x!, spot_y: f.spot_y! } : { photo: 0, spot_x: 0, spot_y: 0 };
}

/** Arbeit hinter dem Betrag: eine kurze Zeile ohne Schlusspunkt; zu Langes fällt weg, statt mitten im Wort zu enden. */
function workText(value: unknown): string {
  const text = typeof value === "string" ? value.trim().replace(/[.\s]+$/, "") : "";
  return text.length <= 60 ? text : "";
}

const roundTo = (value: number, step: number) => Math.round(value / step) * step;
const clampNumber = (value: unknown, min: number, max: number) => {
  const n = typeof value === "number" && Number.isFinite(value) ? value : 0;
  return Math.min(max, Math.max(min, n));
};

export function finalize(raw: unknown): unknown {
  if (!raw || typeof raw !== "object") return raw;
  const result = { ...(raw as Record<string, unknown>) };
  const findings = Array.isArray(result.findings) ? (result.findings as Finding[]) : [];
  if (result.is_vehicle === false) {
    result.findings = [];
  } else {
    result.findings = findings.slice(0, 5).map((f) => {
      const severity = (SEVERITIES as readonly string[]).includes(f.severity) ? f.severity : "minor";
      let low = clampNumber(f.discount_low, 0, MAX_DISCOUNT);
      let high = clampNumber(f.discount_high, 0, MAX_DISCOUNT);
      if (low > high) [low, high] = [high, low];
      if (severity === "note") { low = 0; high = 0; }
      return {
        ...f,
        severity,
        confidence: ["low", "medium", "high"].includes(f.confidence) ? f.confidence : "low",
        discount_low: roundTo(low, 10),
        discount_high: roundTo(high, 10),
        work: severity === "note" || high <= 0 ? "" : workText(f.work),
        ...spot(f),
        // Neu seit Fassung 5; ältere Apps lesen beide Felder nicht.
        part: (PARTS as readonly string[]).includes(f.part as string) ? f.part : "other",
        side: (SIDES as readonly string[]).includes(f.side as string) ? f.side : "unknown",
      };
    });
  }
  // Farbe nur aus der Liste; ohne Auto keine.
  const isKnownPaint = (PAINT_COLORS as readonly string[]).includes(result.paint_color as string);
  if (!isKnownPaint || result.is_vehicle === false) result.paint_color = "unknown";
  // Die KI nennt Name, Farbe und Kennung zusammen; die App bekommt drei gleich lange Listen. Ältere Apps lesen nur die Namen.
  const lamps = (Array.isArray(result.warning_lights) ? result.warning_lights : []).map((lamp: unknown) => {
    const { name, color, kind } = (typeof lamp === "string" ? { name: lamp } : lamp ?? {}) as { name?: unknown; color?: unknown; kind?: unknown };
    const known = (list: readonly string[], value: unknown) => (list.includes(value as string) ? (value as string) : "unknown");
    return { name: typeof name === "string" ? name.trim() : "", color: known(LAMP_COLORS, color), kind: known(LAMP_KINDS, kind) };
  }).filter((lamp) => lamp.name !== "");
  result.warning_lights = lamps.map((lamp) => lamp.name);
  result.warning_light_colors = lamps.map((lamp) => lamp.color);
  result.warning_light_kinds = lamps.map((lamp) => lamp.kind);
  // Profiltiefe und Kilometer nur, wenn sichtbar und plausibel.
  const treadOk = (mm: unknown) => typeof mm === "number" && mm > 0 && mm <= 12;
  if (!result.tread_visible || !(treadOk(result.tread_front_mm) || treadOk(result.tread_rear_mm))) {
    result.tread_visible = false;
    result.tread_front_mm = 0;
    result.tread_rear_mm = 0;
  } else {
    if (!treadOk(result.tread_front_mm)) result.tread_front_mm = 0;
    if (!treadOk(result.tread_rear_mm)) result.tread_rear_mm = 0;
  }
  const km = result.odometer_km;
  if (!result.odometer_visible || typeof km !== "number" || km <= 0 || km > 2_000_000) {
    result.odometer_visible = false;
    result.odometer_km = 0;
  }
  return result;
}
