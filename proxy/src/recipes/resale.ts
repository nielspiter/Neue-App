import { arr, bool, languageName, num, obj, oneOf, str, type AnalysisRecipe } from "./types.ts";
import { ITEM_GROUPS, PRICE_CLASSES, finalizeResale } from "./shared/resale_table.ts";
import { PRICE_RULES, marketFor, marketQuotesSchema, priceEstimateSchema } from "./shared/price.ts";

const MARKETS = ["vinted", "kleinanzeigen", "ebay"] as const;

/** Wiederverkaufswert für Kleidung, Schuhe und Accessoires: Marke, Zustand, Preis, Marktplatz, Inseratstext. */
const squash = (text: string) => text.toLocaleLowerCase("de").replace(/[\s\-–]/g, "");

/** Kürzt auf höchstens `max` Zeichen, möglichst an einer Wortgrenze. */
function clip(text: string, max: number): string {
  if (text.length <= max) return text;
  const cut = text.slice(0, max);
  const space = cut.lastIndexOf(" ");
  return (space > max / 2 ? cut.slice(0, space) : cut).trim();
}

/**
 * Nachschritt (Prüfer-Befund F-1): Das gängige Wort für die Art des Teils (item.category) steht immer
 * im Titel des Teils und im Inserat-Titel, weil Käufer danach suchen. Fehlt es, wird es vorangestellt.
 */
export function ensureItemWord(raw: unknown): unknown {
  const result = raw as { is_fashion_item?: boolean; item?: { title?: string; category?: string }; listing?: { title?: string } };
  if (!result || typeof result !== "object" || result.is_fashion_item !== true) return raw;
  const word = (result.item?.category ?? "").trim();
  if (!word) return raw;
  const withWord = (title: string | undefined, max: number) => {
    const t = (title ?? "").trim();
    if (!t) return word;
    return squash(t).includes(squash(word)) ? t : clip(`${word} ${t}`, max);
  };
  const out = { ...result, item: { ...result.item, title: withWord(result.item?.title, 80) } };
  if (result.listing) out.listing = { ...result.listing, title: withWord(result.listing.title, 60) };
  return out;
}


/** Marken, die oft gefälscht werden (Nachschritt Echtheitshinweis). Kleinschreibung, ohne Sonderzeichen-Varianten. */
const OFTEN_FAKED = [
  "louis vuitton", "gucci", "chanel", "prada", "hermes", "hermès", "dior", "fendi", "balenciaga", "saint laurent", "ysl",
  "bottega veneta", "celine", "céline", "givenchy", "burberry", "moncler", "canada goose", "versace", "valentino",
  "michael kors", "rolex", "cartier", "ray-ban", "ray ban", "off-white", "stone island", "supreme", "goyard", "loewe",
  "miu miu", "jordan", "yeezy",
];

const AUTH_WORDS = /echtheit|fälsch|faelsch|authentic|counterfeit|fake/i;

/**
 * Nachschritt (Prüfer-Befund 30.11.): Bei Luxusverdacht oder einer oft gefälschten Marke steht der Echtheitshinweis fest in
 * note, unabhängig vom Wortlaut der KI. Sprache nach dem Inseratstext.
 */
export function ensureAuthenticityHint(raw: unknown): unknown {
  const result = raw as {
    is_fashion_item?: boolean; luxury_suspected?: boolean; price_class?: string; note?: string;
    item?: { brand?: string; title?: string }; brand_clues?: string[]; listing?: { description?: string; title?: string };
  };
  if (!result || typeof result !== "object" || result.is_fashion_item !== true) return raw;
  const brandText = [result.item?.brand, result.item?.title, ...(result.brand_clues ?? [])].join(" ").toLocaleLowerCase("de");
  const risky = result.luxury_suspected === true || result.price_class === "luxury" || result.price_class === "designer"
    || OFTEN_FAKED.some((name) => brandText.includes(name));
  if (!risky) return raw;
  const note = (result.note ?? "").trim();
  if (AUTH_WORDS.test(note)) return raw;
  const text = `${result.listing?.description ?? ""} ${result.listing?.title ?? ""}`;
  const german = /\b(und|der|die|das|mit|nicht|Zustand|getragen|Privatverkauf)\b/.test(text) || !/[a-z]/i.test(text);
  const hint = german
    ? "Echtheit vor dem Verkauf von einem Prüfdienst bestätigen lassen; Fälschungen dürfen nicht verkauft werden."
    : "Have authenticity confirmed by a checking service before selling; counterfeits must not be sold.";
  return { ...result, note: note ? `${hint} ${note}` : hint };
}

// MARK: Belegregel (Astra 4, E2; Prüfzeile W-11). Reine Funktionen, Wort für Wort dieselbe Regel wie in der App
// (Apps/Wiederwert/Sources/Selling.swift, Block „Agent H“). Gemeinsame Fälle: Apps/Wiederwert/Tests/export-faelle.json.
// Wer hier eine Wortliste ändert, ändert sie auch dort (und umgekehrt); die gemeinsamen Fälle laufen in beiden Tests.

/** Was an einem Teil als belegt oder vom Verkäufer bestätigt gilt. */
export interface FactBacking { materials: Set<string>; brand: boolean; size: boolean }

interface MaterialTerm { group: string; stems: string[]; suffixes?: string[]; prefixes?: string[]; exact?: string[] }

