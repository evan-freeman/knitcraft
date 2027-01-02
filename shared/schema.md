# KnitCraft Shared Data & Contract Schema (`schemaVersion: 2`)

Rather than introducing a WebAssembly runtime to share ~200 lines of logic, KnitCraft uses a **shared JSON data layer + golden contract tests** consumed by both the native Swift 6 iOS app and the zero-dependency GitHub Pages browser preview.

## Files

- `shared/seed-data.json` — Single source of truth for starter projects, yarn presets, stash, needles, shopping list, tutorials, stitch patterns, abbreviations, needle conversions, and quick counter defaults.
  - **iOS**: Bundled directly inside `KnitCraft.app` and decoded by `SeedLoader`.
  - **Web**: Compiled into `preview/data.js` via `python3 scripts/sync_shared_data.py` so `preview/index.html` keeps working offline over `file://` as well as on GitHub Pages.
- `shared/contract-fixtures.json` — Golden test vectors for calculators (`gauge`, `yardage`, `substitution`, `needle lookup`), `CounterEngine` (linked counter auto-wrap, `startRow` gating, rewind clamping, row reminders), and `StitchChart` active row / RS-WS direction.
  - **iOS**: Verified in `KnitCraftTests` using Swift Testing (`import Testing`, `@Test`, `#expect`).
  - **Web**: Verified in `tests/contract.test.mjs` using `node --test`.

## Portable Backup Snapshot (`AppSnapshot` v2)

Both iOS and Web export and import the exact same JSON shape:

```json
{
  "schemaVersion": 2,
  "projects": [...],
  "stashYarns": [...],
  "needles": [...],
  "shoppingList": [...],
  "completedGuideStepIDs": ["41000000-..."],
  "quickCounter": {
    "currentRow": 0,
    "targetRows": 40,
    "repeatCount": 0,
    "repeatCycleLength": 4,
    "autoWrapRepeat": true,
    "stitchCount": 20,
    "linkedCounters": [],
    "rowReminders": []
  }
}
```

## Interoperability Rules

1. **Strict ISO-8601 UTC Timestamps**: Always emit `YYYY-MM-DDTHH:MM:SSZ` **without** fractional milliseconds (`Swift.JSONDecoder.DateDecodingStrategy.iso8601` rejects `.000Z`).
2. **UUIDs**: All identifiers are standard lowercase RFC-4122 UUID strings.
3. **Colors**: 6-digit uppercase hex strings without a leading `#` (e.g., `"B85D43"`).
4. **Stitch Chart Ordering**: `rows` are stored **bottom-up** (`rows[0]` is chart Row 1). UIs render from the top row down to Row 1 so advancing the row counter moves the active highlighter upward.
   - `inTheRound`: every row is Right Side (`RS`), read right-to-left (`←`).
   - `flat`: odd rows are `RS` (`←`), even rows are `WS` (`→`).

## Commands

```bash
# Regenerate preview/data.js after editing shared/seed-data.json
python3 scripts/sync_shared_data.py

# Verify preview/data.js, schemas, and shared fixtures (runs in CI)
python3 scripts/sync_shared_data.py --verify
```
