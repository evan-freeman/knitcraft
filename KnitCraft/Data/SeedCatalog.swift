import Foundation

enum SeedCatalog {
    // Fixed UUIDs for deterministic cross-referencing across projects, stash, and tests
    enum IDs {
        static let highlandMerinoWorsted = UUID(uuidString: "10000000-0000-4000-8000-000000000001")!
        static let cloudsoftAlpacaDK = UUID(uuidString: "10000000-0000-4000-8000-000000000002")!
        static let harborOrganicCotton = UUID(uuidString: "10000000-0000-4000-8000-000000000003")!
        static let nordicTweedAran = UUID(uuidString: "10000000-0000-4000-8000-000000000004")!
        static let stepAlongMerinoSock = UUID(uuidString: "10000000-0000-4000-8000-000000000005")!
        static let snowdriftChunkyRoving = UUID(uuidString: "10000000-0000-4000-8000-000000000006")!
        static let gossamerMohairSilk = UUID(uuidString: "10000000-0000-4000-8000-000000000007")!
        static let briarwoodBulkyWool = UUID(uuidString: "10000000-0000-4000-8000-000000000008")!
        static let sunlitLinenBlend = UUID(uuidString: "10000000-0000-4000-8000-000000000009")!
        static let velvetHearthCashmere = UUID(uuidString: "10000000-0000-4000-8000-000000000010")!

        static let bambooCircularUS8 = UUID(uuidString: "10000000-0000-4000-8000-000000000011")!
        static let interchangeableSteelSet = UUID(uuidString: "10000000-0000-4000-8000-000000000012")!
        static let birchDPNUS1 = UUID(uuidString: "10000000-0000-4000-8000-000000000013")!
        static let ergonomicStraightUS10 = UUID(uuidString: "10000000-0000-4000-8000-000000000014")!
        static let shortTipHatCircularUS7 = UUID(uuidString: "10000000-0000-4000-8000-000000000015")!

        static let softGripHookSet = UUID(uuidString: "10000000-0000-4000-8000-000000000016")!
        static let rosewoodFinishingHook = UUID(uuidString: "10000000-0000-4000-8000-000000000017")!

        static let brassStitchMarkers = UUID(uuidString: "10000000-0000-4000-8000-000000000018")!
        static let bentTipTapestryNeedles = UUID(uuidString: "10000000-0000-4000-8000-000000000019")!
        static let linenTapeAndSizer = UUID(uuidString: "10000000-0000-4000-8000-000000000020")!
        static let woolBlockingKit = UUID(uuidString: "10000000-0000-4000-8000-000000000021")!
        static let cedarYarnBowl = UUID(uuidString: "10000000-0000-4000-8000-000000000022")!

        static let fishermanRibScarfKit = UUID(uuidString: "10000000-0000-4000-8000-000000000023")!
        static let nordicBeanieKit = UUID(uuidString: "10000000-0000-4000-8000-000000000024")!
    }

