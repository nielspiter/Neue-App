import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, SCRIPTS, EVENT_KINDS } from "../src/recipes/zeilenweise.ts";
import { recipe as translate, sourceName } from "../src/recipes/zeilenweise_uebersetzen.ts";
import { cleanContext, handleAnalyze } from "../src/index.ts";

test("zeilenweise: schema lists all scripts and event kinds the app knows", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.script.enum, [...SCRIPTS]);
  assert.deepEqual(props.events.items.properties.kind.enum, [...EVENT_KINDS]);
  const line = props.lines.items.properties;
  for (const key of ["original", "modern", "translation", "legibility", "top", "bottom", "uncertain_words"]) assert.ok(line[key], key);
});

test("zeilenweise: prompt forbids invented names and targets the chosen language", () => {
  assert.match(recipe.system("de"), /Never invent names, dates or places/);
  assert.match(recipe.system("en"), /English/);
  assert.match(recipe.userText(cleanContext({}), "en"), /English/);
  const text = recipe.userText(cleanContext({ description: "Brief meiner Urgroßmutter" }), "de");
  assert.match(text, /Urgroßmutter/);
});

test("zeilenweise: translation target comes from the app's choice, also Dutch and Polish", () => {
  assert.match(recipe.userText(cleanContext({ target_language: "pl" }), "de"), /TARGET LANGUAGE for translation: Polish/);
  assert.match(recipe.userText(cleanContext({ target_language: "nl" }), "de"), /Dutch/);
  assert.match(recipe.userText(cleanContext({}), "fr"), /TARGET LANGUAGE for translation: French/);
  assert.match(recipe.system("pl"), /summary and note in Polish/);
  assert.doesNotMatch(recipe.system("de"), /undefined/);
});

test("zeilenweise: uncertain words carry their place in both texts, old fields stay (older app versions)", () => {
  const props = (recipe.schema as any).properties;
  const word = props.lines.items.properties.uncertain_words.items.properties;
  for (const key of ["text", "readings", "term"]) assert.ok(word[key], `alt: ${key}`);
  for (const key of ["text_original", "nth_original", "text_modern", "nth_modern"]) assert.ok(word[key], `neu: ${key}`);
  assert.deepEqual(Object.keys(word.readings.items.properties), ["text", "modern", "confidence"]);
  const event = props.events.items.properties;
  for (const key of ["kind", "person", "date", "place", "quote", "uncertain", "page", "line"]) assert.ok(event[key], key);
  assert.match(recipe.system("de"), /never a part of a longer word/);
});

test("zeilenweise: every line names its column, and the order of columns and marginal notes is fixed", () => {
  const line = (recipe.schema as any).properties.lines.items;
  for (const key of ["left", "right"]) {
    assert.equal(line.properties[key].type, "number", key);
    assert.ok(line.required.includes(key), key);
  }
  assert.match(recipe.system("de"), /a line never runs across two columns/);
  assert.match(recipe.system("de"), /Marginal notes: return each as its own line/);
  assert.equal(recipe.version, "3");
});

test("zeilenweise: worked-out dates are reported as uncertain, old month names are not misread", () => {
  const text = recipe.system("de");
  assert.match(text, /7ber = September/);
  assert.match(text, /Republican calendar[^.]*set uncertain: true/);
  assert.match(text, /Keep Julian \(old style\) dates exactly as written/);
  assert.match(text, /write YYYY-MM/);
});

const env = { PROVIDER: "openai", OPENAI_MODEL: "x", ANTHROPIC_MODEL: "y", APP_SHARED_SECRET: "s" } as any;
const ask = (context: Record<string, string>) =>
  new Request("https://x/v1/analyze", {
    method: "POST",
    headers: { "x-app-secret": "s" },
    body: JSON.stringify({ app: "zeilenweise_uebersetzen", locale: "de", images: [], context }),
  });

test("zeilenweise_uebersetzen: lines go out in order without a photo and come back under their keys", async () => {
  let seen: any;
  const provider = {
    name: "fake",
    async analyze(request: any) {
      seen = request;
      return JSON.stringify({ lines: [
        { key: "aa", translation: "Chère mère !" },
        { key: "line_ab", translation: " Nous sommes arrivés hier. " },
        { key: "ab", translation: "doppelt" },
        { key: "zz", translation: "nie gefragt" },
      ] });
    },
  };
  const context = { description: "lines", target_language: "fr", source_language: "de", line_ab: "Wir sind gestern angekommen.", line_aa: "Liebe Mutter!", line_ac: "  " };
  const res = await handleAnalyze(ask(context), env, provider as any);
  assert.equal(res.status, 200);
  const body = (await res.json()) as any;
  assert.deepEqual(body.result.lines, [
    { key: "aa", translation: "Chère mère !" },
    { key: "ab", translation: "Nous sommes arrivés hier." },
  ]);
  assert.equal(seen.imagesBase64.length, 0);
  assert.match(seen.userText, /TARGET LANGUAGE: French/);
  assert.match(seen.userText, /SOURCE LANGUAGE: German/);
  assert.match(seen.userText, /Lines \(2\):\naa: Liebe Mutter!\nab: Wir sind/);
});

test("zeilenweise_uebersetzen: Latin is named, unknown target falls back to the app language, empty answer is an error", async () => {
  assert.equal(sourceName("la"), "Latin");
  assert.equal(sourceName("xx"), "the language of the lines");
  assert.match(translate.userText(cleanContext({ line_aa: "Anno Domini", target_language: "pl" }), "de"), /Polish/);
  const res = await handleAnalyze(ask({ description: "lines", line_aa: "x" }), env, { name: "f", analyze: async () => "{}" } as any);
  assert.equal(res.status, 502);
});