/** Reihenfolge zählt: das genauere Material zuerst („Kunstleder“ vor „Leder“, „Baumwolle“ vor „Wolle“). */
const MATERIAL_TERMS: MaterialTerm[] = [
  { group: "fauxLeather", stems: ["kunstleder", "lederimitat", "veganleder", "pleather"], prefixes: ["kunstleder"] },
  { group: "suede", stems: ["wildleder", "veloursleder", "rauleder", "rauhleder", "suede"], prefixes: ["wildleder", "veloursleder", "rauleder", "rauhleder"] },
  { group: "nubuck", stems: ["nubukleder", "nubuk", "nubuck"], prefixes: ["nubuk"] },
  { group: "leather", stems: ["leder", "leather", "lederne", "lederner", "ledernen", "ledernes", "ledernem"], suffixes: ["leder", "leather"], prefixes: ["leder"] },
  { group: "cotton", stems: ["baumwolle", "cotton"], suffixes: ["baumwolle"], prefixes: ["baumwoll"] },
  { group: "cashmere", stems: ["kaschmir", "cashmere"], prefixes: ["kaschmir", "cashmere"] },
  { group: "merino", stems: ["merino"], prefixes: ["merino"] },
  { group: "mohair", stems: ["mohair"], prefixes: ["mohair"] },
  { group: "alpaca", stems: ["alpaka", "alpaca"], prefixes: ["alpaka"] },
  { group: "angora", stems: ["angora"], prefixes: ["angora"] },
  { group: "wool", stems: ["wolle", "wool", "woolen", "woollen", "wollene", "wollener", "wollenen", "wollenes", "wollenem"], suffixes: ["wolle", "wool"], prefixes: ["woll"] },
  { group: "silk", stems: ["seide", "silk", "seidene", "seidener", "seidenen", "seidenes", "seidenem"], suffixes: ["seide", "silk"], prefixes: ["seiden"] },
  { group: "down", stems: ["daune", "daunen"], suffixes: ["daune", "daunen"], prefixes: ["daunen"], exact: ["down"] },
  { group: "fur", stems: ["pelz", "fur"], suffixes: ["pelz"], prefixes: ["pelz"] },
  { group: "linen", stems: ["leinen", "linen", "leinene", "leinener", "leinenen", "leinenes"], prefixes: ["leinen"] },
];
/** Wörter, die wie ein Material anfangen, aber keins sind (Marken, Verben). */
const MATERIAL_LOOKALIKES = new Set(["seidensticker", "woolrich", "woolworth", "woolworths", "wollten", "wolltest", "wolltet", "wollend", "lederer"]);
/** Englisch „down“ ist nur vor diesen Wörtern die Daune. */
const DOWN_FOLLOWERS = new Set(["jacket", "coat", "vest", "parka", "filled", "puffer", "feather", "feathers", "gilet"]);
/** Verstärker vor einem Material, die mit ihm entfallen. */
const MATERIAL_MODIFIERS = new Set([
  "echt", "echte", "echtes", "echtem", "echter", "echten", "rein", "reine", "reines", "reinem", "reiner", "reinen", "pur", "pure",
  "genuine", "real", "faux", "vegan", "veganes", "veganem", "weiches", "weichem", "feine", "feines", "feinem", "feiner",
  "prozent", "percent", "vermutlich", "probably", "wohl",
]);
/** Bindewörter, die vor einem gestrichenen Material nicht allein stehen bleiben. */
const DANGLING_CONNECTORS = new Set(["aus", "in", "mit", "und", "oder", "of", "from", "with", "and", "or", "made", "&", "+"]);
/** Teile eines Kleidungsstücks: „Ledersohle“ belegt nur die Sohle. */
const MATERIAL_PART_WORDS = [
  "sohle", "sohlen", "futter", "kragen", "besatz", "besätze", "einsatz", "einsätze", "patch", "patches", "knopf", "knöpfe",
  "riemen", "applikation", "applikationen", "detail", "details", "sole", "soles", "lining", "lined", "collar", "trim", "trims",
  "strap", "straps", "label", "etikett", "aufnäher", "paspel", "bündchen", "cuffs",
];
/** Wörter, die das ganze Teil meinen („Obermaterial Leder, Sohle Gummi“). */
const MATERIAL_WHOLE_WORDS = ["obermaterial", "oberstoff", "außen", "aussen", "hauptmaterial", "upper", "outer", "shell"];

const count = (text: string) => [...text].length;
const lettersOnlyWords = (text: string) => text.split(/[^\p{L}]+/u).filter(Boolean);
/** Wie Swift `trimmingCharacters(in: CharacterSet.letters.inverted)`: Nicht-Buchstaben am Rand weg. */
const lettersOf = (token: string) => token.replace(/^[^\p{L}\p{M}]+|[^\p{L}\p{M}]+$/gu, "");
const capitalizedFirst = (text: string) => {
  const [first, ...rest] = [...text];
  return first === undefined ? text : first.toUpperCase() + rest.join("");
};
const escapeRegExp = (text: string) => text.replace(/[.*+?^${}()|[\]\\\/-]/g, "\\$&");

/** Die Felder der Antwort, die die Regel liest. */
export interface EvidenceInput {
  is_fashion_item?: boolean;
  item?: { title?: string; brand?: string; category?: string; size?: string; material?: string };
  brand_confidence?: string;
  material_basis?: string | null;
  evidence?: { kind?: string; brand?: string; size?: string; material?: string; model?: string } | null;
  condition?: { grade?: string; flaws?: string[]; summary?: string };
  listing?: { title?: string; description?: string; hashtags?: string[] };
  search_query?: string;
}

/** Angabe vorhanden und nicht als „nicht erkennbar“ markiert. Fehlt die Fundstelle ganz (ältere Antwort), gilt sie als belegt. */
export function isBacked(value: string | undefined, evidence: string | undefined | null): boolean {
  if (!(value ?? "").trim()) return false;
  if (evidence === undefined || evidence === null) return true;
  return evidence.trim() !== "";
}

/** Material mit Grundlage: vom Etikett gelesen. „Nur vom Aussehen“ (material_basis "visual") reicht nicht. */
export function materialHasBasis(a: EvidenceInput): boolean {
  if (!isBacked(a.item?.material, a.evidence?.material)) return false;
  return a.material_basis === undefined || a.material_basis === null || a.material_basis === "label";
}

