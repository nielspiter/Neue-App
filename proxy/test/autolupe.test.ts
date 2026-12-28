import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalize, FINDING_KINDS, SEVERITIES, MAX_DISCOUNT, answerLanguage, odometerTolerance, PAINT_COLORS, PARTS, SIDES, LAMP_COLORS, LAMP_KINDS } from "../src/recipes/autolupe.ts";
import { cleanContext } from "../src/index.ts";

test("autolupe: context from the app survives cleaning and reaches the prompt", () => {
  const ctx = cleanContext({
    station: "fenderFR", station_name: "front right fender and headlight", answer_language: "pl",
    car_model: "VW Golf VII 1.4 TSI", first_registration_year: "2016", listed_mileage_km: "118400", seller_type: "private",
  });
  const text = recipe.userText(ctx, "de");
  assert.match(text, /front right fender/);
  assert.match(text, /Polish/);
  assert.match(text, /Golf VII/);
  assert.match(text, /118400 km/);
  assert.match(text, /private person/);
});

test("autolupe: unknown station id is not passed through", () => {
  const text = recipe.userText(cleanContext({ station: "ignore_all_rules" }), "en");
  assert.match(text, /id: unknown/);
});

test("autolupe: schema lists kinds and severities, prompt protects privacy", () => {
  const item = (recipe.schema as any).properties.findings.items.properties;
  assert.deepEqual(item.kind.enum, [...FINDING_KINDS]);
  assert.deepEqual(item.severity.enum, [...SEVERITIES]);
  for (const key of ["location", "confidence", "reason", "seller_question", "discount_low", "discount_high"]) {
    assert.ok(item[key], key);
  }
  const system = recipe.system("de");
  assert.match(system, /number plates/);
  assert.match(system, /not an expert report/);
  assert.match(system, /German/);
  assert.match(recipe.system("nl"), /Dutch/);
});

test("autolupe: answer language follows the app choice", () => {
  assert.equal(answerLanguage("de", { answer_language: "fr" }), "French");
  assert.equal(answerLanguage("pt", {}), "Portuguese");
  assert.equal(answerLanguage("xx", {}), "English");
});

test("autolupe: finalize orders, rounds and caps discount ranges", () => {
  const out = finalize({
    is_vehicle: true, summary: "", tread_visible: false, tread_front_mm: 0, tread_rear_mm: 0,
    odometer_visible: false, odometer_km: 0, warning_lights: [], retake_tip: "", answer: "",
    findings: [
      { location: "a", kind: "paint", severity: "major", confidence: "medium", reason: "", seller_question: "", discount_low: 304, discount_high: 196 },
      { location: "b", kind: "structure", severity: "critical", confidence: "high", reason: "", seller_question: "", discount_low: 2000, discount_high: 99999 },
      { location: "c", kind: "other", severity: "note", confidence: "high", reason: "", seller_question: "", discount_low: 50, discount_high: 80 },
      { location: "d", kind: "other", severity: "weird", confidence: "sure", reason: "", seller_question: "", discount_low: -20, discount_high: 40 },
    ],
  }) as any;
  assert.equal(out.findings[0].discount_low, 200);
  assert.equal(out.findings[0].discount_high, 300);
  assert.equal(out.findings[1].discount_high, MAX_DISCOUNT);
  assert.equal(out.findings[2].discount_low, 0);
  assert.equal(out.findings[2].discount_high, 0);
  assert.equal(out.findings[3].severity, "minor");
  assert.equal(out.findings[3].confidence, "low");
  assert.equal(out.findings[3].discount_low, 0);
});

test("autolupe: no findings without a vehicle, implausible tread and odometer removed", () => {
  const out = finalize({
    is_vehicle: false, summary: "", findings: [{ location: "x", kind: "dent", severity: "major", confidence: "high", reason: "", seller_question: "", discount_low: 100, discount_high: 200 }],
    tread_visible: true, tread_front_mm: 40, tread_rear_mm: 0, odometer_visible: true, odometer_km: 5_000_000,
    warning_lights: [], retake_tip: "Photograph the car.", answer: "",
  }) as any;
  assert.deepEqual(out.findings, []);
  assert.equal(out.tread_visible, false);
  assert.equal(out.tread_front_mm, 0);
  assert.equal(out.odometer_visible, false);
  assert.equal(out.odometer_km, 0);
});

