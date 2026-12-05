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

// ---------- Anbieter je App, zweite Meinung, Text je Modell ----------

test("Anbieter und Modell je App: eine Zeile in MODELS", async () => {
  const { targetFor, parseTarget, secondTargetFor } = await import("../src/index.ts");
  const base: Env = { ...env, GOOGLE_MODEL: "gemini-x" };
  assert.deepEqual(targetFor(base, "gainplate"), { provider: "openai", model: "x" });
  assert.deepEqual(targetFor({ ...base, MODELS: '{"gainplate":"google:gemini-y"}' }, "gainplate"), { provider: "google", model: "gemini-y" });
  // Nur der Anbieter genannt: dessen Standard-Modell.
  assert.deepEqual(targetFor({ ...base, MODELS: '{"gainplate":"google:"}' }, "gainplate"), { provider: "google", model: "gemini-x" });
  // Ohne Vorsatz bleibt es beim Standard-Anbieter (bisherige Schreibweise).
  assert.deepEqual(targetFor({ ...base, MODELS: '{"gainplate":"gpt-9"}' }, "gainplate"), { provider: "openai", model: "gpt-9" });
  // Andere Apps und kaputte Einstellungen: Standard.
  assert.deepEqual(targetFor({ ...base, MODELS: '{"gainplate":"google:gemini-y"}' }, "resale"), { provider: "openai", model: "x" });
  assert.deepEqual(targetFor({ ...base, MODELS: "{kaputt" }, "gainplate"), { provider: "openai", model: "x" });
  assert.equal(parseTarget("google:böse name", base), undefined);
  assert.equal(secondTargetFor(base, "gainplate"), undefined);
  assert.deepEqual(secondTargetFor({ ...base, SECOND_OPINION: '{"gainplate":"google:gemini-y"}' }, "gainplate"), { provider: "google", model: "gemini-y" });
});

test("Foto geht nur an Dienste, denen der Nutzer in der App zugestimmt hat", async () => {
  const google: Env = { ...env, MODELS: '{"gainplate":"google:gemini-y"}', GOOGLE_API_KEY: "k", OPENAI_API_KEY: "k" };
  // Ältere App-Fassung (nennt keinen Dienst): bleibt beim Standard-Anbieter, obwohl die Einstellung auf Google zeigt.
  const old = new FakeProvider('{"is_food":true}');
  const first = await handleAnalyze(req({ app: "gainplate", image }), google, old);
  assert.equal(first.status, 200);
  assert.equal(((await first.json()) as { meta: { model: string } }).meta.model, "x");
  // Neue Fassung mit Zustimmung zu Google: Einstellung greift.
  const fresh = new FakeProvider('{"is_food":true}');
  const second = await handleAnalyze(req({ app: "gainplate", image, services: ["google"] }), google, fresh);
  assert.equal(((await second.json()) as { meta: { model: string } }).meta.model, "gemini-y");
  // App stimmt nur einem Dienst zu, den der Proxy für sie gar nicht nutzt: nichts wird gesendet.
  const none = new FakeProvider("{}");
  const third = await handleAnalyze(req({ app: "gainplate", image, services: ["anthropic"] }), google, none);
  assert.equal(third.status, 409);
  assert.equal(none.last, undefined);
});

test("Zweite Meinung: ab Werk aus, nur bei Bedingung, nur mit Zustimmung, Fehler behält das erste Ergebnis", async () => {
  const id = "zz_second_opinion";
  const seen: string[] = [];
  (recipes as Record<string, unknown>)[id] = {
    id, schemaName: "t", schema: { type: "object" }, version: "8",
    system: (_language: string, target?: { provider: string }) => { seen.push(target?.provider ?? "-"); return target?.provider === "google" ? "REGELN G" : "REGELN"; },
    userText: () => "u",
    versionFor: (target: { provider: string }) => (target.provider === "google" ? "8g" : undefined),
    secondOpinion: { wanted: (first: unknown) => (first as { kcal: number }).kcal < 300 },
  };
  try {
    const small = () => new FakeProvider('{"kcal":200}');
    const other = () => new FakeProvider('{"kcal":260}');
    const on: Env = { ...env, SECOND_OPINION: `{"${id}":"google:gemini-y"}`, GOOGLE_API_KEY: "k" };
    const body = { app: id, image, services: ["openai", "google"] };
    type Out = { result: { kcal: number }; meta: { model: string; recipe: string; second_opinion?: unknown } };

    // Ab Werk aus: ohne Einstellung kein zweiter Aufruf.
    let second = other();
    let out = (await (await handleAnalyze(req(body), env, small(), second)).json()) as Out;
    assert.equal(out.result.kcal, 200);
    assert.equal(second.last, undefined);

    // Eingeschaltet und Bedingung erfüllt: Zahl des zweiten Modells, eigener Text und eigene Fassung je Modell.
    second = other();
    out = (await (await handleAnalyze(req(body), on, small(), second)).json()) as Out;
    assert.equal(out.result.kcal, 260);
    assert.equal(out.meta.model, "gemini-y");
    assert.equal(out.meta.recipe, `${id}@8g`);
    assert.ok(out.meta.second_opinion);
    assert.match(second.last!.system, /REGELN G/);

    // Bedingung nicht erfüllt: kein zweiter Aufruf.
    second = other();
    out = (await (await handleAnalyze(req(body), on, new FakeProvider('{"kcal":800}'), second)).json()) as Out;
    assert.equal(out.result.kcal, 800);
    assert.equal(second.last, undefined);
    assert.equal(out.meta.recipe, `${id}@8`);

    // Nutzer hat dem zweiten Dienst nicht zugestimmt: kein zweiter Aufruf.
    second = other();
    out = (await (await handleAnalyze(req({ app: id, image }), on, small(), second)).json()) as Out;
    assert.equal(out.result.kcal, 200);
    assert.equal(second.last, undefined);

    // Zweites Modell antwortet unbrauchbar: erstes Ergebnis bleibt.
    out = (await (await handleAnalyze(req(body), on, small(), new FakeProvider("kein json"))).json()) as Out;
    assert.equal(out.result.kcal, 200);
    assert.equal(out.meta.second_opinion, undefined);
  } finally {
    delete (recipes as Record<string, unknown>)[id];
  }
});

