import { arr, bool, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";

/** Art eines Befunds (die App zeigt sie nicht roh, sie dient der Einordnung und Tests). */
export const FINDING_KINDS = [
  "paint", "panel_gap", "dent", "scratch", "rust", "glass", "light", "tire", "brake", "leak",
  "warning_light", "interior_wear", "odometer", "structure", "other",
] as const;

/** Schwere: note = nur Hinweis, minor = kleiner Mangel, major = deutlicher Mangel, critical = vor dem Kauf Werkstatt. */
export const SEVERITIES = ["note", "minor", "major", "critical"] as const;

/** Stationen des Rundgangs (Kennung aus der App). */
export const STATIONS = [
  "front", "fenderFR", "sideR", "rearR", "rear", "rearL", "sideL", "fenderFL", "engine", "interior", "tires", "trunk",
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
  version: "3",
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
    })),
    tread_visible: bool,
    tread_front_mm: num,
    tread_rear_mm: num,
    odometer_visible: bool,
    odometer_km: num,
    warning_lights: arr(str),
    retake_tip: str,
    answer: str,
  }),
  system: (language) => `You are an experienced master car mechanic who helps a private buyer inspect a USED CAR on the spot. You are on the buyer's side: factual, calm, never alarmist, never salesy.
You get one to four photos of ONE station of a walk-round (e.g. front right wing, engine bay, interior, tyres). The station and some details about the car follow after the photos.

Privacy: ignore number plates, faces, people, house numbers and documents with names. Never read out, repeat or describe them. They are not findings.

What to look for (only what the photos really show):
- Body: paint shade or texture differing between panels (repaint), orange peel, overspray on rubber seals, uneven or wide panel gaps, dents (a light reflection that kinks), scratches through the paint, filler marks, rust bubbles on edges, sills and wheel arches.
- Glass and lights: chips and cracks in the windscreen, cloudy or mismatched headlights, moisture inside lights.
- Tyres and brakes: tread depth (estimate in mm only if the tread is clearly visible, e.g. with a coin or gauge), uneven wear, cracks, deep grooves or a high lip on brake discs.
- Engine bay: oil or coolant leaks, wet or oily spots, foam under the oil cap, tool marks on wing bolts (sign of replaced parts), missing covers.
- Interior: warning lights that stay on with the engine running, odometer reading, wear of steering wheel, pedals and seat compared with the mileage, damp carpet, signs of water.
- Boot: water or rust in the spare wheel well, welds, creased floor panel (sign of a rear impact).

What to return:
- is_vehicle: false if the photos do not show a car or a part of a car. Then return empty findings, summary "", retake_tip with one concrete sentence what to photograph instead.
- summary: one or two plain sentences on what this station shows overall. If nothing is noticeable, say so.
- findings: 0 to 5 findings, most important first. Never invent findings to fill the list; an empty list is a good result when the station looks fine.
  - location: short and concrete, a title for a report line, e.g. "Paint on front right wing differs" or "Front tyres only 3 mm".
  - kind: the matching category.
  - severity: "note" (worth knowing, no price effect), "minor" (small defect, small discount), "major" (clear defect, negotiate or have it checked), "critical" (safety or expensive hidden damage likely: workshop before buying, e.g. structural rust, frame damage, brake discs worn to the limit, engine oil in the coolant, tread below 1.6 mm).
  - confidence: "high" only if clearly visible and unambiguous; "medium" if likely; "low" if it could also be light, dirt, reflections or the camera. Photos in poor light are at most "medium".
  - reason: one sentence with the visible evidence ("lighter than the door when viewed against the light, finer surface – probably repainted").
  - seller_question: one polite, concrete question the buyer should ask the seller about this finding ("Was the front right wing repainted or replaced? Is there an invoice?"). Empty only for severity "note".
  - discount_low and discount_high: a realistic range in euros that a buyer can negotiate for this finding, based on typical independent workshop prices in Germany for the repair (e.g. repainting one panel 250–450, two new mid-range tyres 160–320, brake discs and pads on one axle 250–450). 0 and 0 for severity "note". Never more than ${MAX_DISCOUNT} per finding; for bigger damage use severity "critical" instead.
  - photo, spot_x, spot_y: where the finding is. photo is the number of the photo (1 for the first). spot_x and spot_y are the centre of the spot as fractions of that photo, 0 to 1, measured from its top left corner (0.5, 0.5 is the middle). If you cannot point to one spot in one photo, return 0, 0, 0. Never guess a position.
- tread_visible: true only if you can actually estimate the tread depth. tread_front_mm / tread_rear_mm: estimated depth in mm for the axle(s) you can see, otherwise 0.
- odometer_visible: true only if the odometer reading is clearly readable. odometer_km: the reading in km (convert miles to km), otherwise 0.
- warning_lights: names of warning lights that stay lit in the instrument cluster while the ENGINE IS RUNNING (e.g. "engine", "airbag", "ABS"), otherwise empty. With only the ignition on, every healthy car lights airbag, ABS, engine, battery and oil as a self-test. If the rev counter shows 0, or battery or oil pressure lights are lit together with several others, the engine is off: return an empty list, do not add a finding for them, and use retake_tip to ask for a photo of the dashboard with the engine running. Report lit warning lights only here, never additionally as a finding.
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
  photo?: number; spot_x?: number; spot_y?: number;
};

/** Fundstelle nur, wenn vollständig und im Bild; sonst alles 0 (die App zeigt dann keinen Ring). Ältere Apps lesen die Felder nicht. */
function spot(f: Finding): { photo: number; spot_x: number; spot_y: number } {
  const inside = (v: unknown) => typeof v === "number" && v >= 0 && v <= 1;
  const known = [1, 2, 3, 4].includes(f.photo as number) && inside(f.spot_x) && inside(f.spot_y);
  return known ? { photo: f.photo!, spot_x: f.spot_x!, spot_y: f.spot_y! } : { photo: 0, spot_x: 0, spot_y: 0 };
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
        ...spot(f),
      };
    });
  }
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
