// Nachbau von Selling.listing (Apps/Wiederwert/Sources/Selling.swift) mit den Funktionen der Belegregel aus dem Vermittler.
import { isBacked, materialHasBasis, safeDescription, safeHashtags, safeKind, safeTitle, type EvidenceInput } from "../src/recipes/resale.ts";

export type Strings = Record<string, string>;
export interface ExportCase {
  name: string; analysis: EvidenceInput & { price?: { currency?: string } }; confirmed: string[]; platform: "vinted" | "kleinanzeigen" | "ebay";
  price: number | null; shipping: "" | "ship" | "pickup" | "both";
  expect: { title?: string; text?: string; contains?: string[]; not_contains?: string[] };
}

/** Liest eine Localizable.strings-Datei ("schlüssel" = "wert";). */
export function parseStrings(source: string): Strings {
  const out: Strings = {};
  for (const m of source.matchAll(/^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)";/gmu)) {
    out[m[1]] = m[2].replace(/\\n/g, "\n").replace(/\\"/g, '"').replace(/\\\\/g, "\\");
  }
  return out;
}

const money = (price: number, currency: string) =>
  new Intl.NumberFormat("de-DE", { style: "currency", currency, maximumFractionDigits: 0 }).format(price);

/** Löst {{schlüssel}}, {{schlüssel|wert}}, {{schlüssel|@anderer.schlüssel}} und {{schlüssel|@price}} auf. */
export function resolve(template: string, strings: Strings, c: ExportCase): string {
  return template.replace(/\{\{([^|}]+)(?:\|([^}]*))?\}\}/g, (_, key: string, arg?: string) => {
    const format = strings[key];
    if (format === undefined) throw new Error(`Text fehlt: ${key}`);
    if (arg === undefined) return format;
    const value = arg === "@price" ? money(c.price ?? 0, c.analysis.price?.currency ?? "EUR") : arg.startsWith("@") ? strings[arg.slice(1)] : arg;
    if (value === undefined) throw new Error(`Text fehlt: ${arg}`);
    return format.replace("%@", value);
  });
}

function shorten(text: string, limit: number): string {
  const chars = [...text];
  if (chars.length <= limit) return text;
  const cut = chars.slice(0, limit).join("");
  const space = cut.lastIndexOf(" ");
  return space > limit / 2 ? cut.slice(0, space) : cut;
}

/** Wie Selling.withPrivateSale: Fehlt „Privatverkauf“ in der Beschreibung, hängt die App den Hinweis an. */
export function withPrivateSale(description: string, strings: Strings): string {
  const text = description.trim();
  const lower = text.toLowerCase();
  if (["privatverkauf", "privater verkauf", "von privat", "private sale", "private seller"].some((word) => lower.includes(word))) return text;
  return text === "" ? strings["listing.privateSale"] : `${text} ${strings["listing.privateSale"]}`;
}

/** Titel und Export-Text wie Selling.listing (ohne Paketzeile). */
export function exportText(c: ExportCase, strings: Strings): { title: string; text: string } {
  const a = c.analysis;
  const item = a.item ?? {};
  const confirmed = new Set(c.confirmed);
  const clean = (v?: string) => (v ?? "").trim();
  const t = (key: string, arg?: string) => (arg === undefined ? strings[key] : strings[key].replace("%@", arg));
  const unsure = new Set<string>();
  if (clean(item.brand) && (!isBacked(item.brand, a.evidence?.brand) || a.brand_confidence === "low")) unsure.add("brand");
  if (clean(item.size) && !isBacked(item.size, a.evidence?.size)) unsure.add("size");
  if (clean(item.material) && !materialHasBasis(a)) unsure.add("material");
  const include = (id: string, value: string | undefined, evidence: string | undefined) =>
    unsure.has(id) ? confirmed.has(id) && clean(value) !== "" : isBacked(value, evidence);
  const fallback = (text: string) => text || t("title.fallback");
  const title = shorten(fallback(safeTitle(a, clean(a.listing?.title) ? a.listing?.title : item.title, confirmed)), c.platform === "ebay" ? 80 : 60);
  const lines: string[] = [];
  if (clean(item.category)) lines.push(t("listing.f.kind", fallback(safeKind(a, confirmed))));
  if (include("brand", item.brand, a.evidence?.brand)) lines.push(t("listing.f.brand", clean(item.brand)));
  if (include("size", item.size, a.evidence?.size)) lines.push(t("listing.f.size", clean(item.size)));
  if (include("material", item.material, a.evidence?.material)) lines.push(t("listing.f.material", clean(item.material)));
  const grade = a.condition?.grade ?? "good";
  lines.push(t("listing.f.condition", t(`condition.${["new_with_tags", "very_good", "good", "fair", "poor"].includes(grade) ? grade : "good"}`)));
  const flaws = (a.condition?.flaws ?? []).map(clean).filter(Boolean);
  if (flaws.length > 0) lines.push(t("listing.f.flaws", flaws.join(", ")));
  if (c.shipping) lines.push(t(`listing.f.shipping.${c.shipping}`));
  if (c.price !== null && c.price > 0) lines.push(t("listing.f.price", money(c.price, a.price?.currency ?? "EUR")));
  const blocks = [withPrivateSale(safeDescription(a, confirmed), strings), lines.join("\n")];
  if (c.platform === "vinted") blocks.push(safeHashtags(a, confirmed).map((tag) => "#" + tag.split(" ").join("")).join(" "));
  return { title, text: blocks.filter(Boolean).join("\n\n") };
}
