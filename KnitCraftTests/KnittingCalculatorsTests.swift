import Foundation
import Testing
@testable import KnitCraft

@Suite("KnittingCalculators (Shared Contract Fixtures)")
struct KnittingCalculatorsTests {
    @Test("Gauge calculator matches shared golden vectors")
    func gaugeFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.gaugeCases {
            let result = KnittingCalculators.calculateGauge(
                stitchesPerSwatch: tc.input.stitchesPerSwatch,
                rowsPerSwatch: tc.input.rowsPerSwatch,
                swatchSize: tc.input.swatchSize,
                targetWidth: tc.input.targetWidth,
                targetLength: tc.input.targetLength,
                stitchMultiple: tc.input.stitchMultiple
            )
            #expect(abs(result.stitchesPerUnit - tc.expected.stitchesPerUnit) < 0.001, "\(tc.name): stitchesPerUnit")
            #expect(abs(result.rowsPerUnit - tc.expected.rowsPerUnit) < 0.001, "\(tc.name): rowsPerUnit")
            #expect(abs(result.exactStitches - tc.expected.exactStitches) < 0.001, "\(tc.name): exactStitches")
            #expect(result.recommendedCastOn == tc.expected.recommendedCastOn, "\(tc.name): recommendedCastOn")
            #expect(result.recommendedRows == tc.expected.recommendedRows, "\(tc.name): recommendedRows")
        }
    }

    @Test("Yardage estimator matches shared golden vectors")
    func yardageFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.yardageCases {
            let projectType = try #require(ProjectTypeEstimate(rawValue: tc.input.projectType), "\(tc.name): projectType")
            let weight = try #require(YarnWeight(rawValue: tc.input.weight), "\(tc.name): weight")
            let size = try #require(GarmentSize(rawValue: tc.input.size), "\(tc.name): size")

            let result = KnittingCalculators.estimateYardage(
                projectType: projectType,
                weight: weight,
                size: size,
                yardsPerSkein: tc.input.yardsPerSkein,
                includeTenPercentBuffer: tc.input.includeTenPercentBuffer
            )
            #expect(result.estimatedYards == tc.expected.estimatedYards, "\(tc.name): estimatedYards")
            #expect(result.estimatedMeters == tc.expected.estimatedMeters, "\(tc.name): estimatedMeters")
            #expect(result.skeinsNeeded == tc.expected.skeinsNeeded, "\(tc.name): skeinsNeeded")
            #expect(result.includesBuffer == tc.expected.includesBuffer, "\(tc.name): includesBuffer")
        }
    }

    @Test("Yarn substitution matches shared golden vectors")
    func substitutionFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.substitutionCases {
            let origWeight = try #require(YarnWeight(rawValue: tc.input.originalWeight), "\(tc.name): origWeight")
            let subWeight = try #require(YarnWeight(rawValue: tc.input.substituteWeight), "\(tc.name): subWeight")

            let result = KnittingCalculators.calculateSubstitution(
                originalSkeins: tc.input.originalSkeins,
                originalYardsPerSkein: tc.input.originalYardsPerSkein,
                substituteYardsPerSkein: tc.input.substituteYardsPerSkein,
                originalWeight: origWeight,
                substituteWeight: subWeight
            )
            #expect(result.totalYardsNeeded == tc.expected.totalYardsNeeded, "\(tc.name): totalYardsNeeded")
            #expect(result.substituteSkeinsNeeded == tc.expected.substituteSkeinsNeeded, "\(tc.name): substituteSkeinsNeeded")
            #expect(result.leftoverYards == tc.expected.leftoverYards, "\(tc.name): leftoverYards")
            #expect((result.weightMismatchWarning != nil) == tc.expected.hasWarning, "\(tc.name): hasWarning")
            if let expectedSubstring = tc.expected.warningContains {
                #expect(result.weightMismatchWarning?.contains(expectedSubstring) == true, "\(tc.name): warningContains")
            }
        }
    }

    @Test("Needle conversion matches shared golden vectors and bundled table")
    func needleFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.needleCases {
            let match = KnittingCalculators.closestNeedle(forMM: tc.mm)
            #expect(match.us == tc.expectedUS, "\(tc.name): US")
            #expect(match.uk == tc.expectedUK, "\(tc.name): UK")
        }
        #expect(KnittingCalculators.needleConversionTable.count == SeedLoader.bundle.needleConversions.count)
    }
}
