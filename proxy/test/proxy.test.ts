import { test } from "node:test";
import assert from "node:assert/strict";
import { cleanContext, handleAnalyze, modelFor, type Env } from "../src/index.ts";
import type { VisionProvider, VisionRequest } from "../src/providers/types.ts";
import { recipes } from "../src/recipes/registry.generated.ts";

const env: Env = { PROVIDER: "openai", OPENAI_MODEL: "x", ANTHROPIC_MODEL: "y", APP_SHARED_SECRET: "s3cret" };
const image = "A".repeat(200);

class FakeProvider implements VisionProvider {
  name = "fake";
  last?: VisionRequest;
  reply: string;
  constructor(reply: string) { this.reply = reply; }
  async analyze(req: VisionRequest) { this.last = req; return this.reply; }
}

function req(body: unknown, secret = "s3cret") {
  return new Request("https://x/v1/analyze", { method: "POST", headers: { "x-app-secret": secret }, body: JSON.stringify(body) });
}

test("rejects wrong secret", async () => {
  const res = await handleAnalyze(req({ app: "gainplate", image }, "nope"), env, new FakeProvider("{}"));
  assert.equal(res.status, 401);
});

test("rejects unknown app", async () => {
  const res = await handleAnalyze(req({ app: "other", image }), env, new FakeProvider("{}"));
  assert.equal(res.status, 400);
});

test("passes recipe and context to provider and returns parsed JSON", async () => {
  const fake = new FakeProvider('{"is_food":true}');
  const res = await handleAnalyze(req({ app: "gainplate", locale: "de-DE", image, context: { description: "Nudeln", evil: { a: 1 } } }), env, fake);
  assert.equal(res.status, 200);
  const body = (await res.json()) as { result: { is_food: boolean } };
  assert.equal(body.result.is_food, true);
  assert.match(fake.last!.system, /German/);
  assert.match(fake.last!.userText, /Nudeln/);
});

test("bad model output gives 502", async () => {
  const res = await handleAnalyze(req({ app: "fridge", image }), env, new FakeProvider("not json"));
  assert.equal(res.status, 502);
});

test("context cleaning drops odd keys and cuts long values", () => {
  const c = cleanContext({ ok: "x".repeat(500), "Bad Key": "y", n: 5, o: {} });
  assert.equal(c.ok.length, 300);
  assert.equal(c.n, "5");
  assert.equal(Object.keys(c).length, 2);
});

test("all schemas are strict objects", () => {
  const check = (s: any) => {
    if (s.type === "object") {
      assert.equal(s.additionalProperties, false);
      assert.deepEqual([...s.required].sort(), Object.keys(s.properties).sort());
      Object.values(s.properties).forEach(check);
    } else if (s.type === "array") check(s.items);
  };
  for (const r of Object.values(recipes)) check(r.schema);
});

test("accepts several images and passes all of them on", async () => {
  const fake = new FakeProvider("{}");
  const res = await handleAnalyze(req({ app: "fridge", images: [image, image, image], region: "de" }), env, fake);
  assert.equal(res.status, 200);
  assert.equal(fake.last!.imagesBase64.length, 3);
});

test("rejects too many images", async () => {
  const res = await handleAnalyze(req({ app: "fridge", images: [image, image, image, image, image] }), env, new FakeProvider("{}"));
  assert.equal(res.status, 413);
});

test("every recipe is registered under its own id and builds its texts", () => {
  for (const [id, r] of Object.entries(recipes)) {
    assert.equal(r.id, id);
    assert.ok(r.system("de").length > 50);
    assert.ok(r.userText({}, "de").length > 0);
    assert.match(r.schemaName, /^[a-z_]{3,40}$/);
  }
});

test("user corrections and common rules reach the model", async () => {
  const fake = new FakeProvider("{}");
  await handleAnalyze(req({ app: "resale", image, context: { user_correction: 'Marke: Levi\'s "501"' } }), env, fake);
  assert.match(fake.last!.userText, /corrects or adds the following facts: "Marke: Levi's '501'"/);
  assert.match(fake.last!.system, /same photo and details must lead to the same result/);
  const plain = new FakeProvider("{}");
  await handleAnalyze(req({ app: "resale", image }), env, plain);
  assert.doesNotMatch(plain.last!.userText, /corrects or adds/);
});

test("paused recipe answers 423 and never reaches the AI service", async () => {
  const fake = new FakeProvider("{}");
  const res = await handleAnalyze(req({ app: "gainplate", image }), { ...env, DISABLED_APPS: "other, gainplate" }, fake);
  assert.equal(res.status, 423);
  assert.equal(fake.last, undefined);
  const all = await handleAnalyze(req({ app: "gainplate", image }), { ...env, DISABLED_APPS: "*" }, fake);
  assert.equal(all.status, 423);
  const open = await handleAnalyze(req({ app: "gainplate", image }), { ...env, DISABLED_APPS: "other" }, new FakeProvider("{}"));
  assert.equal(open.status, 200);
});

