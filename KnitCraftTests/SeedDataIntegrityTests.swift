import XCTest
@testable import KnitCraft

final class SeedDataIntegrityTests: XCTestCase {
    func testCatalogCountsAndUniqueIDs() {
        let products = SeedCatalog.products
        XCTAssertEqual(products.count, 24)
        XCTAssertEqual(Set(products.map(\.id)).count, products.count)

        XCTAssertEqual(products.filter { $0.category == .yarn }.count, 10)
        XCTAssertEqual(products.filter { $0.category == .needles }.count, 5)
        XCTAssertEqual(products.filter { $0.category == .hooks }.count, 2)
        XCTAssertEqual(products.filter { $0.category == .notions }.count, 5)
        XCTAssertEqual(products.filter { $0.category == .kits }.count, 2)

        for product in products {
            XCTAssertTrue(HexValidator.isValidSixDigitHex(product.primaryColorHex), "Invalid hex on \(product.name)")
            if product.category == .yarn {
                XCTAssertNotNil(product.yarnWeight, "Missing yarnWeight on \(product.name)")
                XCTAssertFalse(product.colorways.isEmpty, "Missing colorways on \(product.name)")
                for colorway in product.colorways {
                    XCTAssertTrue(HexValidator.isValidSixDigitHex(colorway.hex), "Invalid colorway hex on \(colorway.name)")
                }
            }
        }
    }

    func testProjectsIntegrityAndCatalogCrossReferences() {
        let projects = SeedProjects.projects
        let catalogIDs = Set(SeedCatalog.products.map(\.id))

        XCTAssertEqual(projects.count, 6)
        XCTAssertEqual(Set(projects.map(\.id)).count, projects.count)

        for project in projects {
            XCTAssertTrue(HexValidator.isValidSixDigitHex(project.accentHex), "Invalid accentHex on \(project.title)")
            XCTAssertFalse(project.steps.isEmpty, "Project \(project.title) must have steps")
            XCTAssertEqual(Set(project.steps.map(\.id)).count, project.steps.count)

            for material in project.materials {
                if let productID = material.catalogProductID {
                    XCTAssertTrue(catalogIDs.contains(productID), "Unresolved catalogProductID \(productID) in \(project.title)")
                }
                if let hex = material.colorwayHex {
                    XCTAssertTrue(HexValidator.isValidSixDigitHex(hex))
                }
            }
        }
    }

    func testGuidesPatternsAndAbbreviationsIntegrity() {
        XCTAssertEqual(SeedGuides.guides.count, 8)
        XCTAssertEqual(Set(SeedGuides.guides.map(\.id)).count, 8)
        for guide in SeedGuides.guides {
            XCTAssertFalse(guide.steps.isEmpty)
            XCTAssertEqual(Set(guide.steps.map(\.id)).count, guide.steps.count)
            XCTAssertTrue(HexValidator.isValidSixDigitHex(guide.accentHex))
        }

        XCTAssertEqual(SeedGuides.stitchPatterns.count, 6)
        XCTAssertEqual(Set(SeedGuides.stitchPatterns.map(\.id)).count, 6)
        for pattern in SeedGuides.stitchPatterns {
            XCTAssertFalse(pattern.rowInstructions.isEmpty)
            XCTAssertTrue(HexValidator.isValidSixDigitHex(pattern.accentHex))
        }

        XCTAssertEqual(SeedGuides.abbreviations.count, 24)
        XCTAssertEqual(Set(SeedGuides.abbreviations.map(\.id)).count, 24)
    }
}
