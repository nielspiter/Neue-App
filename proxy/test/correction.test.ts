import { test } from "node:test";
import assert from "node:assert/strict";
import { recipe, finalizeCorrection } from "../src/recipes/correction.ts";

test("correction: unsicher gelesen heißt immer prüfen", () => {
  const out = finalizeCorrection({
    work_type: "closed", points_printed: false,
    tasks: [{ verdict: "correct", certainty: "sure", reading_note: "Hunt oder Huxt?", points_awarded: 1, points_max: 1 }],
  }) as any;
  assert.equal(out.tasks[0].certainty, "check");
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
