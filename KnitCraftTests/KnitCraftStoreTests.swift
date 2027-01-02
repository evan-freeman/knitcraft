import Foundation
import Testing
@testable import KnitCraft

@MainActor
@Suite("KnitCraftStore Workflows & Persistence")
struct KnitCraftStoreTests {
    private let beanieID = UUID(uuidString: "20000000-0000-4000-8000-000000000002")!
    private let cableThrowID = UUID(uuidString: "20000000-0000-4000-8000-000000000004")!
    private let raglanID = UUID(uuidString: "20000000-0000-4000-8000-000000000003")!

    @Test("Initial seed load populates 4 projects, presets, guides, and stash")
    func initialSeedLoad() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        #expect(store.projects.count == 4)
        #expect(store.yarnPresets.count == 6)
        #expect(store.guides.count == 6)
        #expect(store.stitchPatterns.count == 6)
        #expect(store.abbreviations.count == 24)
        #expect(!store.stashYarns.isEmpty)
        #expect(!store.needles.isEmpty)
        #expect(!store.shoppingList.isEmpty)
    }

    @Test("Main row increment updates linked counters and undo restores exact prior state")
    func linkedCounterAdvanceAndUndo() throws {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let beanieBefore = try #require(store.project(by: beanieID))
        let motifBefore = try #require(beanieBefore.counter.linkedCounters.first(where: { $0.name == "Motif Repeat" }))
        let crownBefore = try #require(beanieBefore.counter.linkedCounters.first(where: { $0.name == "Crown Dec" }))

        store.incrementRow(for: beanieID, by: 1)

        let beanieAfter = try #require(store.project(by: beanieID))
        let motifAfter = try #require(beanieAfter.counter.linkedCounters.first(where: { $0.name == "Motif Repeat" }))
        let crownAfter = try #require(beanieAfter.counter.linkedCounters.first(where: { $0.name == "Crown Dec" }))

        #expect(beanieAfter.counter.currentRow == beanieBefore.counter.currentRow + 1)
        #expect(motifAfter.currentValue == motifBefore.currentValue + 1)
        #expect(crownAfter.currentValue == crownBefore.currentValue) // gated until row 55
        #expect(store.canUndoCounter(for: beanieID))

        store.undoLastCounterAction(for: beanieID)
        let restored = try #require(store.project(by: beanieID))
        #expect(restored.counter.currentRow == beanieBefore.counter.currentRow)
        #expect(restored.counter.linkedCounters.first?.currentValue == motifBefore.currentValue)
    }

    @Test("Session timing accumulates tracked seconds and rows logged")
    func sessionTimeTracking() throws {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let before = try #require(store.project(by: cableThrowID))
        store.recordSessionTime(for: cableThrowID, seconds: 120, rowsDelta: 2)
        let after = try #require(store.project(by: cableThrowID))
        #expect(after.totalTrackedSeconds == before.totalTrackedSeconds + 120)
        #expect(after.trackedRowsLogged == before.trackedRowsLogged + 2)
        #expect(after.minutesPerRowText != nil)
    }

    @Test("Standalone Quick Counter increments, undoes, and resets independently")
    func quickCounterFlow() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        #expect(store.quickCounter.currentRow == 0)
        store.incrementQuickCounter(by: 3)
        #expect(store.quickCounter.currentRow == 3)
        store.undoQuickCounter()
        #expect(store.quickCounter.currentRow == 0)
        store.incrementQuickCounter(by: 5)
        store.resetQuickCounter()
        #expect(store.quickCounter.currentRow == 0)
    }

    @Test("Adding matching yarn to stash merges skeins instead of duplicating")
    func stashMerge() {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        let preset = store.yarnPresets[0]
        let initialCount = store.stashYarns.count
        let initialSkeins = store.stashYarns.first(where: { $0.yarnPresetID == preset.id })?.skeinsOwned ?? 0

        store.addStashYarn(
            StashYarnItem(
                yarnPresetID: preset.id,
                name: preset.name,
                brand: preset.brand,
                yarnWeight: preset.yarnWeight,
                fiberContent: preset.fiberContent,
                colorwayName: preset.colorways[0].name,
                colorwayHex: preset.colorways[0].hex,
                dyeLot: "402A",
                skeinsOwned: 1.5,
                yardsPerSkein: preset.yardagePerSkein
            )
        )

        #expect(store.stashYarns.count == initialCount)
        let updated = store.stashYarns.first(where: { $0.yarnPresetID == preset.id })?.skeinsOwned ?? 0
        #expect(abs(updated - (initialSkeins + 1.5)) < 0.001)
    }

    @Test("Missing materials helper respects owned stash and shopping transfer moves to inventory")
    func missingMaterialsAndPurchaseTransfer() throws {
        let store = KnitCraftStore(persistence: InMemoryPersistence())
        store.shoppingList.removeAll()

        let added = store.addMissingMaterialsToShoppingList(for: raglanID)
        #expect(added >= 1)

        let alpacaItem = try #require(store.shoppingList.first(where: { $0.name == "Cloudsoft Baby Alpaca DK" }))
        #expect(alpacaItem.quantity == 4) // needs 5, owns 1.5 -> ceil(3.5) = 4

        store.toggleShoppingItemPurchased(id: alpacaItem.id)
        let moved = store.movePurchasedItemsToInventory()
        #expect(moved == 1)
    }

    @Test("Portable JSON backup export/import round-trip preserves schema v2 state and strict UTC dates")
    func backupExportImportRoundTrip() throws {
        let store1 = KnitCraftStore(persistence: InMemoryPersistence())
        store1.incrementRow(for: beanieID, by: 2)
        store1.incrementQuickCounter(by: 7)
        let guideStepID = store1.guides[0].steps[0].id
        store1.toggleGuideStep(stepID: guideStepID)

        let json = try store1.exportSnapshotJSON()
        #expect(json.contains("\"schemaVersion\" : 2"))
        // Ensure no fractional milliseconds appear in ISO-8601 timestamps
        #expect(!json.contains(".000Z"))

        let store2 = KnitCraftStore(persistence: InMemoryPersistence())
        try store2.importSnapshotJSON(json)

        #expect(store2.project(by: beanieID)?.counter.currentRow == 20)
        #expect(store2.quickCounter.currentRow == 7)
        #expect(store2.completedGuideStepIDs.contains(guideStepID))
    }

    @Test("JSONFilePersistence round-trips atomically to disk")
    func jsonFilePersistenceRoundTrip() throws {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("knitcraft_v2_test_\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let persistence = JSONFilePersistence(fileURL: tempURL)
        let store1 = KnitCraftStore(persistence: persistence)
        store1.incrementRow(for: cableThrowID, by: 1)

        let store2 = KnitCraftStore(persistence: persistence)
        #expect(store2.project(by: cableThrowID)?.counter.currentRow == 13)
        #expect(store2.lastPersistenceError == nil)
    }
}