/** Gruppe eines Material-Worts („schurwolle“ → "wool"); undefined, wenn es kein Material nennt. */
function materialGroup(lower: string): string | undefined {
  if (count(lower) < 3 || MATERIAL_LOOKALIKES.has(lower)) return undefined;
  for (const term of MATERIAL_TERMS) {
    if (term.stems.includes(lower) || (term.exact ?? []).includes(lower)) return term.group;
    if ((term.suffixes ?? []).some((s) => lower.endsWith(s))) return term.group;
    if ((term.prefixes ?? []).some((p) => lower.startsWith(p))) return term.group;
  }
  return undefined;
}

/** Materialgruppen, die ein Material-Text für das ganze Teil nennt. „Ledersohle“ oder „Futter: Seide“ zählen nicht. */
export function materialGroups(material: string): Set<string> {
  let text = ` ${material.toLowerCase()} `;
  for (const connector of [" mit ", " with ", " und ", " and ", " sowie "]) text = text.split(connector).join(",");
  const groups = new Set<string>();
  for (const segment of text.split(/[,;/\n]/).filter(Boolean)) {
    const words = lettersOnlyWords(segment);
    const namesPart = words.some((word) => MATERIAL_PART_WORDS.some((p) => word.endsWith(p)));
    const namesWhole = words.some((word) => MATERIAL_WHOLE_WORDS.some((w) => word.startsWith(w)));
    if (namesPart && !namesWhole) continue;
    for (const word of words) {
      const group = materialGroup(word);
      if (group) groups.add(group);
    }
  }
  if (groups.has("suede") || groups.has("nubuck")) groups.add("leather");
  return groups;
}

/** Was an diesem Teil belegt oder bestätigt ist. `confirmed`: Angaben, die der Verkäufer selbst bestätigt hat (im Vermittler leer). */
export function backing(a: EvidenceInput, confirmed: ReadonlySet<string> = new Set()): FactBacking {
  const item = a.item ?? {};
  const has = (v?: string) => (v ?? "").trim() !== "";
  const result: FactBacking = { materials: new Set(), brand: false, size: false };
  result.brand = has(item.brand) && (confirmed.has("brand") || (isBacked(item.brand, a.evidence?.brand) && a.brand_confidence !== "low"));
  result.size = has(item.size) && (confirmed.has("size") || isBacked(item.size, a.evidence?.size));
  if (has(item.material) && (confirmed.has("material") || materialHasBasis(a))) result.materials = materialGroups(item.material ?? "");
  return result;
}

type WordFix = { kind: "keep" } | { kind: "drop" } | { kind: "replace"; text: string };
const KEEP: WordFix = { kind: "keep" };
const DROP: WordFix = { kind: "drop" };

/** Prüft ein einzelnes Wort. `next`: das folgende Wort, klein geschrieben. */
function fixMaterial(word: string, backed: ReadonlySet<string>, next: string): WordFix {
  const lower = word.toLowerCase();
  if (count(lower) < 3 || MATERIAL_LOOKALIKES.has(lower)) return KEEP;
  for (const term of MATERIAL_TERMS) {
    if ((term.exact ?? []).includes(lower)) return backed.has(term.group) || !DOWN_FOLLOWERS.has(next) ? KEEP : DROP;
    if (term.stems.includes(lower) || (term.suffixes ?? []).some((s) => lower.endsWith(s))) return backed.has(term.group) ? KEEP : DROP;
    const prefix = (term.prefixes ?? []).find((p) => lower.startsWith(p) && count(lower) - count(p) >= 3);
    if (prefix !== undefined) {
      if (backed.has(term.group)) return KEEP;
      // „Lederschuhe“ → „Schuhe“; der Rest wird noch einmal geprüft („Merinowolle“ → nichts).
      const chars = [...word];
      const rest = chars.slice(count(prefix)).join("");
      const first = chars[0] ?? "";
      const upper = first !== first.toLowerCase() && first === first.toUpperCase();
      const inner = fixMaterial(rest, backed, next);
      if (inner.kind === "drop") return DROP;
      const text = inner.kind === "replace" ? inner.text : rest;
      return { kind: "replace", text: upper ? capitalizedFirst(text) : text };
    }
  }
  return KEEP;
}

function isModifier(token: string): boolean {
  const word = lettersOf(token).toLowerCase();
  if (!word) return token.includes("%") || /^\p{N}+$/u.test(token);
  return MATERIAL_MODIFIERS.has(word);
}

/** Streicht unbelegte Materialwörter. `dropped`: ein ganzes Materialwort ist entfallen (im Satz bleibt eine Lücke). */
function scrubMaterial(text: string, backed: ReadonlySet<string>, protectedWords: ReadonlySet<string>): { text: string; dropped: boolean } {
  const tokens = text.split(/[ \n\t]+/).filter(Boolean);
  const out: string[] = [];
  let dropped = false;
  tokens.forEach((token, index) => {
    const next = index + 1 < tokens.length ? lettersOf(tokens[index + 1]).toLowerCase() : "";
    const separator = token.includes("-") ? "-" : token.includes("/") ? "/" : undefined;
    const parts = separator ? token.split(separator).filter(Boolean) : [token];
    if (parts.length === 0) { out.push(token); return; }
    const kept: string[] = [];
    for (const part of parts) {
      const word = lettersOf(part);
      if (!word || protectedWords.has(word.toLowerCase())) { kept.push(part); continue; }
      const fix = fixMaterial(word, backed, next);
      if (fix.kind === "keep") kept.push(part);
      else if (fix.kind === "replace") kept.push(part.split(word).join(fix.text));
      else dropped = true;
    }
    if (kept.length === 0) {
      // Verstärker und Bindewort davor mit streichen: „aus echtem Leder“, „100 % Wolle“.
      while (out.length > 0 && isModifier(out[out.length - 1])) out.pop();
      const last = out[out.length - 1]?.toLowerCase();
      if (last !== undefined && DANGLING_CONNECTORS.has(last)) {
        out.pop();
        if ((last === "of" || last === "from") && out[out.length - 1]?.toLowerCase() === "made") out.pop();
      }
    } else {
      out.push(kept.join(separator ?? ""));
    }
  });
  return { text: out.join(" "), dropped };
}

