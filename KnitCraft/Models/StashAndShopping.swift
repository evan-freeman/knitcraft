import Foundation

struct StashYarnItem: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var catalogProductID: UUID?
    var name: String
    var brand: String
    var yarnWeight: YarnWeight
    var fiberContent: String
    var colorwayName: String
    var colorwayHex: String
    var dyeLot: String
    var skeinsOwned: Double
    var yardsPerSkein: Int
    var gramsPerSkein: Int
    var storageLocation: String
    var notes: String

    init(
        id: UUID = UUID(),
        catalogProductID: UUID? = nil,
        name: String,
        brand: String,
        yarnWeight: YarnWeight,
        fiberContent: String,
        colorwayName: String,
        colorwayHex: String,
        dyeLot: String = "",
        skeinsOwned: Double = 1.0,
        yardsPerSkein: Int = 200,
        gramsPerSkein: Int = 100,
        storageLocation: String = "Main Basket",
        notes: String = ""
    ) {
        self.id = id
        self.catalogProductID = catalogProductID
        self.name = name
        self.brand = brand
        self.yarnWeight = yarnWeight
        self.fiberContent = fiberContent
        self.colorwayName = colorwayName
        self.colorwayHex = colorwayHex
        self.dyeLot = dyeLot
        self.skeinsOwned = max(0, skeinsOwned)
        self.yardsPerSkein = max(1, yardsPerSkein)
        self.gramsPerSkein = max(1, gramsPerSkein)
        self.storageLocation = storageLocation
        self.notes = notes
    }

    var totalYards: Int {
        Int((skeinsOwned * Double(yardsPerSkein)).rounded())
    }

    var totalMeters: Int {
        Int((Double(totalYards) * 0.9144).rounded())
    }

    var formattedSkeins: String {
        if skeinsOwned.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(skeinsOwned))"
        }
        return String(format: "%.1f", skeinsOwned)
    }
}

enum NeedleType: String, CaseIterable, Codable, Identifiable, Sendable {
    case circular
    case straight
    case doublePointed
    case interchangeable
    case crochetHook

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .circular: return "Circular Needles"
        case .straight: return "Straight Needles"
        case .doublePointed: return "Double-Pointed (DPN)"
        case .interchangeable: return "Interchangeable Set"
        case .crochetHook: return "Crochet Hooks"
        }
    }

    var shortName: String {
        switch self {
        case .circular: return "Circular"
        case .straight: return "Straight"
        case .doublePointed: return "DPN"
        case .interchangeable: return "Interchangeable"
        case .crochetHook: return "Hook"
        }
    }

    var systemImage: String {
        switch self {
        case .circular: return "circle.dashed"
        case .straight: return "line.diagonal"
        case .doublePointed: return "square.stack.3d.down.right"
        case .interchangeable: return "link"
        case .crochetHook: return "wand.and.stars"
        }
    }
}

struct NeedleItem: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var catalogProductID: UUID?
    var type: NeedleType
    var sizeUS: String
    var sizeMM: Double
    var cableLengthInches: Int?
    var material: String
    var brand: String
    var inUseProjectTitle: String?
    var notes: String

    init(
        id: UUID = UUID(),
        catalogProductID: UUID? = nil,
        type: NeedleType,
        sizeUS: String,
        sizeMM: Double,
        cableLengthInches: Int? = nil,
        material: String = "Bamboo",
        brand: String = "",
        inUseProjectTitle: String? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.catalogProductID = catalogProductID
        self.type = type
        self.sizeUS = sizeUS
        self.sizeMM = sizeMM
        self.cableLengthInches = cableLengthInches
        self.material = material
        self.brand = brand
        self.inUseProjectTitle = inUseProjectTitle
        self.notes = notes
    }

    var formattedMM: String {
        if sizeMM.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(sizeMM)) mm"
        }
        if (sizeMM * 10).truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.1f mm", sizeMM)
        }
        return String(format: "%.2f mm", sizeMM)
    }
}

struct ShoppingItem: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var catalogProductID: UUID?
    var name: String
    var brand: String
    var category: ProductCategory
    var colorwayName: String?
    var colorwayHex: String?
    var quantity: Int
    var estimatedUnitPrice: Double
    var isPurchased: Bool
    var notes: String
    var yarnWeight: YarnWeight?
    var yardsPerSkein: Int?
    var gramsPerSkein: Int?
    var fiberContent: String?
    var needleSizeUS: String?
    var needleSizeMM: Double?
    var needleType: NeedleType?

    init(
        id: UUID = UUID(),
        catalogProductID: UUID? = nil,
        name: String,
        brand: String = "",
        category: ProductCategory = .yarn,
        colorwayName: String? = nil,
        colorwayHex: String? = nil,
        quantity: Int = 1,
        estimatedUnitPrice: Double = 0,
        isPurchased: Bool = false,
        notes: String = "",
        yarnWeight: YarnWeight? = nil,
        yardsPerSkein: Int? = nil,
        gramsPerSkein: Int? = nil,
        fiberContent: String? = nil,
        needleSizeUS: String? = nil,
        needleSizeMM: Double? = nil,
        needleType: NeedleType? = nil
    ) {
        self.id = id
        self.catalogProductID = catalogProductID
        self.name = name
        self.brand = brand
        self.category = category
        self.colorwayName = colorwayName
        self.colorwayHex = colorwayHex
        self.quantity = max(1, quantity)
        self.estimatedUnitPrice = max(0, estimatedUnitPrice)
        self.isPurchased = isPurchased
        self.notes = notes
        self.yarnWeight = yarnWeight
        self.yardsPerSkein = yardsPerSkein
        self.gramsPerSkein = gramsPerSkein
        self.fiberContent = fiberContent
        self.needleSizeUS = needleSizeUS
        self.needleSizeMM = needleSizeMM
        self.needleType = needleType
    }

    var lineTotal: Double {
        Double(quantity) * estimatedUnitPrice
    }

    var formattedLineTotal: String {
        String(format: "$%.2f", lineTotal)
    }
}
