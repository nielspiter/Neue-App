import { test } from "node:test";
import assert from "node:assert/strict";
import { finalizeResale, roundPrice, tablePrice } from "../src/recipes/shared/resale_table.ts";
import { ensureAuthenticityHint, ensureItemWord, recipe } from "../src/recipes/resale.ts";

const base = {
  is_fashion_item: true,
  item_group: "jeans_trousers",
  price_class: "mid",
  brand_confidence: "high",
  luxury_suspected: false,
  new_price: 0,
  condition: { grade: "good" },
  price: { low: 5, typical: 10, high: 15, currency: "EUR" },
  markets: [
    { marketplace: "vinted", low: 5, typical: 10, high: 15, sell_days: 7, note: "" },
    { marketplace: "kleinanzeigen", low: 5, typical: 10, high: 15, sell_days: 10, note: "" },
  ],
};

test("resale table: same features give the same price every time", () => {
  const a = finalizeResale(structuredClone(base)) as typeof base;
  const b = finalizeResale(structuredClone({ ...base, price: { low: 9, typical: 30, high: 55, currency: "EUR" } })) as typeof base;
  assert.deepEqual(a.price, b.price);
  assert.equal(a.price.typical, 29);
  assert.ok(a.price.low < a.price.typical && a.price.typical < a.price.high);
});

test("resale table: different item types do not collapse to the same steps", () => {
  const jeans = finalizeResale(structuredClone({ ...base, price_class: "no_name" })) as typeof base;
  const sneakers = finalizeResale(structuredClone({ ...base, item_group: "sneakers_shoes", price_class: "no_name" })) as typeof base;
  const dress = finalizeResale(structuredClone({ ...base, item_group: "dress_skirt", price_class: "no_name" })) as typeof base;
  assert.notDeepEqual(jeans.price, sneakers.price);
  assert.equal(jeans.price.typical, 12);
  assert.notEqual(jeans.price.high, 15);
  assert.equal(dress.price.typical, 11);
  assert.notDeepEqual(jeans.price, dress.price);
});

test("resale table: condition, unsure brand and markets", () => {
  const worn = finalizeResale(structuredClone({ ...base, condition: { grade: "poor" } })) as typeof base;
  assert.equal(worn.price.typical, 15);
  const unsure = finalizeResale(structuredClone({ ...base, brand_confidence: "low" })) as typeof base;
  const out = finalizeResale(structuredClone(base)) as typeof base;
  assert.ok(unsure.price.high - unsure.price.low > out.price.high - out.price.low, "unsichere Marke: breitere Spanne");
  assert.ok(out.markets[1].typical < out.markets[0].typical, "Kleinanzeigen etwas niedriger");
});

test("resale table: leaves rejected, other, unclear and foreign-currency prices alone and names their source", () => {
  const other = { ...base, item_group: "other" };
  assert.deepEqual(finalizeResale(structuredClone(other)), { ...other, price_source: "model" });
  const unclear = { ...base, price: { low: 0, typical: 0, high: 0, currency: "EUR" } };
  assert.deepEqual(finalizeResale(structuredClone(unclear)), { ...unclear, price_source: "unclear" });
  const rejected = { ...base, is_fashion_item: false };
  assert.deepEqual(finalizeResale(structuredClone(rejected)), { ...rejected, price_source: "unclear" });
  const gbp = { ...base, price: { low: 5, typical: 10, high: 15, currency: "GBP" } };
  assert.deepEqual(finalizeResale(structuredClone(gbp)), { ...gbp, price_source: "model" });
  assert.equal((finalizeResale(structuredClone(base)) as { price_source: string }).price_source, "table");
});

test("resale table: new price only nudges, never flips the number", () => {
  const withNew = tablePrice("jeans_trousers", "mid", "good", 1000);
  assert.equal(withNew, 58, "höchstens verdoppelt (29 × 2)");
  assert.equal(roundPrice(17.4), 17);
  assert.equal(roundPrice(42), 40);
  assert.equal(roundPrice(137), 140);
});

