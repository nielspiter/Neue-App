/**
 * Feste Preistabelle für Wiederwert (Rezept `resale`): Das Modell liefert nur Merkmale (Warengruppe, Preisklasse,
 * Zustand, Neupreis), die Spanne wird hier nach festen Regeln gerechnet. So kippt der Preis beim selben Foto nur,
 * wenn ein Merkmal kippt (Gegenprüfung 28./29.11.: bis 75 % Streuung bei freier Schätzung).
 *
 * Stand 29.11.2026, Fassung 5: Zellen mit Verkaufsdaten auf den Median aller drei Eichrunden gesetzt (Wert in Klammern im Kommentar
 * der Zeile), übrige Zellen wie Fassung 3. Kein Niveau-Faktor, kein Modell-Zuschlag mehr. Fassung 4 (Niveau 1,15, Spanne nach oben weiter, Zuschlag 1,5 für bekannte
 * Modelle) ist zurückgenommen: Die zählende Runde 3 an 10 neuen Teilen traf damit 1 von 10, 8 lagen zu hoch, alle bekannten
 * Modelle 2,3- bis 2,6-mal (3eas0q 2b6464d6). Ergebnis an neuen Teilen (Runden 2 und 3, Fassung 3): 6 von 20 in der Spanne.
 * Eine Zelle sagt den Preis eines einzelnen Teils nicht verlässlich voraus; die App nennt die Zahl deshalb einen groben Richtwert.
 * Abschläge für Kleinanzeigen und eBay sind ungeprüft.
 * Fassung 3: an eBay-Verkäufen geeicht (docs/qualitaet/Wiederwert/eichung-2026-11-29.md, 3eas0q 3971d476):
 * Schuhe No-Name 19, Blusen No-Name 6, Taschen Luxus 950, eigene Zeilen für Westen und Kinderjacken.
 * Fassung 2 (No-Name-Werte nach erster Messung angehoben: Jeans und Kleid lagen beide bei 4–9 €):
 * erste Fassung: geschätzte typische Verkaufspreise privater Gebraucht-Verkäufe in Deutschland
 * (Euro, guter gebrauchter Zustand) aus Erfahrungswerten und den Vergleichswerten im Soll. Das ist eine Schätzung,
 * keine Messung. Der Test-Strang eicht die Tabelle an von Hand nachgeschlagenen Verkaufspreisen; jede Änderung hier
 * mit Quelle und Datum in Apps/Wiederwert/SOLL.md eintragen.
 */

export const ITEM_GROUPS = [
  "tshirt_top", "shirt_blouse", "knitwear", "jeans_trousers", "dress_skirt", "jacket_coat", "vest", "blazer_suit",
  "sportswear", "sneakers_shoes", "boots", "bag", "small_accessory", "kids", "kids_outerwear", "other",
] as const;
export const PRICE_CLASSES = ["no_name", "fast_fashion", "mid", "premium", "designer", "luxury"] as const;

type Group = (typeof ITEM_GROUPS)[number];
type PriceClass = (typeof PRICE_CLASSES)[number];