test("Google: Anfrage-Körper, Antwort lesen, Fehler ohne Text und Schlüssel", async () => {
  const { GoogleProvider, googleError } = await import("../src/providers/google.ts");
  const request: VisionRequest = { system: "S", userText: "U", imagesBase64: ["AAAA", "BBBB"], schemaName: "n", schema: { type: "object" }, deterministic: true };
  const body = GoogleProvider.body(request, true) as { systemInstruction: { parts: { text: string }[] }; contents: { parts: Record<string, unknown>[] }[]; generationConfig: Record<string, unknown> };
  assert.equal(body.systemInstruction.parts[0].text, "S");
  assert.equal(body.contents[0].parts.length, 3);
  // Wie in der Messung: erst der Text, dann die Fotos.
  assert.deepEqual(body.contents[0].parts[0], { text: "U" });
  assert.deepEqual(body.contents[0].parts[1], { inlineData: { mimeType: "image/jpeg", data: "AAAA" } });
  assert.equal(body.generationConfig.responseMimeType, "application/json");
  assert.deepEqual(body.generationConfig.responseJsonSchema, { type: "object" });
  assert.equal(body.generationConfig.temperature, 0);
  assert.equal("temperature" in (GoogleProvider.body(request, false) as { generationConfig: object }).generationConfig, false);

  assert.equal(GoogleProvider.text({ candidates: [{ content: { parts: [{ text: '{"a":' }, { text: "1}" }] } }] }), '{"a":1}');
  assert.throws(() => GoogleProvider.text({ promptFeedback: { blockReason: "SAFETY" } }), /refused/);
  assert.throws(() => GoogleProvider.text({ candidates: [{ finishReason: "SAFETY" }] }), /refused/);
  assert.throws(() => GoogleProvider.text({}), /empty_response/);

  // Der Schlüssel steht im Kopf, nicht in der Adresse; nichts als Status und Kurzcode kommt als Fehler zurück.
  let url = "";
  let headers: Record<string, string> = {};
  const fake = (async (input: string, init: { headers: Record<string, string> }) => {
    url = input;
    headers = init.headers;
    return new Response(JSON.stringify({ error: { status: "RESOURCE_EXHAUSTED", message: "geheim k-123" } }), { status: 429 });
  }) as unknown as typeof fetch;
  await assert.rejects(new GoogleProvider("k-123", "gemini-y", fake).analyze(request), (err: Error & { retryable: boolean }) => {
    assert.equal(err.message, "google_429_resource_exhausted");
    assert.equal(err.retryable, true);
    return true;
  });
  assert.match(url, /models\/gemini-y:generateContent$/);
  assert.doesNotMatch(url, /k-123/);
  assert.equal(headers["x-goog-api-key"], "k-123");
  assert.equal(googleError(400, "böse <text>").message, "google_400");
});