    static let products: [CatalogProduct] = [
        // MARK: - 10 Yarns
        CatalogProduct(
            id: IDs.highlandMerinoWorsted,
            name: "Highland Merino Worsted",
            brand: "Loom & Meadow",
            category: .yarn,
            priceUSD: 14.50,
            rating: 4.9,
            summary: "Plump 4-ply superwash merino with crisp stitch definition for everyday knits.",
            details: "Spun tightly from 19.5-micron ethically sourced merino wool, Highland Merino Worsted glides smoothly on bamboo and metal needles alike. It excels at cables, fisherman rib, and resilient ribbing that springs back wear after wear.",
            careInstructions: "Machine wash cold on gentle cycle with wool wash. Lay flat to dry.",
            yarnWeight: .worsted,
            fiberContent: "100% Superwash Merino Wool",
            yardagePerSkein: 218,
            metersPerSkein: 199,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 7–9",
            recommendedNeedleMM: "4.5–5.5 mm",
            gaugeStitchesPer4In: 18,
            gaugeRowsPer4In: 24,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000101")!, name: "Terracotta Clay", hex: "B85D43", dyeLotHint: "Lot 402A"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000102")!, name: "Oatmeal Heather", hex: "D5C4AE", dyeLotHint: "Lot 408B"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000103")!, name: "Forest Pine", hex: "486653", dyeLotHint: "Lot 411C"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000104")!, name: "Deep Slate", hex: "445463", dyeLotHint: "Lot 415A"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000105")!, name: "Honeycomb", hex: "C9923E", dyeLotHint: "Lot 419D")
            ]
        ),
        CatalogProduct(
            id: IDs.cloudsoftAlpacaDK,
            name: "Cloudsoft Baby Alpaca DK",
            brand: "Andes Fibre Co.",
            category: .yarn,
            priceUSD: 16.00,
            rating: 4.9,
            summary: "Buttery-soft, naturally hypoallergenic baby alpaca with fluid garment drape.",
            details: "Ideal for next-to-skin cardigans, scarves, and heirloom baby knits. Unlike sheep wool, baby alpaca contains no lanolin and gives a gentle halo that blooms beautifully after wet blocking.",
            careInstructions: "Hand wash cool with mild wool soap. Gently squeeze in a towel and block flat.",
            yarnWeight: .dk,
            fiberContent: "100% Baby Alpaca",
            yardagePerSkein: 246,
            metersPerSkein: 225,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 5–7",
            recommendedNeedleMM: "3.75–4.5 mm",
            gaugeStitchesPer4In: 22,
            gaugeRowsPer4In: 28,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000201")!, name: "Silver Birch", hex: "B9B8B2", dyeLotHint: "Lot 118A"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000202")!, name: "Dusty Plum", hex: "845F74", dyeLotHint: "Lot 121B"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000203")!, name: "Warm Linen", hex: "DFD1BA", dyeLotHint: "Lot 124C"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000204")!, name: "Eucalyptus", hex: "7A9889", dyeLotHint: "Lot 127A")
            ]
        ),
        CatalogProduct(
            id: IDs.harborOrganicCotton,
            name: "Harbor Organic Cotton",
            brand: "Coastline Yarns",
            category: .yarn,
            priceUSD: 9.75,
            rating: 4.7,
            summary: "Breathable matte-finish combed cotton built for sturdy totes, dishcloths, and summer wear.",
            details: "Chain-plied for reduced splitting and extra durability, Harbor Organic Cotton holds crisp texture in mesh, seed stitch, and garter stripes without stretching out under market groceries.",
            careInstructions: "Machine wash warm and tumble dry low or dry flat to preserve shape.",
            yarnWeight: .worsted,
            fiberContent: "100% Combed Organic Cotton",
            yardagePerSkein: 180,
            metersPerSkein: 165,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 7–8",
            recommendedNeedleMM: "4.5–5.0 mm",
            gaugeStitchesPer4In: 18,
            gaugeRowsPer4In: 24,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000301")!, name: "Sea Glass", hex: "78A6A3", dyeLotHint: "Lot C201"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000302")!, name: "Driftwood", hex: "A59482", dyeLotHint: "Lot C204"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000303")!, name: "Natural Ecru", hex: "EAE2D3", dyeLotHint: "Lot C209"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000304")!, name: "Indigo Tide", hex: "3D5473", dyeLotHint: "Lot C211")
            ]
        ),
        CatalogProduct(
            id: IDs.nordicTweedAran,
            name: "Nordic Tweed Aran",
            brand: "Fjord & Fleece",
            category: .yarn,
            priceUSD: 12.90,
            rating: 4.8,
            summary: "Rustic woolen-spun tweed flecked with Donegal neps for Fair Isle colorwork and winter hats.",
            details: "Its lofty woolen spin makes neighboring colorwork stitches lock together naturally during blocking, hiding minor tension variations while keeping garments wonderfully warm and featherlight.",
            careInstructions: "Hand wash cold, soak 15 minutes, press water out in towel, dry flat.",
            yarnWeight: .worsted,
            fiberContent: "85% Highland Wool, 15% Donegal Nep",
            yardagePerSkein: 190,
            metersPerSkein: 174,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 7–9",
            recommendedNeedleMM: "4.5–5.5 mm",
            gaugeStitchesPer4In: 17,
            gaugeRowsPer4In: 23,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000401")!, name: "Spruce Bark", hex: "4D5D4E", dyeLotHint: "Lot N812"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000402")!, name: "Snow Heather", hex: "DED9D0", dyeLotHint: "Lot N814"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000403")!, name: "Cranberry", hex: "934147", dyeLotHint: "Lot N819"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000404")!, name: "Peat Charcoal", hex: "4A4A48", dyeLotHint: "Lot N822")
            ]
        ),
        CatalogProduct(
            id: IDs.stepAlongMerinoSock,
            name: "Step-Along Merino Sock",
            brand: "BrightSpun",
            category: .yarn,
            priceUSD: 19.00,
            rating: 4.9,
            summary: "High-twist merino blended with nylon reinforcement for hard-wearing socks and fine shawls.",
            details: "One generous 100g skein yields a full pair of adult mid-calf socks with leftover yarn for contrasting heels or toes. Tightly plied to resist pilling inside boots.",
            careInstructions: "Machine wash cold on delicate in a mesh bag. Air dry on sock blockers.",
            yarnWeight: .fingering,
            fiberContent: "75% Superwash Merino, 25% Nylon",
            yardagePerSkein: 437,
            metersPerSkein: 400,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 1–2",
            recommendedNeedleMM: "2.25–2.75 mm",
            gaugeStitchesPer4In: 30,
            gaugeRowsPer4In: 40,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000501")!, name: "Fjord Mist", hex: "5C7D94", dyeLotHint: "Lot S310"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000502")!, name: "Saffron Zest", hex: "D29A38", dyeLotHint: "Lot S314"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000503")!, name: "Heather Berry", hex: "8E4D6B", dyeLotHint: "Lot S317"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000504")!, name: "Birch Bark", hex: "C6BCB1", dyeLotHint: "Lot S320")
            ]
        ),
        CatalogProduct(
            id: IDs.snowdriftChunkyRoving,
            name: "Snowdrift Chunky Roving",
            brand: "Timberline Wool",
            category: .yarn,
            priceUSD: 18.50,
            rating: 4.6,
            summary: "Single-ply super bulky wool that knits up into weekend beanies and sculptural cowls.",
            details: "Lightly fulled so it resists excessive fuzzing while still delivering dramatic puffy stitches. A single 150g skein finishes an adult ribbed beanie in under two hours.",
            careInstructions: "Spot clean or gentle hand wash cold. Reshape and dry flat.",
            yarnWeight: .superBulky,
            fiberContent: "100% Peruvian Highland Wool",
            yardagePerSkein: 87,
            metersPerSkein: 80,
            gramsPerSkein: 150,
            recommendedNeedleUS: "US 13–15",
            recommendedNeedleMM: "9.0–10.0 mm",
            gaugeStitchesPer4In: 9,
            gaugeRowsPer4In: 12,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000601")!, name: "Fresh Chalk", hex: "EFEBE5", dyeLotHint: "Lot T501"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000602")!, name: "Canyon Rust", hex: "A84F39", dyeLotHint: "Lot T504"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000603")!, name: "Moss Green", hex: "687A57", dyeLotHint: "Lot T507"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000604")!, name: "Storm Cloud", hex: "646F79", dyeLotHint: "Lot T511")
            ]
        ),
        CatalogProduct(
            id: IDs.gossamerMohairSilk,
            name: "Gossamer Kid Mohair Silk",
            brand: "Atelier Fil",
            category: .yarn,
            priceUSD: 21.00,
            rating: 4.8,
            summary: "Featherlight laceweight halo to knit solo for airy shawls or hold double with wool.",
            details: "A lustrous mulberry silk core wrapped in brushed kid mohair fibers. Adds warmth, structure, and a luminous watercolor haze without adding heaviness to sweaters.",
            careInstructions: "Hand wash lukewarm with gentle soak. Do not wring; dry flat.",
            yarnWeight: .lace,
            fiberContent: "72% Kid Mohair, 28% Mulberry Silk",
            yardagePerSkein: 459,
            metersPerSkein: 420,
            gramsPerSkein: 50,
            recommendedNeedleUS: "US 2–6",
            recommendedNeedleMM: "2.75–4.0 mm",
            gaugeStitchesPer4In: 24,
            gaugeRowsPer4In: 32,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000701")!, name: "Blush Quartz", hex: "DFB6B2", dyeLotHint: "Lot A090"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000702")!, name: "Pearl Fog", hex: "D5D7D9", dyeLotHint: "Lot A092"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000703")!, name: "Marigold", hex: "DC9F49", dyeLotHint: "Lot A095"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000704")!, name: "Midnight Ink", hex: "2E3A4B", dyeLotHint: "Lot A098")
            ]
        ),
        CatalogProduct(
            id: IDs.briarwoodBulkyWool,
            name: "Briarwood Bulky Wool",
            brand: "Loom & Meadow",
            category: .yarn,
            priceUSD: 15.25,
            rating: 4.8,
            summary: "Rounded multi-ply bulky merino crafted for plush heirloom cables and sofa throws.",
            details: "Delivers dramatic sculptural cable relief without feeling rigid. Knits up quickly on US 10–11 needles while remaining soft enough for couch naps.",
            careInstructions: "Hand wash cool and dry flat on blocking mats to set cable definition.",
            yarnWeight: .bulky,
            fiberContent: "100% Merino Wool",
            yardagePerSkein: 131,
            metersPerSkein: 120,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 10–11",
            recommendedNeedleMM: "6.0–8.0 mm",
            gaugeStitchesPer4In: 14,
            gaugeRowsPer4In: 18,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000801")!, name: "Warm Walnut", hex: "7A5E48", dyeLotHint: "Lot B602"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000802")!, name: "Unbleached Cream", hex: "EDE5D8", dyeLotHint: "Lot B605"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000803")!, name: "Sage Leaf", hex: "7B8F7C", dyeLotHint: "Lot B608"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000804")!, name: "Fig Jam", hex: "6D4353", dyeLotHint: "Lot B611")
            ]
        ),
        CatalogProduct(
            id: IDs.sunlitLinenBlend,
            name: "Sunlit Linen Blend",
            brand: "Coastline Yarns",
            category: .yarn,
            priceUSD: 13.75,
            rating: 4.7,
            summary: "Crisp Belgian linen tempered with organic cotton that softens with every single wash.",
            details: "Ideal for three-season tanks, drapey shawls, and lightweight cardigans. Its subtle sheen highlights lace eyelets and garter ridges effortlessly.",
            careInstructions: "Machine wash cold gentle cycle; lay flat or line dry to soften linen fibers.",
            yarnWeight: .sport,
            fiberContent: "60% Belgian Linen, 40% Organic Cotton",
            yardagePerSkein: 310,
            metersPerSkein: 283,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 3–5",
            recommendedNeedleMM: "3.25–3.75 mm",
            gaugeStitchesPer4In: 24,
            gaugeRowsPer4In: 32,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000901")!, name: "Flax Straw", hex: "CDB995", dyeLotHint: "Lot L110"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000902")!, name: "Mediterranean Blue", hex: "4D779D", dyeLotHint: "Lot L112"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000903")!, name: "Olive Grove", hex: "7A8350", dyeLotHint: "Lot L114"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000000904")!, name: "Coral Clay", hex: "CC7964", dyeLotHint: "Lot L119")
            ]
        ),
        CatalogProduct(
            id: IDs.velvetHearthCashmere,
            name: "Velvet Hearth Cashmere Blend",
            brand: "Atelier Fil",
            category: .yarn,
            priceUSD: 24.50,
            rating: 5.0,
            summary: "Luxe merino, silk, and cashmere trio for heirloom cowls, gift hats, and winter pullovers.",
            details: "Mulberry silk lends subtle pearl shine while 10% Mongolian cashmere creates unmistakable cloud softness without sacrificing the elasticity of fine merino.",
            careInstructions: "Hand wash cold separately. Press gently in a towel and block flat.",
            yarnWeight: .dk,
            fiberContent: "70% Merino, 20% Mulberry Silk, 10% Cashmere",
            yardagePerSkein: 250,
            metersPerSkein: 229,
            gramsPerSkein: 100,
            recommendedNeedleUS: "US 5–7",
            recommendedNeedleMM: "3.75–4.5 mm",
            gaugeStitchesPer4In: 22,
            gaugeRowsPer4In: 30,
            colorways: [
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000001001")!, name: "Mulled Wine", hex: "6D3644", dyeLotHint: "Lot V701"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000001002")!, name: "Champagne", hex: "E2D2BA", dyeLotHint: "Lot V704"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000001003")!, name: "Juniper Slate", hex: "4C696D", dyeLotHint: "Lot V707"),
                YarnColorway(id: UUID(uuidString: "11000000-0000-4000-8000-000000001004")!, name: "Toasted Almond", hex: "B28B67", dyeLotHint: "Lot V710")
            ]
        ),

        // MARK: - 5 Knitting Needles
        CatalogProduct(
            id: IDs.bambooCircularUS8,
            name: "Takumi Bamboo 24\" Circular Needles",
            brand: "KnitRoot",
            category: .needles,
            priceUSD: 14.00,
            rating: 4.8,
            summary: "Warm Japanese bamboo tips with gentle grip and a kink-free swivel cable.",
            details: "Bamboo naturally slows down slippery merino and silk yarns, making US 8 / 5.0 mm 24-inch circulars the top beginner favorite for flat scarves, cowls, and seamless vests.",
            careInstructions: "Wipe tips with a dry cloth and coil cables loosely inside a zippered pouch.",
            recommendedNeedleUS: "US 8",
            recommendedNeedleMM: "5.0 mm",
            material: "Seasoned Bamboo & Nylon Cable",
            sizeSpec: "US 8 / 5.0 mm • 24\""
        ),
        CatalogProduct(
            id: IDs.interchangeableSteelSet,
            name: "Master Interchangeable Needle Set",
            brand: "AeroNeedle",
            category: .needles,
            priceUSD: 118.00,
            rating: 4.9,
            summary: "Surgical stainless steel tips (US 4–11) with memory-free coated cables and stitch keys.",
            details: "Laser-etched sizes never rub off, and tapered lace tips make decreases and cables effortless. Covers almost every DK, worsted, and bulky garment pattern.",
            careInstructions: "Store tips in the canvas folio and tighten joins gently with the included cable key.",
            recommendedNeedleUS: "US 4–11",
            recommendedNeedleMM: "3.5–8.0 mm",
            material: "Brushed Stainless Steel",
            sizeSpec: "US 4–11 • 8 Tips + 4 Cables",
            includedItems: [
                "8 needle tip pairs (US 4, 5, 6, 7, 8, 9, 10, 11)",
                "4 swivel cables (16\", 24\", 32\", 40\")",
                "4 cable end caps & 2 tightening keys",
                "Canvas roll organizer"
            ]
        ),
        CatalogProduct(
            id: IDs.birchDPNUS1,
            name: "Birch Double-Pointed Sock Set",
            brand: "Nordic Craft",
            category: .needles,
            priceUSD: 15.50,
            rating: 4.7,
            summary: "Set of five 6-inch laminated birch DPNs tailored for sock cuffs, thumbs, and crowns.",
            details: "Smoothly polished tips hold tiny fingering-weight stitches securely without slipping out between turns. Includes one spare fifth needle in every pack.",
            careInstructions: "Keep in a rigid needle tube when traveling to protect fine 2.25 mm points.",
            recommendedNeedleUS: "US 1",
            recommendedNeedleMM: "2.25 mm",
            material: "Laminated Birchwood",
            sizeSpec: "US 1 / 2.25 mm • 6\" (Set of 5)"
        ),
        CatalogProduct(
            id: IDs.ergonomicStraightUS10,
            name: "Ergonomic Square Straight Needles",
            brand: "KnitRoot",
            category: .needles,
            priceUSD: 17.50,
            rating: 4.6,
            summary: "Square-shaft US 10 straight needles designed to ease hand tension during long sessions.",
            details: "Flat sides give fingers natural resting planes and help produce remarkably even tension in stockinette and garter stitch scarves.",
            careInstructions: "Buff occasionally with beeswax cloth to preserve silky glide.",
            recommendedNeedleUS: "US 10",
            recommendedNeedleMM: "6.0 mm",
            material: "Hardwood Ash",
            sizeSpec: "US 10 / 6.0 mm • 10\""
        ),
        CatalogProduct(
            id: IDs.shortTipHatCircularUS7,
            name: "Short-Tip Hat Circular 16\" Needles",
            brand: "AeroNeedle",
            category: .needles,
            priceUSD: 13.50,
            rating: 4.9,
            summary: "Compact 3.5-inch tips on a 16-inch loop built specifically for seamless beanies.",
            details: "No magic loop juggling needed—16-inch circulars comfortably fit adult hat circumferences from brim ribbing all the way up to crown decreases.",
            careInstructions: "Store hanging flat or loosely coiled to avoid bending joins.",
            recommendedNeedleUS: "US 7",
            recommendedNeedleMM: "4.5 mm",
            material: "Matte Aluminum Alloy",
            sizeSpec: "US 7 / 4.5 mm • 16\""
        ),

        // MARK: - 2 Crochet Hooks
        CatalogProduct(
            id: IDs.softGripHookSet,
            name: "Soft-Grip Aluminum Hook Set",
            brand: "Loop & Hand",
            category: .hooks,
            priceUSD: 28.00,
            rating: 4.8,
            summary: "Six cushioned ergonomic hooks for provisional cast-ons, dropped stitches, and edging.",
            details: "Even dedicated knitters reach for a crochet hook constantly to pick up sleeve stitches, rescue dropped purl bumps, or add clean picot borders.",
            careInstructions: "Wipe rubberized handles with a damp cloth.",
            material: "Anodized Aluminum & Silicone Grip",
            sizeSpec: "E/3.5 mm – K/6.5 mm (6 Hooks)",
            includedItems: [
                "US E (3.5 mm), G (4.0 mm), H (5.0 mm)",
                "US I (5.5 mm), J (6.0 mm), K (6.5 mm)"
            ]
        ),
        CatalogProduct(
            id: IDs.rosewoodFinishingHook,
            name: "Hand-Turned Rosewood Finishing Hook",
            brand: "Timberline Tools",
            category: .hooks,
            priceUSD: 16.00,
            rating: 4.9,
            summary: "Lightweight inline wood hook for fixing mistakes and weaving clean i-cord edges.",
            details: "Carved from sustainably harvested rosewood with a gentle throat that slips cleanly under knit loops without snagging multi-ply wool.",
            careInstructions: "Keep away from prolonged moisture; oil lightly once a year.",
            material: "Sanded Rosewood",
            sizeSpec: "US G / 4.0 mm • 6\""
        ),

        // MARK: - 5 Notions & Tools
        CatalogProduct(
            id: IDs.brassStitchMarkers,
            name: "Brass Locking Stitch Markers",
            brand: "Loom & Meadow",
            category: .notions,
            priceUSD: 11.50,
            rating: 4.9,
            summary: "Snag-free gourd-shaped brass pins in a pocket tin for rounds, raglan lines, and rows.",
            details: "Forty matte-finish locking pins open smoothly and double as row progress keepers—clip one every 20 rows so you can count at a glance without losing track.",
            careInstructions: "Keep snapped closed inside the sliding tin.",
            material: "Solid Coated Brass",
            sizeSpec: "40 Markers + Pocket Tin"
        ),
        CatalogProduct(
            id: IDs.bentTipTapestryNeedles,
            name: "Bent-Tip Steel Tapestry Needles",
            brand: "KnitRoot",
            category: .notions,
            priceUSD: 7.50,
            rating: 4.9,
            summary: "Blunt-point darning needles with oversized eyes and angled tips for invisible seaming.",
            details: "The slight curve makes mattress stitch and weaving in bulky yarn tails far faster because it slips cleanly underneath stitch legs without splitting fibers.",
            careInstructions: "Store in the corked aluminum tube.",
            material: "Nickel-Plated Steel",
            sizeSpec: "Sizes 13–17 (Set of 4)"
        ),
        CatalogProduct(
            id: IDs.linenTapeAndSizer,
            name: "Retractable Tape & Needle Sizer",
            brand: "Nordic Craft",
            category: .notions,
            priceUSD: 12.00,
            rating: 4.7,
            summary: "Dual-scale inches/cm tape measure paired with a carved wooden US/mm gauge card.",
            details: "Measure gauge swatches precisely over 4 inches or 10 cm, then slide mystery needles through the cutout slots to identify sizes US 0 through US 15.",
            careInstructions: "Retract tape slowly using the brass center button.",
            material: "Woven Linen Tape & Birch Card",
            sizeSpec: "60 in / 150 cm + US 0–15 Card"
        ),
        CatalogProduct(
            id: IDs.woolBlockingKit,
            name: "Interlocking Blocking Mats & T-Pins",
            brand: "Atelier Fil",
            category: .notions,
            priceUSD: 38.00,
            rating: 4.8,
            summary: "Grid-printed EVA foam mats and 100 rust-proof T-pins for crisp lace and sweater blocking.",
            details: "One-inch measurement grid lines help square cardigan pieces, flatten stockinette curl, and open up cable and lace motifs evenly while drying.",
            careInstructions: "Air dry mats flat before stacking inside the zip bag.",
            material: "Dense EVA Foam & Stainless Steel",
            sizeSpec: "9 Mats (12\"x12\") + 100 Pins"
        ),
        CatalogProduct(
            id: IDs.cedarYarnBowl,
            name: "Turned Cedar Yarn Bowl",
            brand: "Timberline Tools",
            category: .notions,
            priceUSD: 44.00,
            rating: 4.9,
            summary: "Weighted hand-turned cedar bowl with a polished spiral yarn guide to stop runaway balls.",
            details: "Keeps cakes and wound balls dust-free beside the couch and feeds yarn smoothly with consistent tension while gently scenting your knitting corner.",
            careInstructions: "Dust with a soft microfiber cloth.",
            material: "Solid Aromatic Cedar",
            sizeSpec: "6.5\" Diameter x 3.5\" Tall"
        ),

        // MARK: - 2 Complete Knit Kits
        CatalogProduct(
            id: IDs.fishermanRibScarfKit,
            name: "First Fisherman Rib Scarf Kit",
            brand: "Loom & Meadow",
            category: .kits,
            priceUSD: 42.00,
            rating: 4.9,
            summary: "Everything needed to knit an ultra-plush, reversible beginner scarf in one weekend.",
            details: "Includes two full skeins of Highland Merino Worsted, US 8 bamboo circular needles, a tapestry needle for weaving ends, and step-by-step illustrated instructions.",
            careInstructions: "Finished scarf: machine wash cold gentle, dry flat.",
            recommendedNeedleUS: "US 8",
            recommendedNeedleMM: "5.0 mm",
            material: "Superwash Merino + Bamboo",
            sizeSpec: "Beginner • Finished 7\" x 64\"",
            includedItems: [
                "2 skeins Highland Merino Worsted (436 yds total)",
                "1 pair US 8 / 5.0 mm bamboo 24\" circular needles",
                "1 bent-tip steel tapestry needle",
                "Printed Fisherman Rib Scarf pattern booklet"
            ]
        ),
        CatalogProduct(
            id: IDs.nordicBeanieKit,
            name: "Nordic Winter Beanie Kit",
            brand: "Fjord & Fleece",
            category: .kits,
            priceUSD: 39.00,
            rating: 4.8,
            summary: "Two-color Fair Isle hat kit complete with 16-inch circular needles and stitch markers.",
            details: "Designed as a confident-beginner introduction to stranded colorwork in the round. Produces an heirloom cuffed beanie with crisp snowflake motifs.",
            careInstructions: "Finished hat: hand wash cold and dry flat.",
            recommendedNeedleUS: "US 7",
            recommendedNeedleMM: "4.5 mm",
            material: "Highland Wool Tweed + Aluminum",
            sizeSpec: "Intermediate • Adult One Size",
            includedItems: [
                "2 skeins Nordic Tweed Aran (Spruce Bark & Snow Heather)",
                "1 pair US 7 / 4.5 mm 16\" circular needles",
                "Brass locking stitch markers",
                "Two-color Fair Isle chart & crown decrease guide"
            ]
        )
    ]

    static func product(by id: UUID) -> CatalogProduct? {
        products.first(where: { $0.id == id })
    }
}