/** Typischer Verkaufspreis in Euro bei gutem gebrauchtem Zustand: Warengruppe × Preisklasse. */
// Gemessene Zellen (Median der Verkaufs-Mediane aus den Runden 1–3, je Zelle 1–3 Suchen): shirt_blouse no_name 8 / mid 8,
// knitwear no_name 11 / fast_fashion 3, jeans_trousers no_name 12 / mid 29, dress_skirt no_name 11, jacket_coat no_name 35 / premium 31,
// vest mid 22, blazer_suit fast_fashion 12, sportswear no_name 5, sneakers_shoes no_name 24 / mid 43, boots premium 65,
// bag premium 55 / luxury 1.100, kids no_name 1, kids_outerwear no_name 6. Nicht monoton (z. B. Strick Fast Fashion unter No-Name):
// so verkauft es sich auf eBay, die Zahlen sind keine Vorhersage für ein einzelnes Teil.
export const TABLE: Record<Exclude<Group, "other">, Record<PriceClass, number>> = {
  //              no_name  fast   mid  premium designer luxury
  tshirt_top:     { no_name: 3, fast_fashion: 4, mid: 8, premium: 15, designer: 35, luxury: 90 },
  shirt_blouse:   { no_name: 8, fast_fashion: 6, mid: 8, premium: 20, designer: 45, luxury: 120 },
  knitwear:       { no_name: 11, fast_fashion: 3, mid: 15, premium: 30, designer: 60, luxury: 180 },
  jeans_trousers: { no_name: 12, fast_fashion: 8, mid: 29, premium: 30, designer: 60, luxury: 150 },
  dress_skirt:    { no_name: 11, fast_fashion: 9, mid: 15, premium: 30, designer: 70, luxury: 200 },
  jacket_coat:    { no_name: 35, fast_fashion: 18, mid: 35, premium: 31, designer: 150, luxury: 500 },
  // Westen und Daunenwesten: etwa 0,6 × Jacke (Eichung 29.11.: Daunenweste mid verkauft um 22 statt 35).
  vest:           { no_name: 8, fast_fashion: 11, mid: 22, premium: 42, designer: 90, luxury: 300 },
  blazer_suit:    { no_name: 8, fast_fashion: 12, mid: 25, premium: 45, designer: 100, luxury: 350 },
  sportswear:     { no_name: 5, fast_fashion: 7, mid: 12, premium: 20, designer: 40, luxury: 100 },
  sneakers_shoes: { no_name: 24, fast_fashion: 19, mid: 43, premium: 50, designer: 120, luxury: 300 },
  boots:          { no_name: 12, fast_fashion: 15, mid: 35, premium: 65, designer: 140, luxury: 400 },
  bag:            { no_name: 8, fast_fashion: 10, mid: 25, premium: 55, designer: 150, luxury: 1100 },
  small_accessory:{ no_name: 3, fast_fashion: 5, mid: 10, premium: 20, designer: 50, luxury: 150 },
  kids:           { no_name: 1, fast_fashion: 3, mid: 6, premium: 10, designer: 20, luxury: 60 },
  // Kinderjacken und -mäntel liegen deutlich über Kinder-Oberteilen (Eichung 29.11.: Median 6 €).
  kids_outerwear: { no_name: 6, fast_fashion: 6, mid: 12, premium: 20, designer: 40, luxury: 120 },
};

/** Spanne um den typischen Preis; bei unsicherer Marke oder Luxusverdacht breiter statt scheingenau. */
export const RANGE = { low: 0.75, high: 1.3 } as const;
export const RANGE_UNSURE = { low: 0.6, high: 1.5 } as const;

/** Zustand verschiebt den Preis. */
export const CONDITION_FACTOR: Record<string, number> = {
  new_with_tags: 1.3, very_good: 1.1, good: 1.0, fair: 0.75, poor: 0.5,
};

/** Anteil des Neupreises, den ein gebrauchtes Teil dieser Klasse typischerweise bringt. */
const NEW_PRICE_RATIO: Record<PriceClass, number> = {
  no_name: 0.25, fast_fashion: 0.2, mid: 0.3, premium: 0.35, designer: 0.4, luxury: 0.5,
};

/** Kleinanzeigen bringt nach Handeln meist etwas weniger, eBay liegt dazwischen. UNGEPRÜFT: geschätzte Abschläge, nicht geeicht. */
const MARKET_FACTOR: Record<string, number> = { vinted: 1, kleinanzeigen: 0.85, ebay: 0.95 };

/** Unter 30 auf ganze Euro, bis 100 auf 5er, darüber auf 10er. Nie unter 1. */
export function roundPrice(value: number): number {
  if (!Number.isFinite(value) || value <= 0) return 0;
  const step = value < 30 ? 1 : value < 100 ? 5 : 10;
  return Math.max(1, Math.round(value / step) * step);
}

