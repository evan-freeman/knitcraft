import Foundation

enum MeasurementUnit: String, CaseIterable, Identifiable, Sendable {
    case inches
    case centimeters

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .inches: return "in"
        case .centimeters: return "cm"
        }
    }

    var displayName: String {
        switch self {
        case .inches: return "Inches"
        case .centimeters: return "Centimeters"
        }
    }

    var defaultSwatchSize: Double {
        switch self {
        case .inches: return 4.0
        case .centimeters: return 10.0
        }
    }
}

struct GaugeCalculationInput: Hashable, Sendable {
    var stitchesPerSwatch: Double
    var rowsPerSwatch: Double
    var swatchSize: Double
    var targetWidth: Double
    var targetLength: Double
    var stitchMultiple: Int
}

struct GaugeCalculationResult: Hashable, Sendable {
    let stitchesPerUnit: Double
    let rowsPerUnit: Double
    let exactStitches: Double
    let recommendedCastOn: Int
    let recommendedRows: Int

    static let zero = GaugeCalculationResult(
        stitchesPerUnit: 0,
        rowsPerUnit: 0,
        exactStitches: 0,
        recommendedCastOn: 0,
        recommendedRows: 0
    )
}

enum ProjectTypeEstimate: String, CaseIterable, Identifiable, Sendable {
    case scarf
    case beanie
    case mittens
    case socks
    case shawl
    case babyBlanket
    case adultSweater
    case throwBlanket

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .scarf: return "Scarf"
        case .beanie: return "Beanie / Hat"
        case .mittens: return "Mittens (Pair)"
        case .socks: return "Socks (Pair)"
        case .shawl: return "Triangle Shawl"
        case .babyBlanket: return "Baby Blanket"
        case .adultSweater: return "Adult Sweater"
        case .throwBlanket: return "Throw Blanket"
        }
    }

    /// Baseline yardage for a Medium project knit in Worsted (#4) weight yarn.
    var baselineWorstedYards: Double {
        switch self {
        case .scarf: return 400
        case .beanie: return 180
        case .mittens: return 220
        case .socks: return 320
        case .shawl: return 650
        case .babyBlanket: return 1050
        case .adultSweater: return 1250
        case .throwBlanket: return 1900
        }
    }
}

enum GarmentSize: String, CaseIterable, Identifiable, Sendable {
    case small
    case medium
    case large
    case extraLarge

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .extraLarge: return "XL"
        }
    }

    var multiplier: Double {
        switch self {
        case .small: return 0.85
        case .medium: return 1.0
        case .large: return 1.18
        case .extraLarge: return 1.35
        }
    }
}

struct YardageEstimateResult: Hashable, Sendable {
    let estimatedYards: Int
    let estimatedMeters: Int
    let skeinsNeeded: Int
    let includesBuffer: Bool
}

struct YarnSubstitutionResult: Hashable, Sendable {
    let totalYardsNeeded: Int
    let substituteSkeinsNeeded: Int
    let leftoverYards: Int
    let weightMismatchWarning: String?
}

struct NeedleSizeEntry: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let us: String
    let mm: Double
    let uk: String

    var formattedMM: String {
        if mm.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(mm)) mm"
        }
        if (mm * 10).truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.1f mm", mm)
        }
        return String(format: "%.2f mm", mm)
    }
}

enum KnittingCalculators {
    static let yardsToMetersFactor: Double = 0.9144

    static func calculateGauge(
        stitchesPerSwatch: Double,
        rowsPerSwatch: Double,
        swatchSize: Double,
        targetWidth: Double,
        targetLength: Double,
        stitchMultiple: Int = 1
    ) -> GaugeCalculationResult {
        guard swatchSize > 0, swatchSize.isFinite,
              stitchesPerSwatch >= 0, stitchesPerSwatch.isFinite,
              rowsPerSwatch >= 0, rowsPerSwatch.isFinite,
              targetWidth >= 0, targetWidth.isFinite,
              targetLength >= 0, targetLength.isFinite else {
            return .zero
        }

        let stitchesPerUnit = stitchesPerSwatch / swatchSize
        let rowsPerUnit = rowsPerSwatch / swatchSize
        let exactStitches = stitchesPerUnit * targetWidth
        let safeMultiple = max(1, stitchMultiple)

        let castOn: Int
        if exactStitches <= 0 {
            castOn = 0
        } else {
            let rounded = Int((exactStitches / Double(safeMultiple)).rounded()) * safeMultiple
            castOn = max(safeMultiple, rounded)
        }

        let recommendedRows = rowsPerUnit > 0 && targetLength > 0
            ? max(1, Int((rowsPerUnit * targetLength).rounded()))
            : 0

        return GaugeCalculationResult(
            stitchesPerUnit: stitchesPerUnit,
            rowsPerUnit: rowsPerUnit,
            exactStitches: exactStitches,
            recommendedCastOn: castOn,
            recommendedRows: recommendedRows
        )
    }

    static func calculateGauge(_ input: GaugeCalculationInput) -> GaugeCalculationResult {
        calculateGauge(
            stitchesPerSwatch: input.stitchesPerSwatch,
            rowsPerSwatch: input.rowsPerSwatch,
            swatchSize: input.swatchSize,
            targetWidth: input.targetWidth,
            targetLength: input.targetLength,
            stitchMultiple: input.stitchMultiple
        )
    }

