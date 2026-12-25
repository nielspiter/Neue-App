import { test } from "node:test";
import assert from "node:assert/strict";
import { handleAnalyze, type Env } from "../src/index.ts";
import { PartialEmitter, TopLevelScanner, valueAt } from "../src/stream.ts";
import { ProviderError, type VisionProvider, type VisionRequest } from "../src/providers/types.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

const env: Env = { PROVIDER: "openai", OPENAI_MODEL: "x", ANTHROPIC_MODEL: "y", APP_SHARED_SECRET: "s3cret" };
const image = "A".repeat(200);

/** Liefert die Antwort in kleinen Stücken wie ein echter Anbieter; `failAfter` bricht nach so vielen Zeichen ab. */
class StreamingProvider implements VisionProvider {
  name = "fake";
  streamed = 0;
  plain = 0;
  reply: string;
  chunk: number;
  failAfter?: number;
  constructor(reply: string, chunk = 7, failAfter?: number) {
    this.reply = reply;
    this.chunk = chunk;
    this.failAfter = failAfter;
  }
  async analyze(_req: VisionRequest) {
    this.plain++;
    return this.reply;
  }
  async analyzeStream(_req: VisionRequest, onText: (delta: string) => void) {
    this.streamed++;
    for (let i = 0; i < this.reply.length; i += this.chunk) {
      if (this.failAfter !== undefined && i >= this.failAfter) throw new ProviderError("openai_stream_failed", true);
      onText(this.reply.slice(i, i + this.chunk));
      await Promise.resolve();
    }
    return this.reply;
  }
}

function req(body: unknown, secret = "s3cret") {
  return new Request("https://x/v1/analyze", { method: "POST", headers: { "x-app-secret": secret }, body: JSON.stringify(body) });
}

async function lines(res: Response): Promise<Record<string, any>[]> {
  const text = await res.text();
  return text.split("\n").filter(Boolean).map((line) => JSON.parse(line));
}

/** Antwort des Modells in Schema-Reihenfolge. Belegregel greift: Material nur „vom Aussehen“, Mangel fehlt im Text. */
function resaleAnswer(overrides: Record<string, unknown> = {}) {
  return {
    is_fashion_item: true,
    item: { title: "Levi's 501 Lederjeans", brand: "Levi's", category: "Lederjeans", size: "W32", color: "blau", material: "vermutlich Leder", audience: "men" },
    brand_confidence: "high",
    item_group: "jeans_trousers",
    price_class: "mid",
    brand_clues: ["Ledersticker"],
    material_basis: "visual",
    tags_attached: false,
    close_up: false,
    luxury_suspected: false,
    known_model: "Levi's 501",
    new_price: 110,
    notable: "",
    asking_price_seen: 0,
    price_reason: "Levi's 501 sind gefragt.",
    evidence: { kind: "Form und Nähte", brand: "Ledersticker hinten", size: "Etikett innen", material: "", model: "Aufdruck 501" },
    condition: { grade: "good", flaws: ["Loch am Knie"], summary: "Getragen, kleines Loch am Knie." },
    price: { low: 10, typical: 99, high: 300, currency: "EUR" },
    markets: [
      { marketplace: "vinted", low: 1, typical: 2, high: 3, sell_days: 7, note: "" },
      { marketplace: "kleinanzeigen", low: 1, typical: 2, high: 3, sell_days: 10, note: "" },
      { marketplace: "ebay", low: 1, typical: 2, high: 3, sell_days: 9, note: "" },
    ],
    best_market: "vinted",
    listing: { title: "Levi's 501 Lederjeans W32", description: "Schöne Jeans aus echtem Leder. Privatverkauf.", hashtags: ["levis", "leder"] },
    listing_variants: {
      vinted: { title: "", description: "", category: "Herren > Jeans" },
      kleinanzeigen: { title: "", description: "", category: "" },
      ebay: { title: "", description: "", category: "" },
    },
    tips: ["Etikett fotografieren"],
    search_query: "Levi's 501",
    note: "",
    ...overrides,
  };
}

test("stream scanner: top-level values only count once they are closed, strings with braces and escapes included", () => {
  const scanner = new TopLevelScanner();
  const text = JSON.stringify({ a: "x}, \"y\" {", b: { c: [1, { d: "]" }] }, e: 3 });
  scanner.feed(text.slice(0, 12));
  assert.deepEqual(Object.keys(scanner.complete), []);
  for (const ch of text.slice(12)) scanner.feed(ch);
  assert.deepEqual(scanner.complete, { a: "x}, \"y\" {", b: { c: [1, { d: "]" }] }, e: 3 });
  assert.equal(scanner.count, 3);
});

test("stream emitter: fixed order, waits for needs, skips empty values", () => {
  const seen: string[] = [];
  const emitter = new PartialEmitter(
    [{ path: "a.x" }, { path: "b", needs: ["b", "c"] }, { path: "a.empty" }, { path: "d" }],
    (partial) => partial,
    (path) => seen.push(path),
  );
  const text = JSON.stringify({ d: 4, a: { x: 1, empty: "" }, b: 2, c: 3 });
  for (const ch of text) emitter.feed(ch);
  // d ist zuerst fertig, kommt aber erst nach a.x und b (feste Reihenfolge); a.empty ist leer und wird übersprungen.
  assert.deepEqual(seen, ["a.x", "b", "d"]);
});