/** Typischer Preis aus Tabelle, Zustand und (falls bekannt) Neupreis. `null` = nicht aus der Tabelle rechenbar. */
export function tablePrice(group: string, priceClass: string, grade: string, newPrice: number): number | null {
  const row = (TABLE as Record<string, Record<string, number>>)[group];
  const base = row?.[priceClass];
  if (!base) return null;
  let typical = base * (CONDITION_FACTOR[grade] ?? 1);
  const ratio = NEW_PRICE_RATIO[priceClass as PriceClass];
  if (newPrice > 0 && ratio) {
    // Neupreis mitteln, aber höchstens halbieren oder verdoppeln: ein falsch geschätzter Neupreis kippt die Zahl nicht.
    const fromNew = newPrice * ratio * (CONDITION_FACTOR[grade] ?? 1);
    typical = Math.min(Math.max((typical + fromNew) / 2, typical * 0.5), typical * 2);
  }
  return typical;
}

type Quote = { marketplace: string; low: number; typical: number; high: number; sell_days: number; note: string };
type Result = {
  is_fashion_item?: boolean;
  item_group?: string;
  price_class?: string;
  brand_confidence?: string;
  luxury_suspected?: boolean;
  new_price?: number;
  condition?: { grade?: string };
  price?: { low: number; typical: number; high: number; currency: string };
  markets?: Quote[];
};

/**
 * Nachschritt für das Rezept `resale`: ersetzt Spanne und Marktpreise durch die Tabellen-Rechnung.
 * Unverändert bleiben: abgelehnte Fotos, Warengruppe „other“ (Haushalt, Elektronik …, dort fehlt noch eine Tabelle)
 * und Antworten mit Preis 0 („Wert unklar, Fachleute fragen“). Nur Euro; andere Währungen bleiben bei der KI-Schätzung.
 */
export function finalizeResale(raw: unknown): unknown {
  const result = raw as Result;
  if (!result || typeof result !== "object") return raw;
  // Herkunft des Preises je Ergebnis (Astra-Urteil 2): Die App nennt „feste Tabelle“ nur, wenn die Zahl wirklich daher kommt.
  if (result.is_fashion_item === false || !result.price || result.price.high <= 0) return { ...result, price_source: "unclear" };
  if ((result.price.currency ?? "EUR").toUpperCase() !== "EUR") return { ...result, price_source: "model" };
  const tableRaw = tablePrice(result.item_group ?? "other", result.price_class ?? "", result.condition?.grade ?? "good", result.new_price ?? 0);
  if (tableRaw === null) return { ...result, price_source: "model" };

  // Unsichere Marke oder Luxus-Verdacht: breitere Spanne statt Scheingenauigkeit.
  // Bei No-Name ist „Marke unsicher“ der Normalfall und kein Grund für eine breitere Spanne.
  const unsure = (result.brand_confidence === "low" && result.price_class !== "no_name") || result.luxury_suspected === true;
  const { low: lowFactor, high: highFactor } = unsure ? RANGE_UNSURE : RANGE;
  // Ein erkanntes bekanntes Modell (known_model) hebt den Preis bewusst nicht: In Runde 3 lagen gerade diese Teile weit darüber.
  const typicalRaw = tableRaw;
  const typical = roundPrice(typicalRaw);
  const price = {
    low: Math.min(roundPrice(typicalRaw * lowFactor), typical),
    typical,
    high: Math.max(roundPrice(typicalRaw * highFactor), typical),
    currency: "EUR",
  };
  const markets = (result.markets ?? []).map((quote) => {
    const factor = MARKET_FACTOR[quote.marketplace] ?? 1;
    const t = roundPrice(typicalRaw * factor);
    return {
      ...quote,
      low: Math.min(roundPrice(typicalRaw * factor * lowFactor), t),
      typical: t,
      high: Math.max(roundPrice(typicalRaw * factor * highFactor), t),
    };
  });
  return { ...result, price, markets, price_source: "table" };
}