test("Google: jedes Rezept-Schema lässt sich ohne Verlust in die ältere Schreibweise übersetzen", async () => {
  const { GoogleProvider, plainSchema, needsPlainSchema } = await import("../src/providers/google.ts");
  const strict = { type: "object", properties: { b: { type: "number" }, a: { type: "array", items: { type: "object", properties: { k: { type: "string", enum: ["x", "y"] } }, required: ["k"], additionalProperties: false } } }, required: ["b", "a"], additionalProperties: false };
  assert.deepEqual(plainSchema(strict), {
    type: "object",
    properties: { b: { type: "number" }, a: { type: "array", items: { type: "object", properties: { k: { type: "string", enum: ["x", "y"] } }, propertyOrdering: ["k"], required: ["k"] } } },
    propertyOrdering: ["b", "a"],
    required: ["b", "a"],
  });
  // Kein Rezept nutzt ein Schlüsselwort, das dabei verloren ginge (sonst würfe plainSchema).
  for (const recipe of Object.values(recipes)) assert.doesNotThrow(() => plainSchema(recipe.schema), recipe.id);
  assert.throws(() => plainSchema({ type: "object", anyOf: [] }), /google_schema_unsupported/);

  // Lehnt Google die neue Schreibweise mit 400 ab, folgt ein Versuch in der älteren, und das wird gemerkt.
  const bodies: { generationConfig: Record<string, unknown> }[] = [];
  const fake = (async (_url: string, init: { body: string }) => {
    const sent = JSON.parse(init.body);
    bodies.push(sent);
    if ("responseJsonSchema" in sent.generationConfig) return new Response(JSON.stringify({ error: { status: "INVALID_ARGUMENT" } }), { status: 400 });
    return new Response(JSON.stringify({ candidates: [{ content: { parts: [{ text: "{}" }] } }] }), { status: 200 });
  }) as unknown as typeof fetch;
  const request: VisionRequest = { system: "S", userText: "U", imagesBase64: ["AAAA"], schemaName: "n", schema: strict, deterministic: true };
  const provider = new GoogleProvider("k", "gemini-plain-test", fake);
  assert.equal(await provider.analyze(request), "{}");
  assert.equal(bodies.length, 2);
  assert.equal(bodies[1].generationConfig.temperature, 0);
  assert.ok(needsPlainSchema.has("google:gemini-plain-test"));
  await provider.analyze(request);
  assert.equal(bodies.length, 3);
  assert.ok("responseSchema" in bodies[2].generationConfig);
});

test("Google: Denk-Grenze je Modellreihe, nie beides zugleich, ohne Angabe unverändert", async () => {
  const { GoogleProvider, thinkingConfig } = await import("../src/providers/google.ts");
  assert.equal(thinkingConfig("gemini-3.6-flash", undefined), undefined);
  assert.deepEqual(thinkingConfig("gemini-3.6-flash", { level: "low" }), { thinkingLevel: "low" });
  assert.deepEqual(thinkingConfig("gemini-3.6-flash", { budget: 1000 }), { thinkingLevel: "low" });
  assert.deepEqual(thinkingConfig("gemini-4-argon", { budget: 0 }), { thinkingLevel: "minimal" });
  assert.deepEqual(thinkingConfig("gemini-2.5-flash", { level: "low" }), { thinkingBudget: 1024 });
  assert.deepEqual(thinkingConfig("gemini-2.5-flash", { budget: 0 }), { thinkingBudget: 0 });
  assert.deepEqual(thinkingConfig("gemini-2.5-pro", { budget: 0 }), { thinkingBudget: 128 });
  assert.deepEqual(thinkingConfig("gemini-2.5-flash-lite", { budget: 100 }), { thinkingBudget: 512 });
  const request: VisionRequest = { system: "S", userText: "U", imagesBase64: ["AAAA"], schemaName: "n", schema: { type: "object" } };
  const plain = GoogleProvider.body(request, false, false, "gemini-3.6-flash") as { generationConfig: Record<string, unknown> };
  assert.equal("thinkingConfig" in plain.generationConfig, false);
  const limited = GoogleProvider.body({ ...request, thinking: { level: "low", budget: 1000 } }, false, false, "gemini-3.6-flash") as { generationConfig: Record<string, unknown> };
  assert.deepEqual(limited.generationConfig.thinkingConfig, { thinkingLevel: "low" });

  // Lehnt das Modell die Angabe ab (400), klappt die Auswertung trotzdem, zuletzt ohne Denk-Grenze.
  const sent: Record<string, unknown>[] = [];
  const fake = (async (_input: string, init: { body: string }) => {
    const body = JSON.parse(init.body) as { generationConfig: Record<string, unknown> };
    sent.push(body.generationConfig);
    if ("thinkingConfig" in body.generationConfig) return new Response(JSON.stringify({ error: { status: "INVALID_ARGUMENT" } }), { status: 400 });
    return new Response(JSON.stringify({ candidates: [{ content: { parts: [{ text: "{}" }] } }] }), { status: 200 });
  }) as unknown as typeof fetch;
  const provider = new GoogleProvider("k", "gemini-9-test", fake);
  assert.equal(await provider.analyze({ ...request, thinking: { level: "minimal" } }), "{}");
  assert.equal("thinkingConfig" in sent[sent.length - 1], false);
  assert.ok(sent.some((config) => "thinkingConfig" in config));
});

test("Einstellung THINKING geht vor und wird geprüft", async () => {
  const { thinkingFor } = await import("../src/index.ts");
  const env = { THINKING: '{"gainplate":"low","resale":1024,"x":"viel","y":-5}' } as Env;
  assert.deepEqual(thinkingFor(env, "gainplate"), { level: "low" });
  assert.deepEqual(thinkingFor(env, "resale"), { budget: 1024 });
  assert.equal(thinkingFor(env, "x"), undefined);
  assert.equal(thinkingFor(env, "y"), undefined);
  assert.equal(thinkingFor({} as Env, "gainplate"), undefined);
});