test("answer names model and recipe version", async () => {
  const res = await handleAnalyze(req({ app: "gainplate", image }), env, new FakeProvider("{}"));
  const body = (await res.json()) as { meta: { model: string; recipe: string } };
  assert.equal(body.meta.model, "x");
  assert.match(body.meta.recipe, /^gainplate@/);
});

test("nothing is written to the log, not even when the AI service fails", async () => {
  const photo = "QUJD".repeat(60);
  const written: string[] = [];
  const names = ["log", "info", "warn", "error", "debug"] as const;
  const originals = names.map((name) => console[name]);
  for (const name of names) console[name] = (...args: unknown[]) => { written.push(args.map(String).join(" ")); };
  try {
    class Failing implements VisionProvider {
      name = "failing";
      async analyze(): Promise<string> { throw new Error("boom " + photo); }
    }
    const failed = await handleAnalyze(req({ app: "gainplate", image: photo }), env, new Failing());
    assert.equal(failed.status, 500);
    assert.doesNotMatch(await failed.text(), /QUJD/);
    const bad = await handleAnalyze(req({ app: "gainplate", image: photo }), env, new FakeProvider("not json " + photo));
    assert.equal(bad.status, 502);
    assert.doesNotMatch(await bad.text(), /QUJD/);
  } finally {
    names.forEach((name, index) => { console[name] = originals[index]; });
  }
  assert.deepEqual(written, []);
});

test("model can be chosen per recipe, default stays otherwise", async () => {
  assert.equal(modelFor(env, "gainplate"), "x");
  assert.equal(modelFor(env, "gainplate", "strong"), "x");
  assert.equal(modelFor({ ...env, OPENAI_MODEL_STRONG: "big-model" }, "gainplate", "strong"), "big-model");
  assert.equal(modelFor({ ...env, OPENAI_MODEL_STRONG: "big-model" }, "gainplate"), "x");
  const chosen = { ...env, MODELS: '{"correction":"gpt-strong","gainplate":"bad model name!"}' };
  assert.equal(modelFor(chosen, "correction", "strong"), "gpt-strong");
  assert.equal(modelFor(chosen, "gainplate"), "x");
  assert.equal(modelFor({ ...env, MODELS: "not json" }, "correction"), "x");
  const res = await handleAnalyze(req({ app: "correction", image }), chosen, new FakeProvider("{}"));
  const body = (await res.json()) as { meta: { model: string } };
  assert.equal(body.meta.model, "gpt-strong");
});

test("photo detail follows the recipe unless the setting forces it", async () => {
  const fake = new FakeProvider("{}");
  await handleAnalyze(req({ app: "gainplate", image }), env, fake);
  assert.equal(fake.last!.detail, recipes.gainplate.detail === "high" ? "high" : "auto");
  await handleAnalyze(req({ app: "gainplate", image }), { ...env, DETAIL: "high" }, fake);
  assert.equal(fake.last!.detail, "high");
});

test("text-only requests work only for recipes that allow them", async () => {
  const blocked = await handleAnalyze(req({ app: "gainplate", context: { description: "Zwei Brote" } }), env, new FakeProvider("{}"));
  assert.equal(blocked.status, recipes.gainplate.allowsTextOnly ? 200 : 400);
  const original = recipes.gainplate.allowsTextOnly;
  recipes.gainplate.allowsTextOnly = true;
  try {
    const fake = new FakeProvider("{}");
    const ok = await handleAnalyze(req({ app: "gainplate", context: { description: "Zwei Brote" } }), env, fake);
    assert.equal(ok.status, 200);
    assert.equal(fake.last!.imagesBase64.length, 0);
    const empty = await handleAnalyze(req({ app: "gainplate", context: { description: "  " } }), env, fake);
    assert.equal(empty.status, 400);
  } finally {
    recipes.gainplate.allowsTextOnly = original;
  }
});

test("follow-up question reaches the model", async () => {
  const fake = new FakeProvider("{}");
  await handleAnalyze(req({ app: "gainplate", image, context: { user_question: "Warum so viel?" } }), env, fake);
  assert.match(fake.last!.userText, /follow-up question[^]*Warum so viel\?/);
});

test("requests run without randomness unless the recipe or setting allows it", async () => {
  const fake = new FakeProvider("{}");
  await handleAnalyze(req({ app: "resale", image }), env, fake);
  assert.equal(fake.last!.deterministic, true);
  await handleAnalyze(req({ app: "resale", image }), { ...env, RANDOMNESS: "on" }, fake);
  assert.equal(fake.last!.deterministic, false);
});

