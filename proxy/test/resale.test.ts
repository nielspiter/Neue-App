import { test } from "node:test";
import assert from "node:assert/strict";
import { finalizeResale, roundPrice, tablePrice } from "../src/recipes/shared/resale_table.ts";
import { recipe } from "../src/recipes/resale.ts";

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
  assert.equal(a.price.typical, 23);
  assert.ok(a.price.low < a.price.typical && a.price.typical < a.price.high);
});

test("resale table: different item types do not collapse to the same steps", () => {
  const jeans = finalizeResale(structuredClone({ ...base, price_class: "no_name" })) as typeof base;
  const sneakers = finalizeResale(structuredClone({ ...base, item_group: "sneakers_shoes", price_class: "no_name" })) as typeof base;
  const dress = finalizeResale(structuredClone({ ...base, item_group: "dress_skirt", price_class: "no_name" })) as typeof base;
  assert.notDeepEqual(jeans.price, sneakers.price);
  assert.equal(jeans.price.typical, 9);
  assert.notEqual(jeans.price.high, 15);
  assert.equal(dress.price.typical, 8);
  assert.notDeepEqual(jeans.price, dress.price);
});

test("resale table: condition, unsure brand and markets", () => {
  const worn = finalizeResale(structuredClone({ ...base, condition: { grade: "poor" } })) as typeof base;
  assert.equal(worn.price.typical, 12);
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
  assert.equal(withNew, 46, "höchstens verdoppelt (20 × Niveau 1,15 × 2)");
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

test("resale table version 4: all calibration points 29.11.2026 (rounds 1 and 2) as a regression check", () => {
  // Median der eBay-Verkäufe je Zelle (docs/qualitaet/Wiederwert/eichung-2026-11-29.md). An diesen Punkten wurde der Aufbau
  // gewählt; sie zählen nicht als Treffer, sichern nur, dass sich der Stand nicht unbemerkt verschiebt.
  type P = [group: string, cls: string, median: number, extra?: Record<string, unknown>];
  const known = { known_model: "Modellname", evidence: { model: "Schriftzug auf dem Etikett" } };
  const points: P[] = [
    ["jacket_coat", "no_name", 15], ["sneakers_shoes", "no_name", 23.5], ["sportswear", "no_name", 4.4],
    ["shirt_blouse", "no_name", 8], ["kids_outerwear", "no_name", 6], ["vest", "mid", 22], ["boots", "premium", 65],
    ["jeans_trousers", "no_name", 9], ["bag", "luxury", 1099, { luxury_suspected: true }],
    ["knitwear", "no_name", 10.5], ["jeans_trousers", "no_name", 14], ["dress_skirt", "no_name", 5],
    ["blazer_suit", "fast_fashion", 12], ["jeans_trousers", "mid", 29, known], ["shirt_blouse", "mid", 10],
    ["sneakers_shoes", "mid", 67, known], ["boots", "premium", 77], ["bag", "premium", 73, known], ["kids_outerwear", "no_name", 6.9],
  ];
  const hits = points.filter(([group, cls, median, extra]) => {
    const p = (finalizeResale(structuredClone({ ...base, item_group: group, price_class: cls, ...extra })) as typeof base).price;
    return p.low <= median && median <= p.high;
  });
  assert.ok(hits.length >= 17, `${hits.length} von ${points.length}`);
});

test("resale table: known-model premium only with evidence, a sure brand and a fitting class", () => {
  const p = (extra: Record<string, unknown>) => (finalizeResale(structuredClone({ ...base, item_group: "sneakers_shoes", ...extra })) as typeof base & { known_model_applied: boolean });
  const plain = p({});
  const proven = p({ known_model: "Air Max 90", evidence: { model: "Schriftzug auf der Zunge" } });
  assert.equal(proven.known_model_applied, true);
  assert.ok(proven.price.typical > plain.price.typical * 1.4);
  assert.equal(p({ known_model: "Air Max 90", evidence: { model: "" } }).known_model_applied, false, "ohne Fundstelle kein Zuschlag");
  assert.equal(p({ known_model: "Air Max 90", evidence: { model: "Zunge" }, brand_confidence: "low" }).known_model_applied, false);
  assert.equal(p({ known_model: "X", evidence: { model: "Etikett" }, price_class: "no_name" }).known_model_applied, false);
  assert.equal(p({ known_model: "X", evidence: { model: "Etikett" }, price_class: "luxury" }).known_model_applied, false);
});

test("resale table: range is wider above than below", () => {
  const p = (finalizeResale(structuredClone({ ...base, item_group: "jacket_coat" })) as typeof base).price;
  assert.ok(p.high - p.typical > p.typical - p.low);
});

test("resale table version 3 cells stay inside the version 4 ranges", () => {
  const t = (group: string, cls: string) => (finalizeResale(structuredClone({ ...base, item_group: group, price_class: cls })) as typeof base).price;
  assert.equal(t("sneakers_shoes", "no_name").typical, 22);
  assert.equal(t("shirt_blouse", "no_name").typical, 7);
  assert.equal(t("kids_outerwear", "no_name").typical, 6);
  const vest = t("vest", "mid");
  assert.ok(vest.low <= 22 && 22 <= vest.high, "Daunenweste mid: Median 22 in der Spanne");
  const lux = finalizeResale(structuredClone({ ...base, item_group: "bag", price_class: "luxury", luxury_suspected: true })) as typeof base;
  assert.ok(lux.price.low <= 1099 && 1099 <= lux.price.high, "Luxustasche: Median 1.099 in der Spanne");
  const boots = t("boots", "premium");
  assert.ok(boots.low <= 65 && 65 <= boots.high, "Outdoor-Wanderschuh als premium: Median 65 in der Spanne");
});