test("resale stream: parts in the fixed order, each equal to the final checked result, final line as today", async () => {
  const reply = JSON.stringify(resaleAnswer());
  const fake = new StreamingProvider(reply);
  const res = await handleAnalyze(req({ app: "resale", locale: "de-DE", region: "DE", image, stream: true }), env, fake);
  assert.equal(res.status, 200);
  assert.match(res.headers.get("content-type") ?? "", /application\/x-ndjson/);
  assert.equal(res.headers.get("cache-control"), "no-store");
  const all = await lines(res);
  const final = all.at(-1)!;
  assert.equal(final.type, "result");
  const parts = all.slice(0, -1);
  assert.ok(parts.every((line) => line.type === "partial"));
  assert.deepEqual(parts.map((line) => line.path), ["item.category", "item.brand", "listing.title", "listing.description", "condition", "price"]);
  // Ehrlich: jeder Teil ist genau der Wert im Endergebnis (nach Belegregel, Mängel-Satz und Preistabelle).
  for (const part of parts) assert.deepEqual(part.value, valueAt(final.result, part.path), part.path);
  // Die Belegregel hat wirklich gegriffen (unbelegtes Leder weg, Mangel ergänzt, Preis aus der Tabelle).
  assert.doesNotMatch(String(valueAt(final.result, "item.category")), /Leder/);
  assert.match(String(valueAt(final.result, "listing.description")), /Loch am Knie/);
  assert.equal(final.result.price_source, "table");
  assert.equal(fake.streamed, 1);

  // Dasselbe Endergebnis wie ohne Strom.
  const plain = await handleAnalyze(req({ app: "resale", locale: "de-DE", region: "DE", image }), env, new StreamingProvider(reply));
  assert.match(plain.headers.get("content-type") ?? "", /application\/json/);
  const body = (await plain.json()) as Record<string, unknown>;
  assert.deepEqual({ result: final.result, provider: final.provider, meta: final.meta }, body);
});

test("resale stream: no parts for an item that cannot be sold, only the final line", async () => {
  const reply = JSON.stringify(resaleAnswer({ is_fashion_item: false }));
  const res = await handleAnalyze(req({ app: "resale", image, stream: true }), env, new StreamingProvider(reply));
  const all = await lines(res);
  assert.deepEqual(all.map((line) => line.type), ["result"]);
});

test("stream: error during the stream ends with a clean error line (same status and body as without stream)", async () => {
  const reply = JSON.stringify(resaleAnswer());
  const res = await handleAnalyze(req({ app: "resale", image, stream: true }), env, new StreamingProvider(reply, 9, 900));
  assert.equal(res.status, 200);
  const all = await lines(res);
  const last = all.at(-1)!;
  assert.deepEqual(last, { type: "error", status: 503, error: "openai_stream_failed", retryable: true });
  assert.ok(all.slice(0, -1).every((line) => line.type === "partial"));

  const bad = await handleAnalyze(req({ app: "resale", image, stream: true }), env, new StreamingProvider("{\"is_fashion_item\": tr"));
  assert.deepEqual((await lines(bad)).at(-1), { type: "error", status: 502, error: "bad_model_output", retryable: true });
});

test("stream: all checks before the stream are unchanged (secret, device limit, sizes, unknown app)", async () => {
  const p = new StreamingProvider("{}");
  assert.equal((await handleAnalyze(req({ app: "resale", image, stream: true }, "nope"), env, p)).status, 401);
  const limited: Env = { ...env, PER_DEVICE: { limit: async () => ({ success: false }) } };
  assert.equal((await handleAnalyze(req({ app: "resale", image, stream: true }), limited, p)).status, 429);
  assert.equal((await handleAnalyze(req({ app: "resale", images: [image, image, image, image, image], stream: true }), env, p)).status, 413);
  assert.equal((await handleAnalyze(req({ app: "resale", image: "A".repeat(3_000_001), stream: true }), env, p)).status, 413);
  assert.equal((await handleAnalyze(req({ app: "nope", image, stream: true }), env, p)).status, 400);
  assert.equal((await handleAnalyze(req({ app: "resale", stream: true }), env, p)).status, 400);
  assert.equal((await handleAnalyze(req({ app: "resale", image, stream: true }), { ...env, DISABLED_APPS: "resale" }, p)).status, 423);
  assert.equal(p.streamed + p.plain, 0);
});

test("stream: opt-in only; recipes without stream steps and providers without streaming answer as before", async () => {
  // Ohne `stream: true`: wie bisher, kein Strom.
  const p = new StreamingProvider(JSON.stringify(resaleAnswer()));
  const res = await handleAnalyze(req({ app: "resale", image }), env, p);
  assert.match(res.headers.get("content-type") ?? "", /application\/json/);
  assert.equal(p.plain, 1);
  assert.equal(p.streamed, 0);
  // Rezept ohne Reihenfolge: Antwort am Stück, auch wenn die App fragt.
  const withoutSteps = Object.values(recipes).find((r) => !r.stream)!;
  const q = new StreamingProvider("{}");
  const other = await handleAnalyze(req({ app: withoutSteps.id, image, stream: true }), env, q);
  assert.match(other.headers.get("content-type") ?? "", /application\/json/);
  assert.equal(q.streamed, 0);
  // Anbieter ohne Strom-Fähigkeit (z. B. Google): Antwort am Stück.
  const noStream: VisionProvider = { name: "plain", analyze: async () => JSON.stringify(resaleAnswer()) };
  const third = await handleAnalyze(req({ app: "resale", image, stream: true }), env, noStream);
  assert.match(third.headers.get("content-type") ?? "", /application\/json/);
  assert.equal(third.status, 200);
});

test("stream: every stream step of every recipe names a field of its schema", () => {
  for (const r of Object.values(recipes)) {
    for (const step of r.stream?.steps ?? []) {
      let schema: any = r.schema;
      for (const part of step.path.split(".")) {
        assert.ok(schema?.properties?.[part], `${r.id}: ${step.path}`);
        schema = schema.properties[part];
      }
      for (const key of step.needs ?? []) assert.ok((r.schema as any).properties[key], `${r.id}: needs ${key}`);
    }
  }
});
