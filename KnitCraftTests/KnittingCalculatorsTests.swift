import XCTest
@testable import KnitCraft

final class KnittingCalculatorsTests: XCTestCase {
    func testGaugeCalculationWithMultipleRounding() {
        let result = KnittingCalculators.calculateGauge(
            stitchesPerSwatch: 18,
            rowsPerSwatch: 24,
            swatchSize: 4,
            targetWidth: 20.5,
            targetLength: 10,
            stitchMultiple: 4
        )

        XCTAssertEqual(result.stitchesPerUnit, 4.5, accuracy: 0.001)
        XCTAssertEqual(result.rowsPerUnit, 6.0, accuracy: 0.001)
        XCTAssertEqual(result.exactStitches, 92.25, accuracy: 0.001)
        XCTAssertEqual(result.recommendedCastOn, 92)
        XCTAssertEqual(result.recommendedCastOn % 4, 0)
        XCTAssertEqual(result.recommendedRows, 60)
    }

    func testGaugeCalculationZeroAndNegativeSafety() {
        let zeroSwatch = KnittingCalculators.calculateGauge(
            stitchesPerSwatch: 18,
            rowsPerSwatch: 24,
            swatchSize: 0,
            targetWidth: 20,
            targetLength: 10,
            stitchMultiple: 2
        )
        XCTAssertEqual(zeroSwatch, .zero)

        let negative = KnittingCalculators.calculateGauge(
            stitchesPerSwatch: -5,
            rowsPerSwatch: 20,
            swatchSize: 4,
            targetWidth: 10,
            targetLength: 10
        )
        XCTAssertEqual(negative, .zero)

        let zeroWidth = KnittingCalculators.calculateGauge(
            stitchesPerSwatch: 18,
            rowsPerSwatch: 24,
            swatchSize: 4,
            targetWidth: 0,
            targetLength: 0,
            stitchMultiple: 4
        )
        XCTAssertEqual(zeroWidth.recommendedCastOn, 0)
        XCTAssertEqual(zeroWidth.recommendedRows, 0)
    }

    func testYardageEstimatorSizesWeightsAndBuffer() {
        let exact = KnittingCalculators.estimateYardage(
            projectType: .adultSweater,
            weight: .worsted,
            size: .medium,
            yardsPerSkein: 200,
            includeTenPercentBuffer: false
        )
        let buffered = KnittingCalculators.estimateYardage(
            projectType: .adultSweater,
            weight: .worsted,
            size: .medium,
            yardsPerSkein: 200,
            includeTenPercentBuffer: true
        )
        let large = KnittingCalculators.estimateYardage(
            projectType: .adultSweater,
            weight: .worsted,
            size: .large,
            yardsPerSkein: 200,
            includeTenPercentBuffer: false
        )
        let bulky = KnittingCalculators.estimateYardage(
            projectType: .adultSweater,
            weight: .bulky,
            size: .medium,
            yardsPerSkein: 130,
            includeTenPercentBuffer: false
        )

        XCTAssertEqual(exact.estimatedYards, 1250)
        XCTAssertEqual(exact.skeinsNeeded, 7)
        XCTAssertTrue(buffered.estimatedYards > exact.estimatedYards)
        XCTAssertEqual(buffered.estimatedYards, 1375)
        XCTAssertTrue(buffered.includesBuffer)
        XCTAssertTrue(large.estimatedYards > exact.estimatedYards)
        XCTAssertTrue(bulky.estimatedYards < exact.estimatedYards)
    }

    func testYarnSubstitutionSameAndMismatchedWeight() {
        let matched = KnittingCalculators.calculateSubstitution(
            originalSkeins: 4,
            originalYardsPerSkein: 200,
            substituteYardsPerSkein: 250,
            originalWeight: .worsted,
            substituteWeight: .worsted
        )
        XCTAssertEqual(matched.totalYardsNeeded, 800)
        XCTAssertEqual(matched.substituteSkeinsNeeded, 4)
        XCTAssertEqual(matched.leftoverYards, 200)
        XCTAssertNil(matched.weightMismatchWarning)

        let slightMismatch = KnittingCalculators.calculateSubstitution(
            originalSkeins: 2,
            originalYardsPerSkein: 218,
            substituteYardsPerSkein: 190,
            originalWeight: .worsted,
            substituteWeight: .dk
        )
        XCTAssertEqual(slightMismatch.substituteSkeinsNeeded, 3)
        XCTAssertNotNil(slightMismatch.weightMismatchWarning)

        let largeMismatch = KnittingCalculators.calculateSubstitution(
            originalSkeins: 2,
            originalYardsPerSkein: 200,
            substituteYardsPerSkein: 100,
            originalWeight: .fingering,
            substituteWeight: .bulky
        )
        XCTAssertTrue(largeMismatch.weightMismatchWarning?.contains("Large weight mismatch") == true)
    }

    func testNeedleConversionLookup() {
        let us8 = KnittingCalculators.closestNeedle(forMM: 5.0)
        XCTAssertEqual(us8.us, "US 8")
        XCTAssertEqual(us8.uk, "UK 6")

        let nearUS1 = KnittingCalculators.closestNeedle(forMM: 2.3)
        XCTAssertEqual(nearUS1.us, "US 1")

        let largest = KnittingCalculators.closestNeedle(forMM: 20.0)
        XCTAssertEqual(largest.us, "US 19")
    }
}