    /// Approximate yardage factor compared to Worsted (#4) yarn.
    static func weightYardageMultiplier(for weight: YarnWeight) -> Double {
        switch weight {
        case .lace: return 1.85
        case .fingering: return 1.55
        case .sport: return 1.32
        case .dk: return 1.16
        case .worsted: return 1.00
        case .bulky: return 0.78
        case .superBulky: return 0.56
        case .jumbo: return 0.40
        }
    }

    static func estimateYardage(
        projectType: ProjectTypeEstimate,
        weight: YarnWeight,
        size: GarmentSize,
        yardsPerSkein: Int,
        includeTenPercentBuffer: Bool
    ) -> YardageEstimateResult {
        let baseYards = projectType.baselineWorstedYards
            * weightYardageMultiplier(for: weight)
            * size.multiplier
        let adjusted = includeTenPercentBuffer ? baseYards * 1.10 : baseYards
        let estimatedYards = max(1, Int(adjusted.rounded()))
        let estimatedMeters = max(1, Int((Double(estimatedYards) * yardsToMetersFactor).rounded()))
        let safeYardsPerSkein = max(1, yardsPerSkein)
        let skeinsNeeded = max(1, Int(ceil(Double(estimatedYards) / Double(safeYardsPerSkein))))

        return YardageEstimateResult(
            estimatedYards: estimatedYards,
            estimatedMeters: estimatedMeters,
            skeinsNeeded: skeinsNeeded,
            includesBuffer: includeTenPercentBuffer
        )
    }

    static func calculateSubstitution(
        originalSkeins: Double,
        originalYardsPerSkein: Int,
        substituteYardsPerSkein: Int,
        originalWeight: YarnWeight,
        substituteWeight: YarnWeight
    ) -> YarnSubstitutionResult {
        guard originalSkeins > 0, originalYardsPerSkein > 0, substituteYardsPerSkein > 0 else {
            return YarnSubstitutionResult(
                totalYardsNeeded: 0,
                substituteSkeinsNeeded: 0,
                leftoverYards: 0,
                weightMismatchWarning: nil
            )
        }

        let totalNeeded = Int(ceil(originalSkeins * Double(originalYardsPerSkein)))
        let subSkeins = Int(ceil(Double(totalNeeded) / Double(substituteYardsPerSkein)))
        let totalPurchased = subSkeins * substituteYardsPerSkein
        let leftover = max(0, totalPurchased - totalNeeded)

        let weightDiff = abs(originalWeight.cycNumber - substituteWeight.cycNumber)
        let warning: String?
        if weightDiff == 0 {
            warning = nil
        } else if weightDiff == 1 {
            warning = "Weight differs by 1 category (\(originalWeight.displayName) vs \(substituteWeight.displayName)). Knit a swatch to confirm gauge and drape."
        } else {
            warning = "Large weight mismatch (\(originalWeight.displayName) vs \(substituteWeight.displayName)). Stitch counts, drape, and needle size will change significantly."
        }

        return YarnSubstitutionResult(
            totalYardsNeeded: totalNeeded,
            substituteSkeinsNeeded: subSkeins,
            leftoverYards: leftover,
            weightMismatchWarning: warning
        )
    }

    static let needleConversionTable: [NeedleSizeEntry] = [
        NeedleSizeEntry(id: "us-0", us: "US 0", mm: 2.0, uk: "UK 14"),
        NeedleSizeEntry(id: "us-1", us: "US 1", mm: 2.25, uk: "UK 13"),
        NeedleSizeEntry(id: "us-1.5", us: "US 1.5", mm: 2.5, uk: "UK 12"),
        NeedleSizeEntry(id: "us-2", us: "US 2", mm: 2.75, uk: "UK 12–11"),
        NeedleSizeEntry(id: "us-2.5", us: "US 2.5", mm: 3.0, uk: "UK 11"),
        NeedleSizeEntry(id: "us-3", us: "US 3", mm: 3.25, uk: "UK 10"),
        NeedleSizeEntry(id: "us-4", us: "US 4", mm: 3.5, uk: "UK 9–10"),
        NeedleSizeEntry(id: "us-5", us: "US 5", mm: 3.75, uk: "UK 9"),
        NeedleSizeEntry(id: "us-6", us: "US 6", mm: 4.0, uk: "UK 8"),
        NeedleSizeEntry(id: "us-7", us: "US 7", mm: 4.5, uk: "UK 7"),
        NeedleSizeEntry(id: "us-8", us: "US 8", mm: 5.0, uk: "UK 6"),
        NeedleSizeEntry(id: "us-9", us: "US 9", mm: 5.5, uk: "UK 5"),
        NeedleSizeEntry(id: "us-10", us: "US 10", mm: 6.0, uk: "UK 4"),
        NeedleSizeEntry(id: "us-10.5", us: "US 10.5", mm: 6.5, uk: "UK 3"),
        NeedleSizeEntry(id: "us-11", us: "US 11", mm: 8.0, uk: "UK 0"),
        NeedleSizeEntry(id: "us-13", us: "US 13", mm: 9.0, uk: "UK 00"),
        NeedleSizeEntry(id: "us-15", us: "US 15", mm: 10.0, uk: "UK 000"),
        NeedleSizeEntry(id: "us-17", us: "US 17", mm: 12.75, uk: "—"),
        NeedleSizeEntry(id: "us-19", us: "US 19", mm: 15.0, uk: "—")
    ]

    static func closestNeedle(forMM mm: Double) -> NeedleSizeEntry {
        guard let match = needleConversionTable.min(by: { abs($0.mm - mm) < abs($1.mm - mm) }) else {
            return needleConversionTable[0]
        }
        return match
    }
}
