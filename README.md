# KnitCraft

**KnitCraft** is a native iOS 17+ SwiftUI knitting companion app built around a warm yarn-studio aesthetic. It brings together a browsable catalog of yarns and tools, project workspaces with live row counters and checklists, interactive step-by-step knitting tutorials, personal stash & shopping management, and essential knitting calculators — all persisted locally on-device with zero third-party dependencies.

> **Live Preview:** Try the interactive browser preview directly on **[GitHub Pages](https://evan-freeman.github.io/knitcraft/)** — no Xcode or iPhone required.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/projects.png" alt="KnitCraft Projects tab showing active projects, row counts, and progress bars" width="260"><br><sub><strong>Projects</strong></sub></td>
    <td align="center"><img src="docs/screenshots/catalog.png" alt="KnitCraft Catalog tab showing curated yarns with color swatches and weights" width="260"><br><sub><strong>Catalog</strong></sub></td>
    <td align="center"><img src="docs/screenshots/guides.png" alt="KnitCraft Guides tab showing beginner knitting tutorials and stitch previews" width="260"><br><sub><strong>Guides</strong></sub></td>
  </tr>
</table>

## Features

- **Projects (`Projects` tab)**
  - 6 curated sample projects spanning beginner to advanced (scarf, Fair Isle beanie, raglan cardigan, cable throw, cotton market tote, and merino socks)
  - Status filters (`Planned`, `In Progress`, `Paused`, `Completed`), search, stats ribbon, and custom project creation/editing
  - Interactive **Row & Repeat Counter** with haptic feedback, repeat-cycle auto-wrapping, stitch count tracking, and distraction-free **Focus Mode** with *Keep Screen Awake*
  - Step-by-step pattern checklists with tappable abbreviation definitions (`CO`, `k2tog`, `ssk`, `m1l`, `C4F`, and more)
  - Built-in **Materials & Stash Check** that detects shortages and adds missing yarn/needles straight to your Shopping List
- **Catalog (`Catalog` tab)**
  - 24 curated products across **Yarn** (10 lines covering Lace `#0` through Super Bulky `#6` with multi-swatch colorways), **Needles** (5), **Crochet Hooks** (2), **Notions** (5), and **Complete Knit Kits** (2)
  - Filter by category and CYC yarn weight, sort by featured/price/name, and add custom yarns or tools
  - Product detail screens with interactive `Canvas`-rendered yarn skein banners, colorway swatch pickers, specs, care instructions, linked projects, and one-tap **Add to Stash**, **Add to List**, or **Start Project**
- **Guides (`Guides` tab)**
  - 8 interactive **step-by-step knitting tutorials** (yarn labels, long-tail cast on, knit/garter, purl/stockinette, bind off, ribbing & color changes, increases/decreases, and knitting in the round/wet blocking)
  - Toggle between **Guided Walkthrough Cards** (with pro tips and progress dots) and **Full Checklist Mode**
  - 6 classic **Stitch Patterns** with procedural `Canvas` stitch previews, cast-on multiples, and row-by-row instructions
  - Searchable reference of **24 CYC knitting abbreviations**
- **Stash (`Stash` tab)**
  - **Yarn Stash** inventory tracking dye lots, storage location, total skeins, and total yardage/meters with quick `±0.5` skein steppers
  - **Needle & Hook Inventory** grouped by type (`Circular`, `Straight`, `DPN`, `Interchangeable`, `Hook`) with US/mm sizing and active-project tags
  - **Shopping List** with estimated subtotal, quantity steppers, and a one-tap **Move Purchased to Stash & Needles** workflow (merging matching yarn colorways automatically)
- **Tools (`Tools` tab)**
  - **Gauge & Cast-On Calculator** (inches/cm toggle + stitch-multiple rounding)
  - **Yardage & Skein Estimator** (project type, size, CYC weight, catalog yarn picker, optional 10% safety buffer)
  - **Yarn Substitution Calculator** (with automatic weight-mismatch warnings)
  - **US / mm / UK Needle Size Converter** & **CYC Weight Chart (0–7)**

## Architecture

- **Platform:** iOS 17.0+, Swift 5, SwiftUI (`@MainActor @Observable`, no SwiftData macros, zero external packages)
- **Persistence:** Atomic JSON storage at `Application Support/KnitCraft/knitcraft_store.json` via [`StorePersistence`](KnitCraft/Services/PersistenceService.swift), with `InMemoryPersistence` for tests and SwiftUI previews
- **UI & Graphics:** Native `TabView`, adaptive light/dark terracotta palette (`KnitTheme`), and procedural SwiftUI `Canvas` stitch textures and yarn swatch badges
- **Testing:** `XCTest` suites covering calculators, `KnitCraftStore` workflows, JSON persistence round-trips, and seed data integrity

```text
KnitCraft/
├── KnitCraftApp.swift
├── ContentView.swift
├── Assets.xcassets/
├── Theme/
│   ├── Theme.swift
│   └── StitchArtworkView.swift
├── Models/
│   ├── CatalogProduct.swift
│   ├── KnittingProject.swift
│   ├── KnittingGuide.swift
│   ├── StashAndShopping.swift
│   └── AppSnapshot.swift
├── Services/
│   ├── PersistenceService.swift
│   └── KnittingCalculators.swift
├── Data/
│   ├── SeedCatalog.swift
│   ├── SeedProjects.swift
│   └── SeedGuides.swift
├── Store/
│   └── KnitCraftStore.swift
└── Views/
    ├── Projects/
    ├── Catalog/
    ├── Guides/
    ├── Stash/
    └── Tools/
KnitCraftTests/
├── KnittingCalculatorsTests.swift
├── KnitCraftStoreTests.swift
└── SeedDataIntegrityTests.swift
preview/
└── index.html              # Zero-dependency offline browser preview
scripts/
└── generate_xcodeproj.py
project.yml
.github/workflows/ios-ci.yml
```

---

## Preview in Your Browser (Windows / Linux / Mac — No Xcode Needed)

Try KnitCraft right now in the **[live browser preview on GitHub Pages](https://evan-freeman.github.io/knitcraft/)** — it mirrors all 5 tabs, 24 catalog products, 6 projects, 8 step-by-step guides, stash/shopping workflows, calculators, procedural `<canvas>` stitch previews, Light/Dark mode, and an iPhone/Wide toggle. Changes persist locally in your browser's `localStorage` (use **Tools → Restore Starter Demo Data** anytime).

To run the same self-contained preview offline ([`preview/index.html`](preview/index.html)) with zero build tools or internet required:

1. Clone or download the repo:
   ```bash
   git clone https://github.com/evan-freeman/knitcraft.git
   ```
2. Double-click **`preview/index.html`** to open it in Chrome, Edge, Firefox, or Safari.

---

## Step-by-Step Instructions to Build & Run (iOS / Xcode)

### 1. Prerequisites
- A Mac running **macOS 14 (Sonoma)** or newer
- **Xcode 15 or Xcode 16** installed from the Mac App Store
- An iOS Simulator runtime (installed via Xcode → *Settings → Components*) or a physical iPhone running **iOS 17.0+**

### 2. Clone the Repository
Open Terminal on your Mac and clone this repository:

```bash
git clone https://github.com/evan-freeman/knitcraft.git
cd knitcraft
```

### 3. Open in Xcode
Double-click `KnitCraft.xcodeproj`, or open it from Terminal:

```bash
open KnitCraft.xcodeproj
```

Xcode loads the `KnitCraft` app target, `KnitCraftTests` unit test target, and shared `KnitCraft` scheme automatically.

### 4. Run on the iOS Simulator
1. In Xcode's top toolbar, select the **`KnitCraft`** scheme.
2. Choose any iPhone Simulator running iOS 17+ (for example, *iPhone 16*).
3. Press **`Cmd + R`** (or click the **Play** button) to build and launch KnitCraft.

### 5. Run on Your Physical iPhone
1. Connect your iPhone to your Mac via USB (or pair over Wi-Fi in *Window → Devices and Simulators*).
2. Select the **`KnitCraft`** project in the left navigator → **`KnitCraft` target → Signing & Capabilities**.
3. Check **Automatically manage signing**, choose your Apple ID under **Team** (a free *Personal Team* works), and update **Bundle Identifier** if Xcode reports it is already in use.
4. Select your iPhone as the run destination in the toolbar and press **`Cmd + R`**.
5. On your iPhone, if prompted:
   - Enable **Settings → Privacy & Security → Developer Mode**.
   - Trust your developer certificate under **Settings → General → VPN & Device Management**.

### 6. Run the Unit Tests
- **In Xcode:** Press **`Cmd + U`** to execute `KnitCraftTests` on the simulator.
- **From Terminal:**
  ```bash
  xcodebuild test \
    -project KnitCraft.xcodeproj \
    -scheme KnitCraft \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    CODE_SIGNING_ALLOWED=NO
  ```

### 7. Regenerating the Xcode Project (After Adding New Files)
If you add or move Swift files, regenerate and verify `KnitCraft.xcodeproj` using either the bundled zero-dependency Python script or XcodeGen:

```bash
# Option A: Bundled Python generator (validates every file, UUID, and scheme)
python3 scripts/generate_xcodeproj.py

# Verify only
python3 scripts/generate_xcodeproj.py --verify

# Option B: XcodeGen (if installed via Homebrew)
xcodegen generate
```

## Continuous Integration
Every push and pull request runs `.github/workflows/ios-ci.yml` on `macos-15`, validating the Xcode project structure, discovering an available iPhone Simulator dynamically, and running `xcodebuild test`.