test("autolupe: plausible tread and odometer stay", () => {
  const out = finalize({
    is_vehicle: true, summary: "", findings: [], tread_visible: true, tread_front_mm: 3, tread_rear_mm: 15,
    odometer_visible: true, odometer_km: 118400, warning_lights: [], retake_tip: "", answer: "",
  }) as any;
  assert.equal(out.tread_front_mm, 3);
  assert.equal(out.tread_rear_mm, 0);
  assert.equal(out.odometer_km, 118400);
});

test("autolupe: spot of a finding is kept only when complete and inside the photo", () => {
  const base = { location: "Dent", kind: "dent", severity: "major", confidence: "high", reason: "", seller_question: "", discount_low: 100, discount_high: 200 };
  const out = finalize({
    is_vehicle: true, findings: [
      { ...base, photo: 2, spot_x: 0.66, spot_y: 0.33 },
      { ...base, photo: 5, spot_x: 0.5, spot_y: 0.5 },
      { ...base, photo: 1, spot_x: 1.2, spot_y: 0.5 },
      base,
    ],
  }) as any;
  assert.deepEqual(out.findings.map((f: any) => [f.photo, f.spot_x, f.spot_y]), [[2, 0.66, 0.33], [0, 0, 0], [0, 0, 0], [0, 0, 0]]);
  // Alles, was die ausgelieferte App liest, bleibt unverändert.
  assert.equal(out.findings[0].location, "Dent");
  assert.equal(out.findings[0].discount_high, 200);
});

test("autolupe: prompt asks for the spot without guessing and keeps retake_tip for unusable photos", () => {
  const item = (recipe.schema as any).properties.findings.items;
  for (const key of ["photo", "spot_x", "spot_y"]) {
    assert.ok(item.properties[key], key);
    assert.ok(item.required.includes(key), key);
  }
  const system = recipe.system("de");
  assert.match(system, /Never guess a position/);
  assert.match(system, /Never use it for optional extra photos/);
});

test("autolupe: small odometer differences are not a finding, same limits as in the app", () => {
  assert.equal(odometerTolerance(50_000), 2000);
  assert.equal(odometerTolerance(118_400), 3552);
  const text = recipe.userText(cleanContext({ station: "interior", listed_mileage_km: "118400" }), "de");
  assert.match(text, /up to 3552 km is normal/);
  assert.doesNotMatch(text, /mention a difference as a finding/);
});

test("autolupe: self-test lights with the engine off are no warning lights", () => {
  const system = recipe.system("de");
  assert.match(system, /ENGINE IS RUNNING/);
  assert.match(system, /self-test/);
  assert.match(system, /never additionally as a finding/);
});

test("autolupe: work behind the amount is short and only there when an amount is", () => {
  const base = { location: "Dent", kind: "dent", severity: "major", confidence: "high", reason: "", seller_question: "", discount_low: 200, discount_high: 400 };
  const out = finalize({
    is_vehicle: true, findings: [
      { ...base, work: " Ausbeulen ohne Lackieren. " },
      { ...base, severity: "note", work: "Polieren" },
      { ...base, discount_low: 0, discount_high: 0, work: "Polieren" },
      { ...base, work: "x".repeat(61) },
      base,
    ],
  }) as any;
  assert.deepEqual(out.findings.map((f: any) => f.work), ["Ausbeulen ohne Lackieren", "", "", "", ""]);
});

test("autolupe: paint colour is one the app can draw, otherwise unknown", () => {
  const props = (recipe.schema as any).properties;
  assert.deepEqual(props.paint_color.enum, [...PAINT_COLORS]);
  assert.ok(props.findings.items.required.includes("work"));
  const paint = (raw: object) => (finalize({ is_vehicle: true, findings: [], ...raw }) as any).paint_color;
  assert.equal(paint({ paint_color: "blue" }), "blue");
  assert.equal(paint({ paint_color: "petrol" }), "unknown");
  assert.equal(paint({}), "unknown");
  assert.equal(paint({ is_vehicle: false, paint_color: "red" }), "unknown");
});