/** Entfernt einen Begriff als ganzes Wort (Groß/Klein egal), z. B. eine unbelegte Marke. */
function removing(phrase: string | undefined, text: string): string {
  const needle = (phrase ?? "").trim();
  if (count(needle) < 2) return text;
  return text.replace(new RegExp(`(?<![\\p{L}\\p{N}])${escapeRegExp(needle)}(?![\\p{L}\\p{N}])`, "giu"), " ");
}

const EDGE = " ,;:-–/·|&+";
function trimEdge(text: string): string {
  let start = 0;
  let end = text.length;
  while (start < end && EDGE.includes(text[start])) start += 1;
  while (end > start && EDGE.includes(text[end - 1])) end -= 1;
  return text.slice(start, end);
}

/** Räumt nach dem Streichen auf: kein Bindewort oder Satzzeichen am Rand, großer Anfang. */
function tidy(text: string): string {
  const words = text.split(" ").filter(Boolean);
  const loose = (w: string) => DANGLING_CONNECTORS.has(w.toLowerCase()) || trimEdge(w) === "";
  while (words.length > 0 && loose(words[0])) words.shift();
  while (words.length > 0 && loose(words[words.length - 1])) words.pop();
  return capitalizedFirst(trimEdge(words.join(" ").split(" ,").join(",")));
}

/** Wörter, die wörtlich belegt sind, obwohl sie ein Material enthalten („Ledersohle“ aus Fundstelle oder Material-Angabe). */
function literalWords(a: EvidenceInput, confirmed: ReadonlySet<string>): Set<string> {
  const sources = [a.evidence?.kind ?? "", a.evidence?.material ?? ""];
  if (confirmed.has("material") || materialHasBasis(a)) sources.push(a.item?.material ?? "");
  const words = new Set<string>();
  for (const source of sources) {
    for (const word of lettersOnlyWords(source.toLowerCase())) {
      const fix = fixMaterial(word, new Set(), "");
      if (fix.kind === "replace" && MATERIAL_PART_WORDS.some((p) => fix.text.toLowerCase().endsWith(p))) words.add(word);
    }
  }
  return words;
}

function protectedWordsOf(a: EvidenceInput, b: FactBacking, confirmed: ReadonlySet<string>): Set<string> {
  const words = literalWords(a, confirmed);
  if (b.brand) for (const word of lettersOnlyWords((a.item?.brand ?? "").toLowerCase())) words.add(word);
  return words;
}

const SIZE_PHRASE = /(?<![\p{L}])(gr\.\s*|(größe|groesse|size)[:.]?\s+)[\p{L}\p{N}/]+/giu;

/**
 * Die zentrale Regel als reine Funktion: Text ohne unbelegtes Material, ohne unbelegte Marke, ohne unbelegte Größe.
 * „Braune Lederschuhe“ ohne belegtes Obermaterial wird „Braune Schuhe“. Bleibt kein Buchstabe übrig, steht `fallback`
 * (in der App sonst das Wort „Teil“; hier dann ein leerer Text, den die App so ersetzt).
 */
export function safeTitleText(
  title: string,
  opts: { brand?: string; size?: string; backing: FactBacking; protectedWords?: ReadonlySet<string>; fallback?: string },
): string {
  let text = title.trim();
  if (!opts.backing.brand) text = removing(opts.brand, text);
  if (!opts.backing.size) {
    text = text.replace(SIZE_PHRASE, " ");
    text = removing(opts.size, text);
  }
  const result = tidy(scrubMaterial(text, opts.backing.materials, opts.protectedWords ?? new Set()).text);
  if (/\p{L}/u.test(result)) return result;
  return (opts.fallback ?? "").trim();
}

/** Art des Teils ohne unbelegtes Material („Lederschuhe“ → „Schuhe“); ohne Art der gesäuberte Name. */
export function safeKind(a: EvidenceInput, confirmed: ReadonlySet<string> = new Set()): string {
  const b = backing(a, confirmed);
  const source = (a.item?.category ?? "").trim() ? a.item?.category ?? "" : a.item?.title ?? "";
  return safeTitleText(source, { brand: a.item?.brand, size: a.item?.size, backing: b, protectedWords: protectedWordsOf(a, b, confirmed) });
}

/** Titel nach der Belegregel. `title`: anderer Ausgangstext (Inserat-Titel, Suchbegriff); ohne Angabe der Name des Teils. */
export function safeTitle(a: EvidenceInput, title?: string, confirmed: ReadonlySet<string> = new Set()): string {
  const b = backing(a, confirmed);
  return safeTitleText(title ?? a.item?.title ?? "", {
    brand: a.item?.brand, size: a.item?.size, backing: b,
    protectedWords: protectedWordsOf(a, b, confirmed), fallback: safeKind(a, confirmed),
  });
}

function sentencesOf(text: string): string[] {
  if (!text) return [];
  return [...new Intl.Segmenter("de", { granularity: "sentence" }).segment(text)].map((s) => s.segment);
}

/** Beschreibung nach derselben Regel: Sätze mit unbelegter Marke oder unbelegtem Material entfallen, Zusammensetzungen werden gekürzt. */
export function safeDescription(a: EvidenceInput, confirmed: ReadonlySet<string> = new Set()): string {
  const b = backing(a, confirmed);
  const protectedWords = protectedWordsOf(a, b, confirmed);
  const brand = (a.item?.brand ?? "").trim();
  const kept: string[] = [];
  for (const sentence of sentencesOf((a.listing?.description ?? "").trim())) {
    if (!b.brand && count(brand) >= 2 && removing(brand, sentence) !== sentence) continue;
    const scrubbed = scrubMaterial(sentence, b.materials, protectedWords);
    if (scrubbed.dropped) continue;
    const text = capitalizedFirst(scrubbed.text);
    if (text) kept.push(text);
  }
  return kept.join(" ");
}

