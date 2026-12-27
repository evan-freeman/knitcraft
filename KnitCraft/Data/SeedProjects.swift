import Foundation

enum SeedProjects {
    enum IDs {
        static let fishermanRibScarf = UUID(uuidString: "20000000-0000-4000-8000-000000000001")!
        static let nordicFairIsleBeanie = UUID(uuidString: "20000000-0000-4000-8000-000000000002")!
        static let weekendRaglanCardigan = UUID(uuidString: "20000000-0000-4000-8000-000000000003")!
        static let heirloomCableThrow = UUID(uuidString: "20000000-0000-4000-8000-000000000004")!
        static let botanicalMarketTote = UUID(uuidString: "20000000-0000-4000-8000-000000000005")!
        static let stripedMerinoSocks = UUID(uuidString: "20000000-0000-4000-8000-000000000006")!
    }

    static let baseDate = Date(timeIntervalSince1970: 1_766_000_000)

    static let projects: [KnittingProject] = [
        // 1. Cozy Fisherman Rib Scarf
        KnittingProject(
            id: IDs.fishermanRibScarf,
            title: "Cozy Fisherman Rib Scarf",
            subtitle: "Squishy reversible ribbed scarf in terracotta merino",
            status: .inProgress,
            difficulty: .beginner,
            estimatedHours: 12,
            yarnWeight: .worsted,
            needleSizeUS: "US 8",
            needleSizeMM: "5.0 mm",
            gaugeSummary: "16 sts x 28 rows = 4 in (Fisherman Rib)",
            finishedDimensions: "7.5\" wide x 66\" long",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000101")!,
                    catalogProductID: SeedCatalog.IDs.highlandMerinoWorsted,
                    name: "Highland Merino Worsted",
                    category: .yarn,
                    quantityNeeded: 2,
                    unitLabel: "skeins",
                    colorwayName: "Terracotta Clay",
                    colorwayHex: "B85D43"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000102")!,
                    catalogProductID: SeedCatalog.IDs.bambooCircularUS8,
                    name: "Takumi Bamboo 24\" Circular Needles",
                    category: .needles,
                    quantityNeeded: 1,
                    unitLabel: "pair"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000103")!,
                    catalogProductID: SeedCatalog.IDs.bentTipTapestryNeedles,
                    name: "Bent-Tip Steel Tapestry Needles",
                    category: .notions,
                    quantityNeeded: 1,
                    unitLabel: "set"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000101")!,
                    order: 1,
                    sectionTitle: "Cast On",
                    instruction: "Using the long-tail cast on method, cast on 31 stitches loosely so the starting edge stays stretchy.",
                    rowHint: "Setup",
                    abbreviationsUsed: ["CO", "st(s)"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000102")!,
                    order: 2,
                    sectionTitle: "Foundation Row",
                    instruction: "Slip 1 stitch purlwise with yarn in front, then alternate *k1, p1* across to the end of the row.",
                    rowHint: "Row 0 (WS)",
                    abbreviationsUsed: ["sl1", "wyif", "k", "p"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000103")!,
                    order: 3,
                    sectionTitle: "Establish Fisherman Rib",
                    instruction: "Row 1 (RS): sl1 wyif, *k1 below (insert needle into the stitch directly underneath the loop on the needle), p1* to end.",
                    rowHint: "Row 1 (RS)",
                    abbreviationsUsed: ["RS", "sl1", "wyif", "k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000104")!,
                    order: 4,
                    sectionTitle: "Body Repeat",
                    instruction: "Repeat Row 1 on every single row for approximately 64 inches (around 216 rows). Check width every 20 rows.",
                    rowHint: "Rows 2–216",
                    abbreviationsUsed: ["rep"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000105")!,
                    order: 5,
                    sectionTitle: "Standard Finish Row",
                    instruction: "Work one final row of regular *k1, p1* ribbing to tighten up the stitch columns before casting off.",
                    rowHint: "Row 218",
                    abbreviationsUsed: ["k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000106")!,
                    order: 6,
                    sectionTitle: "Bind Off & Block",
                    instruction: "Bind off loosely in k1, p1 pattern. Weave in yarn tails with a tapestry needle and wet block flat for 24 hours.",
                    rowHint: "Finish",
                    abbreviationsUsed: ["BO", "k", "p"],
                    isCompleted: false
                )
            ],
            counter: RowCounterState(
                currentRow: 42,
                targetRows: 220,
                repeatCount: 0,
                repeatCycleLength: 2,
                autoWrapRepeat: true,
                stitchCount: 31
            ),
            notes: "Loving the springy texture! Remember to join skein #2 at a row edge using a Russian join or double-knitting 4 stitches.",
            accentHex: "B85D43",
            createdAt: baseDate.addingTimeInterval(-86400 * 10),
            updatedAt: baseDate.addingTimeInterval(-3600 * 5)
        ),

        // 2. Nordic Fair Isle Beanie
        KnittingProject(
            id: IDs.nordicFairIsleBeanie,
            title: "Nordic Fair Isle Beanie",
            subtitle: "Stranded wool winter hat worked seamlessly in the round",
            status: .inProgress,
            difficulty: .intermediate,
            estimatedHours: 8,
            yarnWeight: .worsted,
            needleSizeUS: "US 7",
            needleSizeMM: "4.5 mm",
            gaugeSummary: "20 sts x 24 rows = 4 in (Colorwork)",
            finishedDimensions: "21\" circumference x 8.5\" tall",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000201")!,
                    catalogProductID: SeedCatalog.IDs.nordicTweedAran,
                    name: "Nordic Tweed Aran",
                    category: .yarn,
                    quantityNeeded: 2,
                    unitLabel: "skeins",
                    colorwayName: "Spruce Bark",
                    colorwayHex: "4D5D4E"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000202")!,
                    catalogProductID: SeedCatalog.IDs.shortTipHatCircularUS7,
                    name: "Short-Tip Hat Circular 16\" Needles",
                    category: .needles,
                    quantityNeeded: 1,
                    unitLabel: "pair"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000203")!,
                    catalogProductID: SeedCatalog.IDs.brassStitchMarkers,
                    name: "Brass Locking Stitch Markers",
                    category: .notions,
                    quantityNeeded: 1,
                    unitLabel: "tin"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000201")!,
                    order: 1,
                    sectionTitle: "Cast On & Join in Round",
                    instruction: "Cast on 96 stitches in Spruce Bark onto 16\" circulars. Place beginning-of-round marker and join carefully without twisting.",
                    rowHint: "Setup",
                    abbreviationsUsed: ["CO", "st(s)", "pm"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000202")!,
                    order: 2,
                    sectionTitle: "Folded Brim Ribbing",
                    instruction: "Work *k2, p2* ribbing in the round for 16 rounds (about 2.5 inches).",
                    rowHint: "Rnds 1–16",
                    abbreviationsUsed: ["k", "p", "sm"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000203")!,
                    order: 3,
                    sectionTitle: "Colorwork Motifs",
                    instruction: "Join Snow Heather. Keep floats loose along the inside (catch floats every 4–5 stitches) across the 24-round geometric band.",
                    rowHint: "Rnds 17–40",
                    abbreviationsUsed: ["k", "rep"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000204")!,
                    order: 4,
                    sectionTitle: "Upper Body",
                    instruction: "Continue knitting in Spruce Bark only until the hat measures 6.75 inches from the cast-on edge.",
                    rowHint: "Rnds 41–54",
                    abbreviationsUsed: ["k"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000205")!,
                    order: 5,
                    sectionTitle: "Crown Decreases",
                    instruction: "Switch to DPNs when tight. Alternate decrease rounds (*k10, k2tog*, then *k9, k2tog* down to *k2tog* around) until 8 stitches remain.",
                    rowHint: "Rnds 55–68",
                    abbreviationsUsed: ["k", "k2tog"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000206")!,
                    order: 6,
                    sectionTitle: "Cinch & Block",
                    instruction: "Break yarn leaving an 8-inch tail, thread through remaining 8 stitches twice, pull snug, weave in tails, and wet block gently.",
                    rowHint: "Finish",
                    abbreviationsUsed: ["st(s)"],
                    isCompleted: false
                )
            ],
            counter: RowCounterState(
                currentRow: 18,
                targetRows: 68,
                repeatCount: 2,
                repeatCycleLength: 8,
                autoWrapRepeat: true,
                stitchCount: 96
            ),
            notes: "Hold Spruce Bark as dominant color on the left hand and spread stitches out on the right needle so floats never pucker.",
            accentHex: "4D5D4E",
            createdAt: baseDate.addingTimeInterval(-86400 * 6),
            updatedAt: baseDate.addingTimeInterval(-3600 * 2)
        ),

        // 3. Weekend Raglan Cardigan
        KnittingProject(
            id: IDs.weekendRaglanCardigan,
            title: "Weekend Raglan Cardigan",
            subtitle: "Top-down seamless DK baby alpaca cardigan with deep pockets",
            status: .planned,
            difficulty: .intermediate,
            estimatedHours: 34,
            yarnWeight: .dk,
            needleSizeUS: "US 6",
            needleSizeMM: "4.0 mm",
            gaugeSummary: "22 sts x 28 rows = 4 in (Stockinette)",
            finishedDimensions: "38–42\" bust • 24\" length",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000301")!,
                    catalogProductID: SeedCatalog.IDs.cloudsoftAlpacaDK,
                    name: "Cloudsoft Baby Alpaca DK",
                    category: .yarn,
                    quantityNeeded: 6,
                    unitLabel: "skeins",
                    colorwayName: "Dusty Plum",
                    colorwayHex: "845F74"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000302")!,
                    catalogProductID: SeedCatalog.IDs.interchangeableSteelSet,
                    name: "Master Interchangeable Needle Set",
                    category: .needles,
                    quantityNeeded: 1,
                    unitLabel: "set"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000303")!,
                    catalogProductID: SeedCatalog.IDs.brassStitchMarkers,
                    name: "Brass Locking Stitch Markers",
                    category: .notions,
                    quantityNeeded: 1,
                    unitLabel: "tin"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000301")!,
                    order: 1,
                    sectionTitle: "Gauge Swatch",
                    instruction: "Cast on 28 sts on US 6 needles, knit stockinette for 5 inches, wet block, and measure stitches per 4 inches.",
                    rowHint: "Prep",
                    abbreviationsUsed: ["CO", "st(s)", "k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000302")!,
                    order: 2,
                    sectionTitle: "Neckline Collar",
                    instruction: "Cast on 88 sts on US 4 needles. Work 1.25\" of *k1, p1* ribbing flat, slipping the first stitch of each row.",
                    rowHint: "Rows 1–10",
                    abbreviationsUsed: ["CO", "k", "p", "sl1"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000303")!,
                    order: 3,
                    sectionTitle: "Set Raglan Markers",
                    instruction: "Switch to US 6. Place 4 markers dividing Left Front, Left Sleeve, Back, Right Sleeve, and Right Front.",
                    rowHint: "Setup",
                    abbreviationsUsed: ["pm", "k"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000304")!,
                    order: 4,
                    sectionTitle: "Raglan Yoke Increases",
                    instruction: "On every RS row work M1R before each marker and M1L after each marker (8 increases per row) until underarms reach 8.5\".",
                    rowHint: "Rows 11–62",
                    abbreviationsUsed: ["RS", "m1r", "m1l", "sm"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000305")!,
                    order: 5,
                    sectionTitle: "Divide Sleeves & Knit Body",
                    instruction: "Slip sleeve stitches onto scrap yarn, cast on 6 underarm sts on each side, and knit body flat to desired hip length.",
                    rowHint: "Rows 63–128",
                    abbreviationsUsed: ["CO", "st(s)", "k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000306")!,
                    order: 6,
                    sectionTitle: "Sleeves, Buttonband & Block",
                    instruction: "Pick up sleeves in the round, taper with k2tog/ssk decreases, knit 1x1 cuffs, add front buttonband, sew 6 buttons, and block.",
                    rowHint: "Finish",
                    abbreviationsUsed: ["k2tog", "ssk", "BO"],
                    isCompleted: false
                )
            ],
            counter: RowCounterState(
                currentRow: 0,
                targetRows: 140,
                repeatCount: 0,
                repeatCycleLength: 2,
                autoWrapRepeat: true,
                stitchCount: 88
            ),
            notes: "Swatch first! Baby alpaca grows slightly lengthwise after blocking, so aim for 27–28 rows per 4 inches.",
            accentHex: "845F74",
            createdAt: baseDate.addingTimeInterval(-86400 * 14),
            updatedAt: baseDate.addingTimeInterval(-86400 * 4)
        ),

        // 4. Heirloom Cable Knit Throw
        KnittingProject(
            id: IDs.heirloomCableThrow,
            title: "Heirloom Cable Knit Throw",
            subtitle: "Textured bulky wool sofa blanket with braided central panels",
            status: .planned,
            difficulty: .advanced,
            estimatedHours: 48,
            yarnWeight: .bulky,
            needleSizeUS: "US 10.5",
            needleSizeMM: "6.5 mm",
            gaugeSummary: "15 sts x 20 rows = 4 in (Cable Panel)",
            finishedDimensions: "48\" wide x 60\" long",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000401")!,
                    catalogProductID: SeedCatalog.IDs.briarwoodBulkyWool,
                    name: "Briarwood Bulky Wool",
                    category: .yarn,
                    quantityNeeded: 10,
                    unitLabel: "skeins",
                    colorwayName: "Unbleached Cream",
                    colorwayHex: "EDE5D8"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000402")!,
                    catalogProductID: SeedCatalog.IDs.woolBlockingKit,
                    name: "Interlocking Blocking Mats & T-Pins",
                    category: .notions,
                    quantityNeeded: 1,
                    unitLabel: "kit"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000401")!,
                    order: 1,
                    sectionTitle: "Cast On on Long Circular",
                    instruction: "Cast on 156 stitches onto a 40\" circular cable so the full blanket weight rests in your lap.",
                    rowHint: "Setup",
                    abbreviationsUsed: ["CO", "st(s)"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000402")!,
                    order: 2,
                    sectionTitle: "Seed Stitch Border",
                    instruction: "Work 12 rows of seed stitch (*k1, p1* alternating each row) to create a flat non-curling bottom border.",
                    rowHint: "Rows 1–12",
                    abbreviationsUsed: ["k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000403")!,
                    order: 3,
                    sectionTitle: "Establish Cable Panels",
                    instruction: "Place markers separating 10-stitch seed borders from alternating reverse stockinette gutters and C4F / C4B cable columns.",
                    rowHint: "Row 13",
                    abbreviationsUsed: ["pm", "CN", "C4F", "C4B"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000404")!,
                    order: 4,
                    sectionTitle: "Body Repeats",
                    instruction: "Repeat the 8-row braided cable sequence 34 times until blanket measures 57.5 inches long.",
                    rowHint: "Rows 14–285",
                    abbreviationsUsed: ["rep", "CN", "C4F", "C4B"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000405")!,
                    order: 5,
                    sectionTitle: "Top Border & Bind Off",
                    instruction: "Work 12 rows of seed stitch to match the bottom edge, then bind off evenly in pattern.",
                    rowHint: "Rows 286–297",
                    abbreviationsUsed: ["k", "p", "BO"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000406")!,
                    order: 6,
                    sectionTitle: "Wet Block Flat",
                    instruction: "Pin gently to 48\" x 60\" on interlocking EVA blocking mats to relax the purl gutters and showcase every twist.",
                    rowHint: "Finish",
                    abbreviationsUsed: [],
                    isCompleted: false
                )
            ],
            counter: RowCounterState(
                currentRow: 0,
                targetRows: 297,
                repeatCount: 0,
                repeatCycleLength: 8,
                autoWrapRepeat: true,
                stitchCount: 156
            ),
            notes: "Clip a locking stitch marker every 4 cable repeats to quickly check overall symmetry.",
            accentHex: "7A5E48",
            createdAt: baseDate.addingTimeInterval(-86400 * 18),
            updatedAt: baseDate.addingTimeInterval(-86400 * 7)
        ),

        // 5. Botanical Market Tote
        KnittingProject(
            id: IDs.botanicalMarketTote,
            title: "Botanical Market Tote",
            subtitle: "Washable organic cotton mesh grocery bag with garter base",
            status: .completed,
            difficulty: .easy,
            estimatedHours: 6,
            yarnWeight: .worsted,
            needleSizeUS: "US 8",
            needleSizeMM: "5.0 mm",
            gaugeSummary: "17 sts x 24 rows = 4 in (Mesh Pattern)",
            finishedDimensions: "14\" wide x 15\" tall (excluding straps)",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000501")!,
                    catalogProductID: SeedCatalog.IDs.harborOrganicCotton,
                    name: "Harbor Organic Cotton",
                    category: .yarn,
                    quantityNeeded: 2,
                    unitLabel: "skeins",
                    colorwayName: "Sea Glass",
                    colorwayHex: "78A6A3"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000502")!,
                    catalogProductID: SeedCatalog.IDs.bambooCircularUS8,
                    name: "Takumi Bamboo 24\" Circular Needles",
                    category: .needles,
                    quantityNeeded: 1,
                    unitLabel: "pair"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000501")!,
                    order: 1,
                    sectionTitle: "Garter Base",
                    instruction: "Cast on 42 stitches and knit every row for 28 rows to form a firm rectangular bag bottom.",
                    rowHint: "Rows 1–28",
                    abbreviationsUsed: ["CO", "k"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000502")!,
                    order: 2,
                    sectionTitle: "Pick Up Body Round",
                    instruction: "Pick up and knit stitches along all four edges of the garter base (112 total sts) and join in the round.",
                    rowHint: "Rnd 29",
                    abbreviationsUsed: ["k", "pm"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000503")!,
                    order: 3,
                    sectionTitle: "Eyelet Mesh Body",
                    instruction: "Alternate *yo, k2tog* rounds with plain knit rounds for 52 rounds until body reaches 13 inches.",
                    rowHint: "Rnds 30–81",
                    abbreviationsUsed: ["yo", "k2tog", "k"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000504")!,
                    order: 4,
                    sectionTitle: "Top Band & Handles",
                    instruction: "Knit 8 rounds of firm garter band, bind off handle gaps, cast on 54 sts for two shoulder straps, knit 6 rows, and bind off.",
                    rowHint: "Rnds 82–96",
                    abbreviationsUsed: ["CO", "BO", "k"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000505")!,
                    order: 5,
                    sectionTitle: "Weave Ends & Wash",
                    instruction: "Weave in tails diagonally through the garter edge and wash warm once to lock cotton stitches together.",
                    rowHint: "Finish",
                    abbreviationsUsed: [],
                    isCompleted: true
                )
            ],
            counter: RowCounterState(
                currentRow: 96,
                targetRows: 96,
                repeatCount: 0,
                repeatCycleLength: 2,
                autoWrapRepeat: true,
                stitchCount: 112
            ),
            notes: "Carries two bunches of kale and a sourdough loaf with zero sag! Will make a second one in Indigo Tide.",
            accentHex: "5E7A66",
            createdAt: baseDate.addingTimeInterval(-86400 * 30),
            updatedAt: baseDate.addingTimeInterval(-86400 * 12)
        ),

        // 6. Striped Merino Everyday Socks
        KnittingProject(
            id: IDs.stripedMerinoSocks,
            title: "Striped Merino Everyday Socks",
            subtitle: "Cuff-down heel-flap socks knit on 2.25 mm double-pointed needles",
            status: .paused,
            difficulty: .intermediate,
            estimatedHours: 16,
            yarnWeight: .fingering,
            needleSizeUS: "US 1",
            needleSizeMM: "2.25 mm",
            gaugeSummary: "30 sts x 40 rows = 4 in (Stockinette)",
            finishedDimensions: "US Women's 7–9 / Men's 6–8",
            materials: [
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000601")!,
                    catalogProductID: SeedCatalog.IDs.stepAlongMerinoSock,
                    name: "Step-Along Merino Sock",
                    category: .yarn,
                    quantityNeeded: 1,
                    unitLabel: "skein",
                    colorwayName: "Fjord Mist",
                    colorwayHex: "5C7D94"
                ),
                ProjectMaterialRequirement(
                    id: UUID(uuidString: "21000000-0000-4000-8000-000000000602")!,
                    catalogProductID: SeedCatalog.IDs.birchDPNUS1,
                    name: "Birch Double-Pointed Sock Set",
                    category: .needles,
                    quantityNeeded: 1,
                    unitLabel: "set"
                )
            ],
            steps: [
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000601")!,
                    order: 1,
                    sectionTitle: "Ribbed Cuff",
                    instruction: "Cast on 64 sts, divide evenly across 4 DPNs (16 per needle), and work 20 rounds of *k2, p2* ribbing.",
                    rowHint: "Rnds 1–20",
                    abbreviationsUsed: ["CO", "k", "p"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000602")!,
                    order: 2,
                    sectionTitle: "Leg Stripes",
                    instruction: "Knit straight stockinette for 35 rounds alternating 5 rounds Fjord Mist with 2 rounds contrast scrap yarn.",
                    rowHint: "Rnds 21–55",
                    abbreviationsUsed: ["k"],
                    isCompleted: true
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000603")!,
                    order: 3,
                    sectionTitle: "Reinforced Heel Flap",
                    instruction: "Work back and forth over 32 sts using Eye-of-Partridge slip stitch (*sl1, k1* on RS; slip 1, purl across on WS) for 32 rows.",
                    rowHint: "Rows 56–87",
                    abbreviationsUsed: ["RS", "WS", "sl1", "k", "p"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000604")!,
                    order: 4,
                    sectionTitle: "Turn Heel & Gusset",
                    instruction: "Shape heel cup with short rows using ssk and p2tog. Pick up 16 sts along each heel flap edge and decrease every other round back to 64 sts.",
                    rowHint: "Rnds 88–112",
                    abbreviationsUsed: ["ssk", "p2tog", "k2tog"],
                    isCompleted: false
                ),
                ProjectStep(
                    id: UUID(uuidString: "22000000-0000-4000-8000-000000000605")!,
                    order: 5,
                    sectionTitle: "Foot & Wedge Toe",
                    instruction: "Knit foot until 2 inches short of total length. Decrease 4 sts every other round until 20 sts remain, then graft with Kitchener stitch.",
                    rowHint: "Rnds 113–140",
                    abbreviationsUsed: ["k2tog", "ssk"],
                    isCompleted: false
                )
            ],
            counter: RowCounterState(
                currentRow: 55,
                targetRows: 140,
                repeatCount: 5,
                repeatCycleLength: 7,
                autoWrapRepeat: true,
                stitchCount: 64
            ),
            notes: "Sock #1 leg is ready for heel flap! Remember to match stripe count on sock #2.",
            accentHex: "5C7D94",
            createdAt: baseDate.addingTimeInterval(-86400 * 24),
            updatedAt: baseDate.addingTimeInterval(-86400 * 3)
        )
    ]

    static let starterStashYarns: [StashYarnItem] = [
        StashYarnItem(
            id: UUID(uuidString: "30000000-0000-4000-8000-000000000001")!,
            catalogProductID: SeedCatalog.IDs.highlandMerinoWorsted,
            name: "Highland Merino Worsted",
            brand: "Loom & Meadow",
            yarnWeight: .worsted,
            fiberContent: "100% Superwash Merino Wool",
            colorwayName: "Terracotta Clay",
            colorwayHex: "B85D43",
            dyeLot: "402A",
            skeinsOwned: 2.0,
            yardsPerSkein: 218,
            gramsPerSkein: 100,
            storageLocation: "Living Room Basket",
            notes: "Reserved for Cozy Fisherman Rib Scarf."
        ),
        StashYarnItem(
            id: UUID(uuidString: "30000000-0000-4000-8000-000000000002")!,
            catalogProductID: SeedCatalog.IDs.nordicTweedAran,
            name: "Nordic Tweed Aran",
            brand: "Fjord & Fleece",
            yarnWeight: .worsted,
            fiberContent: "85% Highland Wool, 15% Donegal Nep",
            colorwayName: "Spruce Bark",
            colorwayHex: "4D5D4E",
            dyeLot: "N812",
            skeinsOwned: 1.5,
            yardsPerSkein: 190,
            gramsPerSkein: 100,
            storageLocation: "Cedar Chest — Bin B",
            notes: "Paired with half skein of Snow Heather."
        ),
        StashYarnItem(
            id: UUID(uuidString: "30000000-0000-4000-8000-000000000003")!,
            catalogProductID: SeedCatalog.IDs.stepAlongMerinoSock,
            name: "Step-Along Merino Sock",
            brand: "BrightSpun",
            yarnWeight: .fingering,
            fiberContent: "75% Superwash Merino, 25% Nylon",
            colorwayName: "Fjord Mist",
            colorwayHex: "5C7D94",
            dyeLot: "S310",
            skeinsOwned: 1.0,
            yardsPerSkein: 437,
            gramsPerSkein: 100,
            storageLocation: "Project Tote",
            notes: "Enough for a full pair of adult socks."
        )
    ]

    static let starterNeedles: [NeedleItem] = [
        NeedleItem(
            id: UUID(uuidString: "31000000-0000-4000-8000-000000000001")!,
            catalogProductID: SeedCatalog.IDs.bambooCircularUS8,
            type: .circular,
            sizeUS: "US 8",
            sizeMM: 5.0,
            cableLengthInches: 24,
            material: "Bamboo",
            brand: "KnitRoot",
            inUseProjectTitle: "Cozy Fisherman Rib Scarf",
            notes: "Favorite needles for worsted ribbing."
        ),
        NeedleItem(
            id: UUID(uuidString: "31000000-0000-4000-8000-000000000002")!,
            catalogProductID: SeedCatalog.IDs.shortTipHatCircularUS7,
            type: .circular,
            sizeUS: "US 7",
            sizeMM: 4.5,
            cableLengthInches: 16,
            material: "Aluminum",
            brand: "AeroNeedle",
            inUseProjectTitle: "Nordic Fair Isle Beanie",
            notes: "Smooth join for Fair Isle hats."
        ),
        NeedleItem(
            id: UUID(uuidString: "31000000-0000-4000-8000-000000000003")!,
            catalogProductID: SeedCatalog.IDs.birchDPNUS1,
            type: .doublePointed,
            sizeUS: "US 1",
            sizeMM: 2.25,
            cableLengthInches: nil,
            material: "Birchwood",
            brand: "Nordic Craft",
            inUseProjectTitle: "Striped Merino Everyday Socks",
            notes: "Set of 5 needles (6 inch)."
        ),
        NeedleItem(
            id: UUID(uuidString: "31000000-0000-4000-8000-000000000004")!,
            catalogProductID: SeedCatalog.IDs.rosewoodFinishingHook,
            type: .crochetHook,
            sizeUS: "US G",
            sizeMM: 4.0,
            cableLengthInches: nil,
            material: "Rosewood",
            brand: "Timberline Tools",
            inUseProjectTitle: nil,
            notes: "Handy for picking up dropped stitches."
        )
    ]

    static let starterShoppingList: [ShoppingItem] = [
        ShoppingItem(
            id: UUID(uuidString: "32000000-0000-4000-8000-000000000001")!,
            catalogProductID: SeedCatalog.IDs.cloudsoftAlpacaDK,
            name: "Cloudsoft Baby Alpaca DK",
            brand: "Andes Fibre Co.",
            category: .yarn,
            colorwayName: "Dusty Plum",
            colorwayHex: "845F74",
            quantity: 6,
            estimatedUnitPrice: 16.00,
            isPurchased: false,
            notes: "For Weekend Raglan Cardigan — grab matching dye lot!",
            yarnWeight: .dk,
            yardsPerSkein: 246,
            gramsPerSkein: 100,
            fiberContent: "100% Baby Alpaca"
        ),
        ShoppingItem(
            id: UUID(uuidString: "32000000-0000-4000-8000-000000000002")!,
            catalogProductID: SeedCatalog.IDs.brassStitchMarkers,
            name: "Brass Locking Stitch Markers",
            brand: "Loom & Meadow",
            category: .notions,
            quantity: 1,
            estimatedUnitPrice: 11.50,
            isPurchased: false,
            notes: "Need extra markers for raglan yoke lines."
        )
    ]
}