test("resale recipe asks for features used by the table", () => {
  const props = (recipe.schema as { properties: Record<string, unknown> }).properties;
  assert.ok(props.item_group && props.price_class);
  assert.match(recipe.system("de"), /item_group/);
});

test("resale table: no-name with unsure brand keeps the normal range", () => {
  const a = finalizeResale(structuredClone({ ...base, price_class: "no_name", brand_confidence: "low" })) as typeof base;
  const b = finalizeResale(structuredClone({ ...base, price_class: "no_name", brand_confidence: "high" })) as typeof base;
  assert.deepEqual(a.price, b.price);
});

test("resale table version 5: measured cells are the sold medians of all three rounds, no level or model factor", () => {
  const t = (group: string, cls: string, extra: Record<string, unknown> = {}) =>
    (finalizeResale(structuredClone({ ...base, item_group: group, price_class: cls, ...extra })) as typeof base).price;
  assert.equal(t("sneakers_shoes", "mid").typical, 45, "43 gerundet auf 5er");
  assert.equal(t("jacket_coat", "no_name").typical, 35);
  assert.equal(t("knitwear", "fast_fashion").typical, 3);
  assert.equal(t("kids", "no_name").typical, 1);
  const known = t("sneakers_shoes", "mid", { known_model: "Air Max 90", evidence: { model: "Schriftzug auf der Zunge" } });
  assert.deepEqual(known, t("sneakers_shoes", "mid"), "bekanntes Modell hebt den Preis nicht");
});

test("resale: item word always in item and listing title (F-1)", () => {
  const out = ensureItemWord({
    is_fashion_item: true,
    item: { title: "Grauer Strick, Zopfmuster", category: "Pullover" },
    listing: { title: "Grauer Strick mit Zopfmuster, sehr guter Zustand, Größe M bis L" },
  }) as { item: { title: string }; listing: { title: string } };
  assert.ok(out.item.title.startsWith("Pullover "));
  assert.ok(out.listing.title.startsWith("Pullover "));
  assert.ok(out.listing.title.length <= 60);
  const kept = ensureItemWord({
    is_fashion_item: true,
    item: { title: "Dr. Martens Chelsea-Boots", category: "Chelsea Boots" },
    listing: { title: "Dr. Martens Chelsea-Boots Gr. 39" },
  }) as { listing: { title: string } };
  assert.equal(kept.listing.title, "Dr. Martens Chelsea-Boots Gr. 39");
  const rejected = { is_fashion_item: false, item: { title: "", category: "" } };
  assert.deepEqual(ensureItemWord(rejected), rejected);
});

test("resale: fixed authenticity hint for luxury suspicion or often faked brands", () => {
  const lux = ensureAuthenticityHint({
    is_fashion_item: true, luxury_suspected: true, price_class: "luxury", note: "",
    item: { brand: "Louis Vuitton", title: "Louis Vuitton Speedy 30" },
    listing: { title: "Louis Vuitton Speedy 30", description: "Handtasche mit Gebrauchsspuren, Privatverkauf." },
  }) as { note: string };
  assert.match(lux.note, /Echtheit/);
  assert.match(lux.note, /Fälschungen/);
  const brandOnly = ensureAuthenticityHint({
    is_fashion_item: true, luxury_suspected: false, price_class: "mid", note: "Size unclear.",
    item: { brand: "Moncler", title: "Moncler down jacket" },
    listing: { title: "Moncler down jacket", description: "Down jacket in good condition, private sale." },
  }) as { note: string };
  assert.match(brandOnly.note, /authenticity/i);
  assert.match(brandOnly.note, /Size unclear\./);
  const kept = { is_fashion_item: true, luxury_suspected: true, note: "Echtheit unklar.", item: { brand: "Gucci" } };
  assert.deepEqual(ensureAuthenticityHint(kept), kept);
  const plain = { is_fashion_item: true, luxury_suspected: false, price_class: "fast_fashion", note: "", item: { brand: "H&M" } };
  assert.deepEqual(ensureAuthenticityHint(plain), plain);
});