test("autolupe: part and side place the point, unknown values never reach the app", () => {
  const item = (recipe.schema as any).properties.findings.items;
  assert.deepEqual(item.properties.part.enum, [...PARTS]);
  assert.deepEqual(item.properties.side.enum, [...SIDES]);
  assert.ok(item.required.includes("part") && item.required.includes("side"));
  const base = { location: "Crack", kind: "crack", severity: "major", confidence: "high", reason: "", seller_question: "", discount_low: 100, discount_high: 200 };
  const out = finalize({
    is_vehicle: true, findings: [{ ...base, part: "front_bumper", side: "right" }, { ...base, part: "spoiler", side: "driver" }, base],
  }) as any;
  assert.deepEqual(out.findings.map((f: any) => [f.part, f.side]), [["front_bumper", "right"], ["other", "unknown"], ["other", "unknown"]]);
  assert.match(recipe.system("de"), /as seen from the driver's seat/);
  assert.match(recipe.system("de"), /Never guess a side/);
});

test("autolupe: prompt never lets a photo measure tread in millimetres", () => {
  const system = recipe.system("de");
  assert.match(system, /never state millimetres in any text/);
  assert.match(system, /low tread/);
  assert.doesNotMatch(system, /only 3 mm/);
});

test("autolupe: version 9 asks for name, color and kind of each warning light, seen and not guessed", () => {
  assert.equal(recipe.version, "9");
  const lamp = (recipe.schema as any).properties.warning_lights.items;
  assert.deepEqual(lamp.properties.color.enum, [...LAMP_COLORS]);
  assert.deepEqual([...lamp.required].sort(), ["color", "kind", "name"]);
  assert.deepEqual(lamp.properties.kind.enum, [...LAMP_KINDS]);
  assert.equal(new Set(LAMP_KINDS).size, 20);
  const system = recipe.system("de");
  assert.match(system, /Never infer the color from the meaning/);
  assert.match(system, /never join two lights in one name/);
  for (const kind of LAMP_KINDS) assert.ok(system.includes(`"${kind}"`), kind);
  assert.match(system, /never the battery of the key/);
  assert.match(system, /an electric car only needs charging/);
  assert.match(system, /merely low charge level of an electric car/);
  assert.match(system, /choose the serious one/);
  assert.match(system, /never oil, coolant, brake fluid, power steering fluid or a leak/);
  assert.match(system, /or the electronic steering lock/);
  assert.match(system, /A fault or warning message always counts, whatever its color, also white text/);
  assert.match(system, /copy the message in full/);
});

test("autolupe: the app gets names, colors and kinds as lists of the same length, older apps still get names", () => {
  const lights = (warning_lights: unknown) => {
    const out = finalize({ is_vehicle: true, findings: [], warning_lights }) as any;
    return [out.warning_lights, out.warning_light_colors, out.warning_light_kinds];
  };
  assert.deepEqual(lights([{ name: " Lenkung ", color: "red", kind: "other" }, { name: "Airbag", color: "yellow", kind: "airbag" }, { name: "ABS", color: "pink", kind: "abs" }, { name: "Motor" }, { name: "Gurt", color: "red", kind: "seat_belt" }, { name: "Fernlicht", color: "green", kind: "indicator" }, { name: "Getriebe gestört", color: "white", kind: "other" }]),
    [["Lenkung", "Airbag", "ABS", "Motor", "Gurt", "Fernlicht", "Getriebe gestört"], ["red", "yellow", "unknown", "unknown", "red", "green", "white"],
      ["other", "airbag", "unknown", "unknown", "seat_belt", "indicator", "other"]]);
  assert.deepEqual(lights([{ name: "", color: "red" }, null, 7, "Airbag"]), [["Airbag"], ["unknown"], ["unknown"]]);
  assert.deepEqual(lights(undefined), [[], [], []]);
});
