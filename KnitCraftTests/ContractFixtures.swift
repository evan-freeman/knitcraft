import Foundation
import Testing
@testable import KnitCraft

final class TestBundleAnchor: Sendable {}

struct ContractFixtures: Codable, Sendable {
    struct GaugeCase: Codable, Sendable {
        struct Input: Codable, Sendable {
            let stitchesPerSwatch: Double
            let rowsPerSwatch: Double
            let swatchSize: Double
            let targetWidth: Double
            let targetLength: Double
            let stitchMultiple: Int
        }
        struct Expected: Codable, Sendable {
            let stitchesPerUnit: Double
            let rowsPerUnit: Double
            let exactStitches: Double
            let recommendedCastOn: Int
            let recommendedRows: Int
        }
        let name: String
        let input: Input
        let expected: Expected
    }

    struct YardageCase: Codable, Sendable {
        struct Input: Codable, Sendable {
            let projectType: String
            let weight: Int
            let size: String
            let yardsPerSkein: Int
            let includeTenPercentBuffer: Bool
        }
        struct Expected: Codable, Sendable {
            let estimatedYards: Int
            let estimatedMeters: Int
            let skeinsNeeded: Int
            let includesBuffer: Bool
        }
        let name: String
        let input: Input
        let expected: Expected
    }

    struct SubstitutionCase: Codable, Sendable {
        struct Input: Codable, Sendable {
            let originalSkeins: Double
            let originalYardsPerSkein: Int
            let substituteYardsPerSkein: Int
            let originalWeight: Int
            let substituteWeight: Int
        }
        struct Expected: Codable, Sendable {
            let totalYardsNeeded: Int
            let substituteSkeinsNeeded: Int
            let leftoverYards: Int
            let hasWarning: Bool
            let warningContains: String?
        }
        let name: String
        let input: Input
        let expected: Expected
    }

    struct NeedleCase: Codable, Sendable {
        let name: String
        let mm: Double
        let expectedUS: String
        let expectedUK: String
    }

    struct CounterAdvanceCase: Codable, Sendable {
        struct ExpectedLinked: Codable, Sendable {
            let name: String
            let currentValue: Int
            let completedCycles: Int
        }
        struct Expected: Codable, Sendable {
            let currentRow: Int
            let linkedValues: [ExpectedLinked]
            let wrapAlertsCount: Int
            let activeReminderTitlesAtNewRow: [String]
        }
        let name: String
        let initial: RowCounterState
        let delta: Int
        let expected: Expected
    }

    struct ChartRowCase: Codable, Sendable {
        struct Expected: Codable, Sendable {
            let isActive: Bool
            let activeRowIndex: Int
            let activeRowNumber: Int
            let repeatNumber: Int
            let isRightSide: Bool
            let arrowSymbol: String
        }
        let name: String
        let mode: ChartKnittingMode
        let startRow: Int
        let rowCount: Int
        let projectRow: Int
        let expected: Expected
    }

    let gaugeCases: [GaugeCase]
    let yardageCases: [YardageCase]
    let substitutionCases: [SubstitutionCase]
    let needleCases: [NeedleCase]
    let counterAdvanceCases: [CounterAdvanceCase]
    let chartRowCases: [ChartRowCase]

    static func load() throws -> ContractFixtures {
        let bundle = Bundle(for: TestBundleAnchor.self)
        guard let url = bundle.url(forResource: "contract-fixtures", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(ContractFixtures.self, from: data)
    }
}
