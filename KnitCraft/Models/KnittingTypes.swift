import Foundation

enum ProductCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case yarn
    case needles
    case hooks
    case notions

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .yarn: return "Yarn"
        case .needles: return "Needles"
        case .hooks: return "Crochet Hooks"
        case .notions: return "Notions"
        }
    }

    var shortLabel: String {
        switch self {
        case .yarn: return "Yarn"
        case .needles: return "Needles"
        case .hooks: return "Hooks"
        case .notions: return "Notions"
        }
    }

    var systemImage: String {
        switch self {
        case .yarn: return "circle.grid.cross.fill"
        case .needles: return "pencil.and.ruler"
        case .hooks: return "wand.and.stars"
        case .notions: return "scissors"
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
        case .dk: return "Versatile sweaters, hats, scarves, cardigans"
        case .worsted: return "Everyday sweaters, blankets, scarves, beanies"
        case .bulky: return "Cozy winter scarves, cables, sofa throws"
        case .superBulky: return "Weekend hats, sculptural cowls, slippers"
        case .jumbo: return "Arm-knit throws, baskets, floor poufs"
        }
    }

    var defaultYardsPer100g: Int {
        switch self {
        case .lace: return 800
        case .fingering: return 420
        case .sport: return 310
        case .dk: return 245
        case .worsted: return 200
        case .bulky: return 130
        case .superBulky: return 85
        case .jumbo: return 45
        }
    }
}

struct YarnColorway: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var hex: String
    var dyeLotHint: String

    init(id: UUID = UUID(), name: String, hex: String, dyeLotHint: String = "") {
        self.id = id
        self.name = name
        self.hex = hex
        self.dyeLotHint = dyeLotHint
    }
}

struct YarnPreset: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var brand: String
    var yarnWeight: YarnWeight
    var fiberContent: String
    var yardagePerSkein: Int
    var gramsPerSkein: Int
    var colorways: [YarnColorway]

    var primaryHex: String {
        colorways.first?.hex ?? "B85D43"
    }
}
