import Foundation
import Testing
@testable import KnitCraft

@Suite("Shared Seed Data Integrity")
struct SeedDataIntegrityTests {
    @Test("Bundled seed-data.json decodes with unique IDs, valid hexes, and valid stitch charts")
    func seedIntegrity() throws {
        let seed = SeedLoader.bundle
        #expect(seed.schemaVersion == 2)
        #expect(seed.projects.count == 4)
        #expect(Set(seed.projects.map(\.id)).count == 4)
        #expect(seed.yarnPresets.count == 6)
        #expect(seed.guides.count == 6)
        #expect(seed.stitchPatterns.count == 6)
        #expect(seed.abbreviations.count == 24)
        #expect(seed.needleConversions.count == 19)

        for project in seed.projects {
            #expect(HexValidator.isValidSixDigitHex(project.accentHex))
            #expect(!project.steps.isEmpty)
            #expect(Set(project.steps.map(\.id)).count == project.steps.count)

            for lc in project.counter.linkedCounters {
                #expect(HexValidator.isValidSixDigitHex(lc.tintHex))
            }

            if let chart = project.stitchChart {
                #expect(chart.rowCount > 0)
                #expect(chart.columnCount > 0)
                let legendCodes = Set(chart.legend.map(\.code))
                for legend in chart.legend {
                    #expect(HexValidator.isValidSixDigitHex(legend.hex))
                }
                for row in chart.rows {
                    #expect(row.count == chart.columnCount)
                    for code in row {
                        #expect(legendCodes.contains(code))
                    }
                }
            }
        }

        for guide in seed.guides {
            #expect(!guide.steps.isEmpty)
            #expect(HexValidator.isValidSixDigitHex(guide.accentHex))
        }
        for pattern in seed.stitchPatterns {
            #expect(!pattern.rowInstructions.isEmpty)
            #expect(HexValidator.isValidSixDigitHex(pattern.accentHex))
        }
    }
}