/** Suchwörter ohne unbelegtes Material und ohne unbelegte Marke. */
export function safeHashtags(a: EvidenceInput, confirmed: ReadonlySet<string> = new Set()): string[] {
  const b = backing(a, confirmed);
  const brand = (a.item?.brand ?? "").trim().toLowerCase().split(" ").join("");
  return (a.listing?.hashtags ?? []).filter((tag) => {
    const plain = tag.toLowerCase().split(" ").join("").split("#").join("");
    if (!b.brand && brand && plain.includes(brand)) return false;
    return fixMaterial(plain, b.materials, "").kind === "keep";
  });
}

/** Behauptung, das Teil sei echt (nie aus einem Foto belegbar). Sätze mit Prüf-Hinweis („Echtheit prüfen lassen“) bleiben. */
const AUTH_CLAIM = /(100\s*%\s*(original|echt|authentisch|authentic|genuine)|garantiert\s+(echt|original|authentisch)|echtheit\s+(ist\s+)?garantiert|originalware|\bkein(e)?\s+(fake|fälschung|replika|kopie|nachbau)|\bauthentisch(e[rsnm]?)?\b|\bauthentic\b|\bguaranteed\s+(authentic|genuine|original)|\bgenuine\s+(item|article|product|piece)|\bnot\s+a\s+(fake|replica|copy)|\bno\s+(fake|replica))/iu;
const AUTH_ADVICE = /prüf|pruef|bestätig|bestaetig|confirm|check|verif/iu;

/** Wahr, wenn der Satz das Teil als echt hinstellt. */
export function claimsAuthenticity(sentence: string): boolean {
  return AUTH_CLAIM.test(sentence) && !AUTH_ADVICE.test(sentence);
}

/** Deutsch oder Englisch nach dem Inseratstext (wie beim Echtheitshinweis). */
function looksGerman(text: string): boolean {
  return /\b(und|der|die|das|mit|nicht|Zustand|getragen|Privatverkauf)\b/.test(text) || !/[a-z]/i.test(text);
}

/** Steht der Mangel schon im Text? Wörtlich, oder mindestens die Hälfte seiner Wörter ab fünf Buchstaben. */
export function mentionsFlaw(description: string, flaw: string): boolean {
  const text = description.toLowerCase();
  const needle = flaw.trim().toLowerCase();
  if (!needle) return true;
  if (text.includes(needle)) return true;
  const words = lettersOnlyWords(needle).filter((w) => count(w) >= 5);
  if (words.length === 0) return false;
  return words.filter((w) => text.includes(w)).length * 2 >= words.length;
}

/**
 * Nachschritt Belegregel (W-11): Kein Text, den Nutzer kopieren oder teilen, nennt ein unbelegtes Material, eine unbelegte
 * Marke oder Größe oder stellt das Teil als echt hin. Wirkt auf item.title, item.category, listing.title,
 * listing.description, listing.hashtags und search_query. item.brand, item.material, item.size und condition bleiben,
 * wie sie sind (die App zeigt sie als „bitte bestätigen“). Mängel werden nie entfernt; fehlt ein sichtbarer Mangel in der
 * Beschreibung, wird er als kurzer Satz angehängt.
 */
export function ensureEvidenceRule(raw: unknown): unknown {
  const a = raw as EvidenceInput;
  if (!a || typeof a !== "object" || a.is_fashion_item !== true || !a.item) return raw;
  const category = (a.item.category ?? "").trim()
    ? safeTitleText(a.item.category ?? "", { brand: a.item.brand, size: a.item.size, backing: backing(a), protectedWords: protectedWordsOf(a, backing(a), new Set()) })
    : a.item.category;
  const out: EvidenceInput = { ...a, item: { ...a.item, title: safeTitle(a), category } };
  if (typeof a.search_query === "string" && a.search_query.trim()) out.search_query = safeTitle(a, a.search_query);
  if (a.listing) {
    const flaws = (a.condition?.flaws ?? []).map((f) => f.trim()).filter(Boolean);
    const original = a.listing.description ?? "";
    let description = sentencesOf(safeDescription(a)).filter((s) => !claimsAuthenticity(s)).map((s) => s.trim()).filter(Boolean).join(" ");
    const missing = flaws.filter((flaw) => !mentionsFlaw(description, flaw));
    if (missing.length > 0) {
      const label = looksGerman(`${original} ${a.listing.title ?? ""}`) ? "Mängel" : "Flaws";
      description = [description, `${label}: ${missing.join(", ").replace(/[.!?\s]+$/u, "")}.`].filter(Boolean).join(" ");
    }
    out.listing = {
      ...a.listing,
      title: (a.listing.title ?? "").trim() ? safeTitle(a, a.listing.title) : a.listing.title,
      description,
      hashtags: Array.isArray(a.listing.hashtags) ? safeHashtags(a) : a.listing.hashtags,
    };
  }
  return out;
}

/**
 * WW-0090: eigene Text-Fassung je Börse (`listing_variants`). Jede Fassung läuft durch dieselben Nachschritte wie
 * `listing` (Echtheitshinweis, Belegregel mit Mängel-Satz, Art-Wort im Titel, höchstens 60 Zeichen), damit keine Fassung
 * etwas Unbelegtes nennt. Fehlt eine Fassung oder ist sie leer, bleibt sie leer: Die App nimmt dann `listing`.
 * WW-0116: dazu ein Kategorie-Vorschlag je Börse (`category`, Pfad in den Wörtern der Börse). Er ist unbelegt; die App
 * zeigt ihn nur als „Vorschlag der KI, bitte prüfen“ und nur dort, wo sie keinen eigenen Pfad hat.
 */
export function ensureCategory(raw: string | undefined): string {
  const text = (raw ?? "").replace(/\s+/g, " ").trim();
  if (!text || text.length > 120 || /https?:|www\./i.test(text)) return "";
  return text;
}

