import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, "..");

const seed = JSON.parse(fs.readFileSync(path.join(root, "shared/seed-data.json"), "utf8"));
const fixtures = JSON.parse(fs.readFileSync(path.join(root, "shared/contract-fixtures.json"), "utf8"));

const calc = require(path.join(root, "preview/calculators.js"));
const engine = require(path.join(root, "preview/counter-engine.js"));
const { createStore, isoNowUTC } = require(path.join(root, "preview/store.js"));

test("gauge calculator matches shared golden fixtures", () => {
  for (const tc of fixtures.gaugeCases) {
    const res = calc.calculateGauge(tc.input);
    assert.ok(Math.abs(res.stitchesPerUnit - tc.expected.stitchesPerUnit) < 0.001, `${tc.name}: stitchesPerUnit`);
    assert.ok(Math.abs(res.rowsPerUnit - tc.expected.rowsPerUnit) < 0.001, `${tc.name}: rowsPerUnit`);
    assert.ok(Math.abs(res.exactStitches - tc.expected.exactStitches) < 0.001, `${tc.name}: exactStitches`);
    assert.equal(res.recommendedCastOn, tc.expected.recommendedCastOn, `${tc.name}: recommendedCastOn`);
    assert.equal(res.recommendedRows, tc.expected.recommendedRows, `${tc.name}: recommendedRows`);
  }
});

test("yardage estimator matches shared golden fixtures", () => {
  for (const tc of fixtures.yardageCases) {
    const res = calc.estimateYardage(tc.input);
    assert.deepEqual(res, tc.expected, tc.name);
  }
});

test("yarn substitution matches shared golden fixtures", () => {
  for (const tc of fixtures.substitutionCases) {
    const res = calc.calculateSubstitution(tc.input);
    assert.equal(res.totalYardsNeeded, tc.expected.totalYardsNeeded, `${tc.name}: totalYardsNeeded`);
    assert.equal(res.substituteSkeinsNeeded, tc.expected.substituteSkeinsNeeded, `${tc.name}: substituteSkeinsNeeded`);
    assert.equal(res.leftoverYards, tc.expected.leftoverYards, `${tc.name}: leftoverYards`);
    assert.equal(res.weightMismatchWarning !== null, tc.expected.hasWarning, `${tc.name}: hasWarning`);
    if (tc.expected.warningContains) {
      assert.ok(res.weightMismatchWarning.includes(tc.expected.warningContains), `${tc.name}: warningContains`);
    }
  }
});

test("needle conversion matches shared golden fixtures and seed table", () => {
  for (const tc of fixtures.needleCases) {
    const match = calc.closestNeedle(tc.mm, seed.needleConversions);
    assert.equal(match.us, tc.expectedUS, `${tc.name}: US`);
    assert.equal(match.uk, tc.expectedUK, `${tc.name}: UK`);
  }
  assert.equal(calc.DEFAULT_NEEDLE_TABLE.length, seed.needleConversions.length);
});

test("counter engine matches shared linked-counter and reminder fixtures", () => {
  for (const tc of fixtures.counterAdvanceCases) {
    const res = engine.advanceMainRow(tc.initial, tc.delta);
    assert.equal(res.counter.currentRow, tc.expected.currentRow, `${tc.name}: currentRow`);
    assert.equal(res.wrapAlerts.length, tc.expected.wrapAlertsCount, `${tc.name}: wrapAlertsCount`);
    assert.deepEqual(
      res.activeReminders.map(r => r.title),
      tc.expected.activeReminderTitlesAtNewRow,
      `${tc.name}: activeReminders`
    );
    assert.equal(res.counter.linkedCounters.length, tc.expected.linkedValues.length, `${tc.name}: linked count`);
    for (const expectedLinked of tc.expected.linkedValues) {
      const actual = res.counter.linkedCounters.find(c => c.name === expectedLinked.name);
      assert.ok(actual, `${tc.name}: missing ${expectedLinked.name}`);
      assert.equal(actual.currentValue, expectedLinked.currentValue, `${tc.name}/${expectedLinked.name}: currentValue`);
      assert.equal(actual.completedCycles, expectedLinked.completedCycles, `${tc.name}/${expectedLinked.name}: completedCycles`);
    }
  }
});

test("stitch chart active row and RS/WS direction match shared fixtures", () => {
  for (const tc of fixtures.chartRowCases) {
    const state = engine.chartState(tc.mode, tc.startRow, tc.rowCount, tc.projectRow);
    assert.equal(state.isActive, tc.expected.isActive, `${tc.name}: isActive`);
    assert.equal(state.activeRowIndex, tc.expected.activeRowIndex, `${tc.name}: activeRowIndex`);
    assert.equal(state.activeRowNumber, tc.expected.activeRowNumber, `${tc.name}: activeRowNumber`);
    assert.equal(state.repeatNumber, tc.expected.repeatNumber, `${tc.name}: repeatNumber`);
    assert.equal(state.isRightSide, tc.expected.isRightSide, `${tc.name}: isRightSide`);
    assert.equal(state.arrowSymbol, tc.expected.arrowSymbol, `${tc.name}: arrowSymbol`);
  }
});

test("store export/import backup round-trip and strict ISO-8601 UTC dates", () => {
  const iso = isoNowUTC();
  assert.match(iso, /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/);

  let saved = null;
  const mem = { load: () => saved, save: (t) => { saved = t; } };
  const store1 = createStore(seed, engine, mem);
  const beanieID = "20000000-0000-4000-8000-000000000002";

  store1.incrementRow(beanieID, 2);
  store1.incrementQuick(5);
  store1.recordSessionTime(beanieID, 90, 2);
  const json = store1.exportSnapshotJSON();
  assert.ok(!/\.\d{3}Z/.test(json), "Exported JSON must not contain fractional milliseconds");

  const store2 = createStore(seed, engine, { load: () => null, save: () => {} });
  store2.importSnapshotJSON(json);
  assert.equal(store2.getProject(beanieID).counter.currentRow, 20);
  assert.equal(store2.snapshot.quickCounter.currentRow, 5);
  assert.equal(store2.getProject(beanieID).totalTrackedSeconds, 3330);
});
