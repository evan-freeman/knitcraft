# KnitCraft

**KnitCraft** is a lean, modern **Swift 6 / SwiftUI** iOS knitting companion proof of concept paired with a **zero-dependency browser preview on GitHub Pages** — built to demonstrate what agentic workflows can plan, architect, test, and ship end-to-end.

> **Try it right now in your browser:** **[evan-freeman.github.io/knitcraft](https://evan-freeman.github.io/knitcraft/)** — no Mac, Xcode, or iPhone required. Changes save locally in your browser and can be exported as JSON straight into the iOS app.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/projects.png" alt="KnitCraft Projects tab with 4 focused tabs, time knit metric, and chart badges" width="210"><br><sub><strong>Projects</strong></sub></td>
    <td align="center"><img src="docs/screenshots/chart-and-counters.png" alt="Linked secondary counters, row reminders, and bottom-up Fair Isle stitch chart" width="210"><br><sub><strong>Charts & Linked Counters</strong></sub></td>
    <td align="center"><img src="docs/screenshots/focus-mode.png" alt="Focus Mode with live session stopwatch, reminder banner, active chart strip, and Undo" width="210"><br><sub><strong>Focus Mode & Timer</strong></sub></td>
    <td align="center"><img src="docs/screenshots/tools.png" alt="Tools tab with standalone Quick Swatch Counter and portable Web/iOS JSON backup" width="210"><br><sub><strong>Quick Counter & Backup</strong></sub></td>
  </tr>
</table>

## What's Inside (4 Focused Tabs)

- **Projects** — 4 curated projects (*Nordic Fair Isle Beanie*, *Heirloom Cable Knit Throw*, *Weekend Raglan Cardigan*, *Cozy Fisherman Rib Scarf*) with status filters, search, tracked time stats, and project creation:
  - **Linked Secondary Counters & Row Reminders** — Track *"at the same time"* pattern rules (e.g., motif repeats, cable twists, raglan increases, crown decreases) with `startRow` gating, auto-wrap cycle tracking, and active reminder banners.
  - **Interactive Stitch & Colorwork Chart Tracker** — Bottom-up knitting chart grids synced to your row counter with automatic Right Side (`RS ←`) and Wrong Side (`WS →`) direction indicators and repeat counts.
  - **Focus Mode** — Distraction-free counter with a live **session stopwatch** & `min/row` pace, active chart row strip, one-tap **Undo**, Keep Screen Awake (`isIdleTimerDisabled` on iOS / Screen Wake Lock API on Web), and keyboard shortcuts (`Space`/`↑`, `↓`, `Z`, `Esc`) on the web.
  - **Steps & Stash Check** — Checklists with tappable abbreviation definitions (`k2tog`, `C4F`, `m1l`, etc.) and one-tap *Add Missing Materials to Shopping List*.
- **Stash** — Track owned yarn skeins/dye lots/yardage (with quick-fill yarn presets), needles & hooks inventory, and a shopping list with one-tap *Move Purchased to Stash*.
- **Guides** — 6 essential beginner-to-intermediate tutorials with progress tracking, 6 classic stitch patterns with procedural `Canvas` previews, and 24 searchable CYC knitting abbreviations.
- **Tools** — Standalone **Quick Swatch Counter** (with Undo), **Gauge & Cast-On Calculator**, **Yardage & Skein Estimator**, **Yarn Substitution Calculator**, **US/mm/UK Needle Converter**, **CYC Weight Chart**, and **Portable JSON Backup (iOS ↔ Web)**.

## How This PoC Is Structured (Why Shared JSON Instead of SwiftWasm?)

Rather than pulling in a heavy Swift-to-WebAssembly toolchain (tens of MB of `Foundation` runtime just to share ~200 lines of math), KnitCraft uses the pragmatic sweet spot:

- **One canonical data source ([`shared/`](shared/))** — `seed-data.json` feeds both the native iOS app (`Bundle.main`) and `preview/data.js` (generated & verified by `scripts/sync_shared_data.py`).
- **One set of golden contract tests ([`shared/contract-fixtures.json`](shared/contract-fixtures.json))** — Identical test vectors for gauge math, yardage, substitution, linked counters, row reminders, and chart RS/WS direction run in **both** Swift Testing (`KnitCraftTests`) and Node 22 (`tests/contract.test.mjs`).
- **Thin, readable parallel UIs** — Native Swift 6 / SwiftUI (`KnitCraft/`) alongside clean classic JS modules (`preview/`) that run both on GitHub Pages **and** offline by double-clicking `preview/index.html` (`file://`).
- **Portable backups** — Export/Import the exact same `AppSnapshot` (`schemaVersion: 2`) JSON with strict ISO-8601 UTC dates between Web and iOS.

```text
shared/
├── seed-data.json           # Single source of truth for iOS & Web
├── contract-fixtures.json   # Shared golden test vectors
└── schema.md                # Schema v2 interoperability rules
KnitCraft/                   # Swift 6 / iOS 18+ / SwiftUI (zero dependencies)
├── Models/                  # Pure Sendable Codable value types
├── Data/SeedLoader.swift    # Loads bundled shared/seed-data.json
├── Services/                # KnittingCalculators, CounterEngine, Persistence (Mutex)
├── Store/KnitCraftStore.swift
└── Views/                   # Projects (+ StitchChartView & FocusCounterView), Stash, Guides, Tools
KnitCraftTests/              # Swift Testing (@Suite, @Test, #expect)
preview/                     # Parallel zero-dependency browser app (GitHub Pages + offline file://)
├── index.html, styles.css
├── data.js                  # Generated from shared/seed-data.json
└── calculators.js, counter-engine.js, store.js, canvas-art.js, app.js
tests/contract.test.mjs      # Node 22 golden fixture tests
scripts/
├── sync_shared_data.py      # Validates shared/ and syncs preview/data.js
└── generate_xcodeproj.py    # Deterministic Xcode project generator & verifier
```

## Architecture Highlights (iOS)

- **Toolchain:** Swift 6 language mode (`SWIFT_VERSION = 6.0`, `SWIFT_APPROACHABLE_CONCURRENCY = YES`, `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated`), **iOS 18.0+ minimum** (builds on **Xcode 26 / 27** and inherits iOS 26 Liquid Glass automatically).
- **Modern APIs:** `@Observable`, iOS 18+ `Tab` API, `Synchronization.Mutex` (zero `@unchecked Sendable`), `FileDocument` (`fileExporter`/`fileImporter`), and **Swift Testing** (`import Testing`).
- **Zero third-party packages.**

## Running Locally

### Option 1: Browser Preview (Windows / Linux / Mac — No Xcode Needed)
- **Live:** Open **[https://evan-freeman.github.io/knitcraft/](https://evan-freeman.github.io/knitcraft/)**
- **Offline:** Clone the repo and double-click `preview/index.html` in any browser.

### Option 2: Verify Shared Data & Contract Tests
```bash
python3 scripts/sync_shared_data.py --verify
python3 scripts/generate_xcodeproj.py --verify
node --test tests/contract.test.mjs
```

### Option 3: Build & Run on iOS (Mac + Xcode 26 or Xcode 27)
```bash
git clone https://github.com/evan-freeman/knitcraft.git
cd knitcraft
open KnitCraft.xcodeproj
```
1. Select the **`KnitCraft`** scheme and an iPhone Simulator running **iOS 18+** (or your iPhone via *Signing & Capabilities → Automatically manage signing*).
2. Press **`Cmd + R`** to run, or **`Cmd + U`** to execute the Swift Testing suite.

## Continuous Integration

Every push and pull request runs [`.github/workflows/ios-ci.yml`](.github/workflows/ios-ci.yml):
- **`ubuntu-latest`**: verifies `shared/` ↔ `preview/data.js` sync, Xcode project integrity, and Node 22 golden contract tests.
- **`macos-26`**: builds and runs the full **Swift Testing** suite on an iOS Simulator.

Merges to `main` touching `preview/**` or `shared/**` automatically deploy via [`.github/workflows/pages.yml`](.github/workflows/pages.yml).

## Roadmap (Open Issues)

Completed Sprint 1 PoC issues are linked to the upgrade PR; next-step ideas stay open in **[GitHub Issues (`v2-roadmap`)](https://github.com/evan-freeman/knitcraft/issues?q=is%3Aopen+label%3Av2-roadmap)**:
- PDF pattern reader with movable row highlighter (`PDFKit`)
- Apple Watch companion & Lock Screen Live Activity (`ActivityKit`)
- Hands-free voice row counting (`Speech` / Web Speech API)
- Leftover-yarn stash matcher (*"What can I knit with X yards?"*)
- iCloud sync across iPhone and iPad (`CloudKit`)