test("a recipe can recompute numbers by fixed rules after the model answered", async () => {
  const original = recipes.resale.finalize;
  recipes.resale.finalize = (result) => ({ ...(result as object), fixed: 42 });
  try {
    const res = await handleAnalyze(req({ app: "resale", image }), env, new FakeProvider("{\"a\":1}"));
    const body = (await res.json()) as { result: { a: number; fixed: number } };
    assert.equal(body.result.fixed, 42);
    assert.equal(body.result.a, 1);
  } finally {
    recipes.resale.finalize = original;
  }
});

test("follow-up question without photo needs question, earlier result and a recipe that allows text", async () => {
  const original = recipes.gainplate.allowsTextOnly;
  recipes.gainplate.allowsTextOnly = true;
  try {
    const onlyQuestion = await handleAnalyze(req({ app: "gainplate", context: { user_question: "Passt das abends?" } }), env, new FakeProvider("{}"));
    assert.equal(onlyQuestion.status, 400);
    const fake = new FakeProvider("{}");
    const long = "Teller Nudeln; " + "x".repeat(3000);
    const ok = await handleAnalyze(req({ app: "gainplate", context: { user_question: "Passt das abends?", previous_result: long } }), env, fake);
    assert.equal(ok.status, 200);
    assert.equal(fake.last!.imagesBase64.length, 0);
    assert.match(fake.last!.userText, /No photo is sent this time/);
    assert.match(fake.last!.userText, /Teller Nudeln/);
    assert.match(fake.last!.userText, /Passt das abends\?/);
    // Die Zusammenfassung wird gekürzt, andere Angaben bleiben bei der kurzen Grenze.
    assert.equal(cleanContext({ previous_result: long }).previous_result.length, 2000);
    assert.equal(cleanContext({ description: long }).description.length, 300);
    recipes.gainplate.allowsTextOnly = false;
    const blocked = await handleAnalyze(req({ app: "gainplate", context: { user_question: "Passt das abends?", previous_result: "Nudeln" } }), env, new FakeProvider("{}"));
    assert.equal(blocked.status, 400);
  } finally {
    recipes.gainplate.allowsTextOnly = original;
  }
});

test("OpenAI errors carry the short error code, and an empty balance is not retried", async () => {
  const { openAIError } = await import("../src/providers/openai.ts");
  const quota = openAIError(429, "insufficient_quota");
  assert.equal(quota.message, "openai_429_insufficient_quota");
  assert.equal(quota.retryable, false);
  assert.equal(quota.paused, true);
  assert.equal(openAIError(429, "credit_balance_exhausted").retryable, false);
  const rate = openAIError(429, "rate_limit_exceeded");
  assert.equal(rate.message, "openai_429_rate_limit_exceeded");
  assert.equal(rate.retryable, true);
  assert.equal(rate.paused, false);
  assert.equal(openAIError(429, null).message, "openai_429");
  // Nur kurze Codes, nie freier Text.
  assert.equal(openAIError(400, "You exceeded your quota, sk-abc").message, "openai_400");
  assert.equal(openAIError(500, undefined).retryable, true);
});

test("Zwischenspeicher-Kennung: nur Rezept und Sprache, fester Teil ohne Wechselndes", async () => {
  const { cacheKey } = await import("../src/index.ts");
  assert.equal(cacheKey("gainplate", "de-DE"), "gainplate-de");
  assert.equal(cacheKey("gainplate", "de-AT"), "gainplate-de");
  assert.equal(cacheKey("resale_multi", "EN"), "resale_multi-en");
  assert.equal(cacheKey("gainplate", "<script>"), "gainplate-en");
  // Zwei Anfragen mit verschiedenen Angaben des Nutzers: dieselbe Kennung und dieselbe feste Anweisung.
  const first = new FakeProvider('{"is_food":true}');
  const second = new FakeProvider('{"is_food":true}');
  await handleAnalyze(req({ app: "gainplate", locale: "de-DE", image, context: { description: "Nudeln mit Pesto" } }), env, first);
  await handleAnalyze(req({ app: "gainplate", locale: "de-AT", image, context: { description: "Schnitzel", user_correction: "Menge: doppelt" } }), env, second);
  assert.equal(first.last!.cacheKey, "gainplate-de");
  assert.equal(second.last!.cacheKey, "gainplate-de");
  assert.equal(first.last!.system, second.last!.system);
  assert.doesNotMatch(first.last!.system, /Nudeln|Pesto/);
  assert.doesNotMatch(first.last!.cacheKey!, /Nudeln/);
});