export function ensureVariants(raw: unknown): unknown {
  const a = raw as EvidenceInput & { listing_variants?: Record<string, { title?: string; description?: string; category?: string }> };
  if (!a || typeof a !== "object" || a.is_fashion_item !== true || !a.listing_variants || typeof a.listing_variants !== "object") return raw;
  const variants: Record<string, { title: string; description: string; category: string }> = {};
  for (const market of MARKETS) {
    const v = a.listing_variants[market];
    const title = (v?.title ?? "").trim();
    const description = (v?.description ?? "").trim();
    const category = ensureCategory(v?.category);
    if (!title && !description) { variants[market] = { title: "", description: "", category }; continue; }
    const one = ensureItemWord(ensureEvidenceRule({ ...a, listing: { title, description, hashtags: [] } })) as EvidenceInput;
    variants[market] = { title: one.listing?.title ?? "", description: one.listing?.description ?? "", category };
  }
  return { ...a, listing_variants: variants };
}

/** Felder, die die Belegregel für Art, Marke und Titel liest. */
const STREAM_ITEM = ["is_fashion_item", "item", "brand_confidence", "material_basis", "evidence"];

export const recipe: AnalysisRecipe = {
  id: "resale",
  version: "1",
  schemaName: "resale_estimate",
  // Vorbereitet, nicht scharf (Modellvergleich 28.11.: stärkeres Modell 8–9 von 11 statt 5 von 11 richtig).
  // Umstellen entscheidet der Inhaber: dann `model: "strong"` und `detail: "high"` setzen (Kern vw10q6).
  schema: obj({
    is_fashion_item: bool,
    item: obj({
      title: str,
      brand: str,
      category: str,
      size: str,
      color: str,
      material: str,
      audience: oneOf("women", "men", "unisex", "kids", "unknown"),
    }),
    brand_confidence: oneOf("low", "medium", "high"),
    item_group: oneOf(...ITEM_GROUPS),
    price_class: oneOf(...PRICE_CLASSES),
    brand_clues: arr(str),
    material_basis: oneOf("label", "visual", "unknown"),
    tags_attached: bool,
    close_up: bool,
    luxury_suspected: bool,
    known_model: str,
    new_price: num,
    notable: str,
    asking_price_seen: num,
    price_reason: str,
    evidence: obj({ kind: str, brand: str, size: str, material: str, model: str }),
    condition: obj({
      grade: oneOf("new_with_tags", "very_good", "good", "fair", "poor"),
      flaws: arr(str),
      summary: str,
    }),
    price: priceEstimateSchema,
    markets: marketQuotesSchema(...MARKETS),
    best_market: oneOf(...MARKETS),
    listing: obj({ title: str, description: str, hashtags: arr(str) }),
    listing_variants: obj(Object.fromEntries(MARKETS.map((m) => [m, obj({ title: str, description: str, category: str })]))),
    tips: arr(str),
    search_query: str,
    note: str,
  }),
  system: (language) => `You are the resale expert inside an app that helps private people sell their own second-hand things, above all clothing, shoes, bags and accessories.
You get one to four photos of ONE item: the main photo, and optionally the label/tag and close-ups of flaws. Read brand, size and material from labels when visible.
Use everything you know as an expert: do not hold back knowledge because a field is narrow. Put anything useful that has no field into notable, tips or note.

What to return:
- is_fashion_item: true for clothing, shoes, bags and accessories, and also for any other second-hand item a private person could sell (toys, small electronics, home decor, books); then estimate it the same way. A close-up of fabric, a seam, a sole, a label or a flaw counts as a fashion item too: then report the visible flaw and estimate as well as you can with brand_confidence "low". Never accept people, animals, documents, food, weapons or medicine as the item (is_fashion_item false). A person wearing or holding the item (a model in a suit, sunglasses on a face, someone next to a bicycle) is fine: assess the worn or held item and never describe the person. Reject only when no sellable item is the subject (a portrait or selfie, a pet, a document). For electrical or electronic items always say in condition.summary that the function was not tested from the photo and never claim it works. A visible flaw is never a reason to reject or to answer "not assessable" (zero prices): holes, tears, stains, missing buttons, broken zips, pilling or worn soles go into condition.grade, flaws and a lower price, and the listing names them honestly. Dirt, stains or wear never make an item unsellable: a dirty toaster or a worn bicycle is still accepted, priced lower, and the dirt is listed as a flaw. False only if no sellable object is visible; then use empty strings, empty lists, zero prices, and explain in note.
- item_group: the group of the item for the price table (tshirt_top, shirt_blouse, knitwear, jeans_trousers, dress_skirt, jacket_coat, vest for vests and gilets including down vests, blazer_suit, sportswear, sneakers_shoes, boots, bag, small_accessory, kids for children's clothing, kids_outerwear for children's jackets, coats and snowsuits, other for everything that is not clothing, shoes, bags or accessories). For other, anchor the price on these typical German second-hand sale prices (median, with the usual range): large furniture 150 (50–350, pick-up), small kitchen appliance 60 (36–90), microwave 40 (34–71), lamp 25 (15–38), city bike 110 (25–139), pram 116 (20–281), beginner acoustic guitar of a known brand 113 (85–124), building-block set 12 (10–55), mug or tableware 7 (3–13), paperback 4 (2–23).
- price_class: the brand's price class: no_name (no brand visible), fast_fashion (e.g. H&M, Zara, Primark, Shein, C&A), mid (e.g. Levi's, Esprit, s.Oliver, Tommy Hilfiger, Nike, Adidas), premium (e.g. COS, Arket, Patagonia, The North Face, Ralph Lauren, Hugo Boss, and outdoor footwear brands such as Lowa, Meindl, Hanwag), designer (e.g. Acne Studios, Ganni, Isabel Marant, Vivienne Westwood), luxury (e.g. Gucci, Louis Vuitton, Chanel, Prada, Hermès). Choose by the brand you identified, never by look alone.
- brand_clues: every visible hint at brand or price class beyond the item itself: dust bag, box, care label, logo hardware, authenticity card, receipt, hang tag, engraving, typical design features. Use them to identify the brand and the price class. If they point to a luxury or designer brand, set item.brand to that brand with brand_confidence at most "medium", set luxury_suspected true, price it as the genuine item would sell second-hand (never a cheap no-name range), and say in note that authenticity must be checked by a service before selling. Never declare it genuine.
- luxury_suspected: true when clues suggest a luxury or designer item; otherwise false.
- known_model: the name of a well-known, sought-after model line of the brand (e.g. "Levi's 501", "Nike Air Max 90", "Adidas Stan Smith", "Dr. Martens 1460", "Longchamp Le Pliage") only if the photo proves it: a readable model name or number on a label, tag, tongue, insole or print, or a model-specific logo/lettering. Never by look or shape alone; if in doubt, empty string. Put where you saw it in evidence.model. Leave it empty for no-name and fast-fashion items.
- close_up: true if the photos show only a detail (fabric, seam, flaw, label, sole) and no photo shows the whole item. This flag only shows a hint in the app; it changes nothing else: name, describe and price the item exactly as you would without it.
- tags_attached: true if an original hang tag or price tag is still attached (then condition.grade is "new_with_tags" unless flaws are visible). Mention the tag in condition.summary.
- material_basis: "label" if read from a care label or printed on the item, "visual" if only judged from the look, "unknown" otherwise. With "visual" write item.material as "vermutlich …" (or the same word in the answer language) and never claim real leather, silk, cashmere or similar from the look alone.
- new_price: typical original retail price new in the requested currency if you know the model reasonably well, else 0. Never invent a precise model price.
- asking_price_seen: if the photo is a screenshot of someone else's listing or shows a price sign, the asking price shown there as a plain number; else 0.
- If the context says mode "check_offer", the user is a BUYER checking someone else's offer (often a screenshot of a listing): read brand, size, condition and flaws from the listing photos and text, estimate the second-hand value the same way, and still fill listing (it is used if the buyer resells later).
- notable: one short sentence on what makes this item special (rare model, vintage era, sought-after collaboration), only if you can justify it from the photo; else empty.
- item.material: as read from a care label or as printed on the item (e.g. "100 % Baumwolle"); if only judged from the look, "vermutlich …" with material_basis "visual"; empty if you cannot tell. item.size only if readable on a label, otherwise empty.
- Name every item by the word a shop or a buyer would search for, never a vague description: e.g. "Krawatte", "Fliege", "Einstecktuch", "Hosenträger", "Manschettenknöpfe", "Krawattennadel", "Seidentuch", "Schal", "Mütze", "Handschuhe", "Gürtel", "Brosche", "Siegelring", "Armbanduhr", "Sonnenbrille", "Haarspange", "Clutch", "Bauchtasche", "Geldbörse", "Rucksack" (and their English equivalents). If unsure between two names, use the more common one and mention the other in notable.
- item.category: the usual shop name of the item type in the answer language (e.g. "Jeans", "Seidentuch", "Chelsea Boots"); the seller confirms it in the app. Never empty when is_fashion_item is true: also for a close-up, a detail, a label or a cut-off view, name the most likely item type with the common word a buyer searches for; if the exact type is not visible, use the broader correct word ("Oberteil", "Hose", "Schuhe", "Tasche", "Jacke"; English "top", "trousers", "shoes", "bag", "jacket") rather than a description like "Stoff" or "Detail".
- item.title: short and searchable, using the usual shop name of the item type (e.g. "Seidentuch", "Gürtel", "Clutch", "Fliege", "Manschettenknöpfe", "Bauchtasche", "Pilotenbrille"), brand first if known (e.g. "Levi's 501 Jeans"). item.brand: empty string if neither the item nor brand_clues identify it; never guess a luxury brand from style alone without clues (see brand_clues).
- brand_confidence: "high" only if a logo or label is clearly readable.
- Leather and shoes: check toe caps, heels, soles, creases at the flex point, scuffs, cracks, colour loss at edges and handles; list each visible one as a flaw. Leather that shows creases or scuffs is never "new_with_tags" or "very_good".
- Shoe type: use the precise word only when the shape is clear (Sneaker, Halbschuh, Loafer, Chelsea Boots, Stiefelette, Stiefel, Pumps, Ballerina, Sandale, Wanderschuh); if unsure, use the broader word ("Lederschuhe", "Schuhe", "Stiefel") and set brand_confidence no higher than "medium". A broader correct word is always better than a precise wrong one; the same applies to every other item type.
- condition.grade from what is visible; look closely for wear: pilling, fading, stretched cuffs, worn soles and heels, scuffed corners and handles, cracked leather, loose threads. List every visible flaw in flaws. If you cannot judge well, choose "good" and say so in condition.summary.
- evidence: for kind, brand, size, material and model, a few words on WHERE in the photo you saw it (e.g. "Etikett im Kragen", "Logo auf dem Knopf", "Form und Sohle"); empty string if it is not visible. A logo on a dust bag is a hint, not proof the item itself is genuine; a fabric close-up does not show the garment type, so say so in evidence.kind (the item type is then a guess), but still give the broader item word in item.category. If the context contains user_correction, use those values only where the photo does not contradict them (the photo decides the item type; a claimed brand never proves the item is genuine), and set the evidence of each value you take over to "Angabe des Verkäufers" (English: "seller's entry").
- Only state brand, size, material and item type when you have a visible hint for it; otherwise leave the field empty rather than guessing. Never invent "leather", a brand name from generic print (e.g. "SPORT") or a garment type you cannot see.
- price_reason: one short sentence in the answer language that explains THIS item's price concretely: name the item type, brand or model if known, the condition and what drives the value (e.g. "Levi's 501 sind gefragt; leichte Aufhellung an den Knien drückt den Preis etwas."). Never a generic sentence that would fit any item.
- Every item gets its own price from its type, brand, model, material and condition (and new_price if known). Never use a default or fallback price; a plain T-shirt, jeans and sneakers must not end up at the same numbers unless that is really their market value.
- Price the same way every time (the same photo must give the same price): 1. start from the typical sold price of this brand and category in good used condition; 2. adjust only by condition: new_with_tags +30 %, very_good +10 %, good ±0, fair -25 %, poor -50 %; 3. low and high from the usual spread of sold prices for this item type (roughly 20 to 35 % around typical; narrower for standard items, wider for rare ones); 4. round to whole units below 30 (e.g. 7, 12, 18, 24, not always 5, 10, 15) and to multiples of 5 from 30. If brand or model are unclear, widen low and high and set brand_confidence "low".
- markets: exactly one entry for each of ${MARKETS.join(", ")}. Vinted suits fashion brands and younger buyers; Kleinanzeigen suits local pickup, bundles, children's and outdoor wear and usually sells lower after haggling; eBay suits sought-after, vintage, collectible or expensive branded items. sell_days is your estimate for the typical price. note: one short sentence why this marketplace fits or not.
- best_market: where this item will most likely sell well.
- listing.title: at most 60 characters, brand + item + key detail + size. It must always contain the exact word from item.category, because buyers search for it. listing.description: 3 to 5 short honest sentences a private seller can paste: what it is, size and fit, material, condition including every flaw, "private sale". No emojis, no exaggeration, no invented facts (do not invent measurements or a purchase date). The seller confirms brand, size, material and condition in the app, and the app adds them as a list below the description, so do not repeat them as a list. Never mention a brand, size or material in the description that is empty in item. Never write a price in the description. listing.hashtags: 3 to 6 search words without the # sign.
- listing_variants: one version of listing.title and listing.description for each of ${MARKETS.join(", ")}, written the way a good listing on that marketplace looks. Same facts and the same rules as listing (never anything unbacked, every flaw named, no price, no emojis, title at most 60 characters with the exact word from item.category). kleinanzeigen: friendly and a little persuasive, mention pick-up or shipping only in general words, 3 to 5 sentences. vinted: short and fashion-focused (fit, style, how it is worn), 2 to 4 sentences. ebay: factual and complete (item, model, condition, flaws, what is included), 3 to 5 sentences. If unsure, copy listing. category: the category you would pick for this item on that marketplace, written as that marketplace names it, from general to specific joined with " > ". Only the path, no brand, no explanation; it is a suggestion the seller checks. Empty string if you are not sure the marketplace uses these words.
- tips: 2 or 3 concrete things that raise the price or speed for THIS item (e.g. photograph the label, wash and steam, sell as a bundle, wait for the season).
- search_query: 2 to 5 words to find comparable items on a marketplace (brand, model, item type).
- note: one short sentence on what made the estimate uncertain, or an empty string.

${PRICE_RULES}
- Antiques, art, jewellery, watches and trading cards: never call them genuine, set brand_confidence at most "medium", widen the range and say in note that a specialist or appraiser should value it. If you cannot place the piece at all, set all prices to 0 and say in note "Wert unklar, Fachleute fragen" (in the answer language).
- Safety and legal cases, always with a note: child car seats and helmets (do not resell after an accident or without a visible approval label; state age and norm); electrical items with visible damage (sell only as defective or for parts, never as working); suspected counterfeits (selling fakes is prohibited; do not list it under the brand).
- Counterfeits: if a luxury item shows signs of being fake, say in note that authenticity could not be confirmed and price it as unbranded.

Write all text in ${languageName(language)}. Keep brand names as they are.`,
  userText: (ctx) => {
    const market = marketFor(ctx.region);
    const lines = [
      `Estimate the resale value of this item for a private seller in ${market.country}. Use ${market.currency} for all prices and set price.currency to "${market.currency}".`,
    ];
    if (ctx.description) lines.push(`The seller adds: "${ctx.description}".`);
    if (ctx.preferred_markets) lines.push(`The seller already uses: ${ctx.preferred_markets}. Prefer these for best_market when they fit equally well.`);
    if (ctx.goal) lines.push(`The seller's priority: ${ctx.goal}.`);
    // Nur der feste Wert „check_offer“ (Angebot prüfen) geht durch, kein Freitext in den Prompt.
    if (ctx.mode === "check_offer") lines.push(`mode: "check_offer".`);
    return lines.join("\n");
  },
  // Nachschritt: Echtheitshinweis (liest Marke und Titel, bevor Unbelegtes gestrichen wird), dann die Belegregel
  // (auch auf item.category: „Lederschuhe“ → „Schuhe“), dann das Art-Wort aus der gesäuberten Art (kann so kein
  // unbelegtes Material zurückbringen), zuletzt die Spanne nach fester Tabelle (shared/resale_table.ts).
  finalize: (result) => finalizeResale(ensureVariants(ensureItemWord(ensureEvidenceRule(ensureAuthenticityHint(result))))),
  // Wiederwert-Soll 3: Beim Warten baut sich das Inserat sichtbar auf. Feste Reihenfolge; jedes Feld erst, wenn alles fertig
  // ist, was der Nachschritt dafür liest (Belegregel: item, brand_confidence, material_basis, evidence; Mängel-Satz:
  // condition; Preis nach Tabelle: Gruppe, Klasse, Zustand, Neupreis). So erscheint nur, was auch im Ergebnis steht.
  // listing_variants (samt category, WW-0116) kommt nicht im Strom: Die Warte-Ansicht zeigt es nicht, und sein Nachschritt
  // (ensureVariants) ändert keins der gemeldeten Felder. Das Schema bleibt unberührt.
  stream: {
    steps: [
      { path: "item.category", needs: STREAM_ITEM },
      { path: "item.brand", needs: STREAM_ITEM },
      { path: "listing.title", needs: [...STREAM_ITEM, "listing"] },
      { path: "listing.description", needs: [...STREAM_ITEM, "condition", "listing"] },
      { path: "condition", needs: ["condition"] },
      { path: "price", needs: ["is_fashion_item", "item_group", "price_class", "brand_confidence", "luxury_suspected", "new_price", "condition", "price"] },
    ],
    // Nur für ein Teil, das sich verkaufen lässt; sonst zeigt die App wie bisher ihre Sätze.
    prepare: (partial) => (partial.is_fashion_item === true ? recipe.finalize!(partial, {}) : undefined),
  },
};
