import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalizeCorrection, cleanMark } from "../src/recipes/correction.ts";

test("correction: unsicher gelesen heißt immer prüfen", () => {
  const out = finalizeCorrection({
    work_type: "closed", points_printed: false,
    tasks: [{ verdict: "correct", certainty: "sure", reading_note: "Hunt oder Huxt?", points_awarded: 1, points_max: 1 }],
  }) as any;
  assert.equal(out.tasks[0].certainty, "check");
});

test("correction: Verdecktes ist immer offen, nie falsch oder nicht bearbeitet", () => {
  for (const work_type of ["closed", "mixed", "open"]) {
    for (const verdict of ["wrong", "unanswered", "partly", "correct"]) {
      const out = finalizeCorrection({
        work_type, points_printed: false,
        tasks: [{ student_answer: "", correct_answer: "My name is Ben.", verdict, certainty: "sure", covered: true, reading_note: "", points_awarded: 0, points_max: 1 }],
      }) as any;
      assert.equal(out.tasks[0].certainty, "check", `${work_type} ${verdict}`);
      assert.ok(["partly", "correct"].includes(out.tasks[0].verdict), `${work_type} ${verdict}`);
    }
  }
  const free = finalizeCorrection({
    work_type: "closed", points_printed: false,
    tasks: [{ student_answer: "", verdict: "unanswered", certainty: "sure", covered: false, points_awarded: 0, points_max: 1 }, { verdict: "wrong", points_awarded: 0, points_max: 1 }],
  }) as any;
  assert.deepEqual(free.tasks.map((t: any) => [t.verdict, t.covered]), [["unanswered", false], ["wrong", false]]);
  assert.equal(free.tasks[0].certainty, "sure");
});

test("correction: Das Rezept erklärt die schwarzen Balken und verlangt covered", () => {
  const text = recipe.system("de");
  for (const part of ["Solid black bars", "drawn by the app", 'set covered to true and certainty to "check"', "Never treat a covered answer as missing, empty, unanswered or wrong", "never take points off", "is not a task"]) {
    assert.ok(text.includes(part), part);
  }
  assert.ok((recipe.schema as any).properties.tasks.items.required.includes("covered"));
});

test("correction: freie Texte nach fester Punkte-Regel", () => {
  const out = finalizeCorrection({
    work_type: "open", points_printed: false,
    tasks: [
      { student_answer: "Yesterday I go to school.", correct_answer: "Yesterday I went to school.", verdict: "wrong", points_awarded: 0, points_max: 1 },
      { student_answer: "We walked home.", correct_answer: "We walked home.", verdict: "partly", points_awarded: 0.5, points_max: 1 },
      { student_answer: "", correct_answer: "", verdict: "wrong", points_awarded: 0.5, points_max: 1 },
    ],
  }) as any;
  assert.deepEqual(out.tasks.map((t: any) => [t.verdict, t.points_awarded]), [["partly", 0.5], ["correct", 1], ["wrong", 0]]);
});

test("correction: Punkte in Grenzen, falsch hat keine Punkte", () => {
  const out = finalizeCorrection({
    work_type: "closed", points_printed: true,
    tasks: [
      { verdict: "wrong", points_awarded: 0.5, points_max: 2 },
      { verdict: "partly", points_awarded: 7, points_max: 3 },
      { verdict: "partly", points_awarded: 1.3, points_max: 3 },
    ],
  }) as any;
  assert.deepEqual(out.tasks.map((t: any) => t.points_awarded), [0, 3, 1.5]);
});

test("correction: Rezept hat den Nachschritt", () => {
  assert.equal(typeof recipe.finalize, "function");
});

test("correction: Position der Antwort auf dem Blatt (mark) im Schema und bereinigt", () => {
  const task = (recipe.schema as any).properties.tasks.items;
  assert.ok(task.required.includes("mark"));
  assert.deepEqual(task.properties.mark.required, ["page", "x", "x_end", "y"]);
  assert.equal(task.properties.mark.additionalProperties, false);
  const out = finalizeCorrection({
    work_type: "closed", points_printed: false,
    tasks: [
      { verdict: "correct", points_awarded: 1, points_max: 1, mark: { page: 1, x: 0.25, x_end: 0.4, y: 0.3 } },
      { verdict: "wrong", points_awarded: 0, points_max: 1, mark: { page: 2, x: 1.4, x_end: 1.5, y: 0.3 } },
      { verdict: "wrong", points_awarded: 0, points_max: 1 },
    ],
  }) as any;
  assert.deepEqual(out.tasks.map((t: any) => t.mark), [
    { page: 1, x: 0.25, x_end: 0.4, y: 0.3 }, { page: 0, x: 0, x_end: 0, y: 0 }, { page: 0, x: 0, x_end: 0, y: 0 },
  ]);
  assert.deepEqual(cleanMark({ page: 0, x: 0.5, y: 0.5 }), { page: 0, x: 0, x_end: 0, y: 0 });
});

test("correction: rechter Rand x_end tolerant (fehlt, ungültig oder links von x → gleich x)", () => {
  assert.deepEqual(cleanMark({ page: 1, x: 0.3, y: 0.5 }), { page: 1, x: 0.3, x_end: 0.3, y: 0.5 });
  assert.deepEqual(cleanMark({ page: 1, x: 0.3, x_end: "0.6", y: 0.5 }), { page: 1, x: 0.3, x_end: 0.3, y: 0.5 });
  assert.deepEqual(cleanMark({ page: 1, x: 0.3, x_end: 1.2, y: 0.5 }), { page: 1, x: 0.3, x_end: 0.3, y: 0.5 });
  assert.deepEqual(cleanMark({ page: 1, x: 0.3, x_end: 0.1, y: 0.5 }), { page: 1, x: 0.3, x_end: 0.3, y: 0.5 });
  assert.deepEqual(cleanMark({ page: 1, x: 0.3, x_end: Number.NaN, y: 0.5 }), { page: 1, x: 0.3, x_end: 0.3, y: 0.5 });
  assert.deepEqual(cleanMark({ page: 2, x: 0.2, x_end: 0.6, y: 0.5 }), { page: 2, x: 0.2, x_end: 0.6, y: 0.5 });
  assert.ok(recipe.system("de").includes("x_end"));
});
