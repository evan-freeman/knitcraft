import XCTest
@testable import KnitCraft

@MainActor
final class KnitCraftStoreTests: XCTestCase {
    func testInitialSeedLoad() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        XCTAssertEqual(store.catalog.count, 24)
        XCTAssertEqual(store.projects.count, 6)
        XCTAssertEqual(store.guides.count, 8)
        XCTAssertEqual(store.stitchPatterns.count, 6)
        XCTAssertGreaterThanOrEqual(store.abbreviations.count, 24)
        XCTAssertFalse(store.stashYarns.isEmpty)
        XCTAssertFalse(store.needles.isEmpty)
        XCTAssertFalse(store.shoppingList.isEmpty)
    }

    func testRowAndRepeatCountersWithAutoWrap() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let projectID = SeedProjects.IDs.fishermanRibScarf
        let initialRow = store.project(by: projectID)!.counter.currentRow

        store.incrementRow(for: projectID, by: 3)
        XCTAssertEqual(store.project(by: projectID)?.counter.currentRow, initialRow + 3)

        store.incrementRow(for: projectID, by: -999)
        XCTAssertEqual(store.project(by: projectID)?.counter.currentRow, 0)

        store.resetCounters(for: projectID)
        store.updateCounterConfig(for: projectID, targetRows: 100, repeatCycleLength: 4, autoWrapRepeat: true, stitchCount: 31)
        store.incrementRepeat(for: projectID, by: 3)
        XCTAssertEqual(store.project(by: projectID)?.counter.repeatCount, 3)
        store.incrementRepeat(for: projectID, by: 2)
        XCTAssertEqual(store.project(by: projectID)?.counter.repeatCount, 1)

        store.resetCounters(for: projectID)
        XCTAssertEqual(store.project(by: projectID)?.counter.currentRow, 0)
        XCTAssertEqual(store.project(by: projectID)?.counter.repeatCount, 0)
    }

    func testStepCompletionUpdatesProgress() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let projectID = SeedProjects.IDs.weekendRaglanCardigan
        let firstStep = store.project(by: projectID)!.steps[0]

        XCTAssertEqual(store.project(by: projectID)?.completedStepCount, 0)
        store.toggleProjectStep(projectID: projectID, stepID: firstStep.id)
        XCTAssertEqual(store.project(by: projectID)?.completedStepCount, 1)
        XCTAssertGreaterThan(store.project(by: projectID)?.stepCompletionRatio ?? 0, 0)

        store.toggleProjectStep(projectID: projectID, stepID: firstStep.id)
        XCTAssertEqual(store.project(by: projectID)?.completedStepCount, 0)
    }

    func testAddYarnToStashMergesMatchingColorway() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let highland = SeedCatalog.product(by: SeedCatalog.IDs.highlandMerinoWorsted)!
        let terracotta = highland.colorways[0]
        let initialAvailable = store.stashSkeinsAvailable(for: highland.id)

        store.addYarnToStash(from: highland, colorway: terracotta, skeins: 1.5, dyeLot: "402A", location: "Basket")
        XCTAssertEqual(store.stashSkeinsAvailable(for: highland.id), initialAvailable + 1.5, accuracy: 0.001)

        // Ensure it merged into existing terracotta entry rather than creating a duplicate row
        let matchingEntries = store.stashYarns.filter {
            $0.catalogProductID == highland.id && $0.colorwayName == terracotta.name
        }
        XCTAssertEqual(matchingEntries.count, 1)
    }

    func testShoppingListSubtotalAndMovePurchasedToInventory() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let alpaca = SeedCatalog.product(by: SeedCatalog.IDs.cloudsoftAlpacaDK)!
        let initialStashCount = store.stashYarns.count
        let initialNeedleCount = store.needles.count

        // Mark existing alpaca shopping item as purchased
        let alpacaItem = store.shoppingList.first(where: { $0.catalogProductID == alpaca.id })!
        store.toggleShoppingItemPurchased(id: alpacaItem.id)

        // Add and purchase a needle item
        let straight = SeedCatalog.product(by: SeedCatalog.IDs.ergonomicStraightUS10)!
        store.addToShoppingList(from: straight, quantity: 1)
        let needleItem = store.shoppingList.first(where: { $0.catalogProductID == straight.id })!
        store.toggleShoppingItemPurchased(id: needleItem.id)

        XCTAssertEqual(store.purchasedShoppingItemsCount, 2)
        XCTAssertGreaterThan(store.shoppingListSubtotal, 0)

        let moved = store.movePurchasedItemsToInventory()
        XCTAssertEqual(moved, 2)
        XCTAssertEqual(store.purchasedShoppingItemsCount, 0)
        XCTAssertEqual(store.stashYarns.count, initialStashCount + 1)
        XCTAssertEqual(store.needles.count, initialNeedleCount + 1)
    }

    func testAddMissingMaterialsToShoppingListRespectsStash() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        store.shoppingList.removeAll()

        // Fisherman Rib Scarf already has 2/2 skeins Terracotta Clay and US 8 needle in starter stash
        let beanieAdded = store.addMissingMaterialsToShoppingList(for: SeedProjects.IDs.nordicFairIsleBeanie)
        XCTAssertGreaterThanOrEqual(beanieAdded, 1)

        let spruceInList = store.shoppingList.first { $0.catalogProductID == SeedCatalog.IDs.nordicTweedAran }
        XCTAssertEqual(spruceInList?.quantity, 1) // needs 2, owns 1.5 -> ceil(0.5) = 1
    }

    func testJSONPersistenceRoundTrip() throws {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("knitcraft_test_\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let persistence = JSONFilePersistence(fileURL: tempURL)
        let store1 = KnitCraftStore(persistence: persistence)
        store1.incrementRow(for: SeedProjects.IDs.fishermanRibScarf, by: 7)
        let guideStepID = SeedGuides.guides[0].steps[0].id
        store1.toggleGuideStep(stepID: guideStepID)

        let expectedRow = store1.project(by: SeedProjects.IDs.fishermanRibScarf)!.counter.currentRow

        let store2 = KnitCraftStore(persistence: persistence)
        XCTAssertEqual(store2.project(by: SeedProjects.IDs.fishermanRibScarf)?.counter.currentRow, expectedRow)
        XCTAssertTrue(store2.completedGuideStepIDs.contains(guideStepID))
        XCTAssertNil(store2.lastPersistenceError)
    }
}
