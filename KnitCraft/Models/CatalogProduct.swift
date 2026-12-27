import Foundation

enum ProductCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case yarn
    case needles
    case hooks
    case notions
    case kits

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .yarn: return "Yarn"
        case .needles: return "Needles"
        case .hooks: return "Crochet Hooks"
        case .notions: return "Notions"
        case .kits: return "Knit Kits"
        }
    }

    var shortLabel: String {
        switch self {
        case .yarn: return "Yarn"
        case .needles: return "Needles"
        case .hooks: return "Hooks"
        case .notions: return "Notions"
        case .kits: return "Kits"
        }
    }

    var systemImage: String {
        switch self {
        case .yarn: return "circle.grid.cross.fill"
        case .needles: return "pencil.and.ruler"
        case .hooks: return "wand.and.stars"
        case .notions: return "scissors"
        case .kits: return "shippingbox.fill"
        }
    }
}

enum YarnWeight: Int, CaseIterable, Codable, Identifiable, Comparable, Sendable {
    case lace = 0
    case fingering = 1
    case sport = 2
    case dk = 3
    case worsted = 4
    case bulky = 5
    case superBulky = 6
    case jumbo = 7

    var id: Int { rawValue }
    var cycNumber: Int { rawValue }

    static func < (lhs: YarnWeight, rhs: YarnWeight) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var displayName: String {
        switch self {
        case .lace: return "Lace"
        case .fingering: return "Fingering"
        case .sport: return "Sport"
        case .dk: return "DK"
        case .worsted: return "Worsted"
        case .bulky: return "Bulky"
        case .superBulky: return "Super Bulky"
        case .jumbo: return "Jumbo"
        }
    }

    var badgeLabel: String {
        "\(cycNumber) • \(displayName)"
    }

    var needleRangeUS: String {
        switch self {
        case .lace: return "US 000–1"
        case .fingering: return "US 1–3"
        case .sport: return "US 3–5"
        case .dk: return "US 5–7"
        case .worsted: return "US 7–9"
        case .bulky: return "US 9–11"
        case .superBulky: return "US 11–17"
        case .jumbo: return "US 17+"
        }
    }

    var needleRangeMM: String {
        switch self {
        case .lace: return "1.5–2.25 mm"
        case .fingering: return "2.25–3.25 mm"
        case .sport: return "3.25–3.75 mm"
        case .dk: return "3.75–4.5 mm"
        case .worsted: return "4.5–5.5 mm"
        case .bulky: return "5.5–8.0 mm"
        case .superBulky: return "8.0–12.75 mm"
        case .jumbo: return "12.75+ mm"
        }
    }

    var gaugeRangePer4Inches: String {
        switch self {
        case .lace: return "33–40 sts"
        case .fingering: return "27–32 sts"
        case .sport: return "23–26 sts"
        case .dk: return "21–24 sts"
        case .worsted: return "16–20 sts"
        case .bulky: return "12–15 sts"
        case .superBulky: return "7–11 sts"
        case .jumbo: return "6 sts or fewer"
        }
    }

    var typicalUses: String {
        switch self {
        case .lace: return "Airy shawls, doilies, held-double mohair halos"
        case .fingering: return "Socks, lightweight shawls, fine garments"
        case .sport: return "Baby clothes, summer tops, colorwork mittens"
        case .dk: return "Sweaters, cardigans, soft scarves, beanies"
        case .worsted: return "All-purpose scarves, hats, sweaters, totes"
        case .bulky: return "Cozy throws, quick scarves, textured cables"
        case .superBulky: return "Weekend hats, chunky cowls, statement pillows"
        case .jumbo: return "Arm-knit blankets, floor poufs, oversized baskets"
        }
    }

    var defaultYardsPer100g: Int {
        switch self {
        case .lace: return 800
        case .fingering: return 430
        case .sport: return 310
        case .dk: return 245
        case .worsted: return 200
        case .bulky: return 130
        case .superBulky: return 75
        case .jumbo: return 35
        }
    }
}

struct YarnColorway: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var hex: String
    var dyeLotHint: String

    init(id: UUID = UUID(), name: String, hex: String, dyeLotHint: String = "Standard") {
        self.id = id
        self.name = name
        self.hex = hex
        self.dyeLotHint = dyeLotHint
    }
}

struct CatalogProduct: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var brand: String
    var category: ProductCategory
    var priceUSD: Double
    var rating: Double
    var summary: String
    var details: String
    var careInstructions: String
    var isCustom: Bool

    // Yarn-specific attributes
    var yarnWeight: YarnWeight?
    var fiberContent: String?
    var yardagePerSkein: Int?
    var metersPerSkein: Int?
    var gramsPerSkein: Int?
    var recommendedNeedleUS: String?
    var recommendedNeedleMM: String?
    var gaugeStitchesPer4In: Double?
    var gaugeRowsPer4In: Double?
    var colorways: [YarnColorway]

    // Non-yarn attributes
    var material: String?
    var sizeSpec: String?
    var includedItems: [String]

    init(
        id: UUID = UUID(),
        name: String,
        brand: String,
        category: ProductCategory,
        priceUSD: Double,
        rating: Double = 4.8,
        summary: String,
        details: String,
        careInstructions: String = "Store in a dry place away from direct sunlight.",
        isCustom: Bool = false,
        yarnWeight: YarnWeight? = nil,
        fiberContent: String? = nil,
        yardagePerSkein: Int? = nil,
        metersPerSkein: Int? = nil,
        gramsPerSkein: Int? = nil,
        recommendedNeedleUS: String? = nil,
        recommendedNeedleMM: String? = nil,
        gaugeStitchesPer4In: Double? = nil,
        gaugeRowsPer4In: Double? = nil,
        colorways: [YarnColorway] = [],
        material: String? = nil,
        sizeSpec: String? = nil,
        includedItems: [String] = []
    ) {
        self.id = id
        self.name = name
        self.brand = brand
        self.category = category
        self.priceUSD = priceUSD
        self.rating = rating
        self.summary = summary
        self.details = details
        self.careInstructions = careInstructions
        self.isCustom = isCustom
        self.yarnWeight = yarnWeight
        self.fiberContent = fiberContent
        self.yardagePerSkein = yardagePerSkein
        self.metersPerSkein = metersPerSkein
        self.gramsPerSkein = gramsPerSkein
        self.recommendedNeedleUS = recommendedNeedleUS
        self.recommendedNeedleMM = recommendedNeedleMM
        self.gaugeStitchesPer4In = gaugeStitchesPer4In
        self.gaugeRowsPer4In = gaugeRowsPer4In
        self.colorways = colorways
        self.material = material
        self.sizeSpec = sizeSpec
        self.includedItems = includedItems
    }

    var primaryColorHex: String {
        colorways.first?.hex ?? {
            switch category {
            case .yarn: return "B85D43"
            case .needles: return "5E7A66"
            case .hooks: return "C78D3B"
            case .notions: return "7A546E"
            case .kits: return "4E6070"
            }
        }()
    }

    var formattedPrice: String {
        String(format: "$%.2f", priceUSD)
    }

    var specBadgeText: String {
        if let yarnWeight {
            return yarnWeight.badgeLabel
        }
        if let sizeSpec, !sizeSpec.isEmpty {
            return sizeSpec
        }
        return category.shortLabel
    }
}
