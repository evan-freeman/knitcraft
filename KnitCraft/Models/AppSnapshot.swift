import Foundation

struct AppSnapshot: Codable, Sendable {
    static let currentSchemaVersion = 2

    var schemaVersion: Int
    var projects: [KnittingProject]
    var stashYarns: [StashYarnItem]
    var needles: [NeedleItem]
    var shoppingList: [ShoppingItem]
    var completedGuideStepIDs: Set<UUID>
    var quickCounter: RowCounterState

    init(
        schemaVersion: Int = AppSnapshot.currentSchemaVersion,
        projects: [KnittingProject],
        stashYarns: [StashYarnItem],
        needles: [NeedleItem],
        shoppingList: [ShoppingItem],
        completedGuideStepIDs: Set<UUID>,
        quickCounter: RowCounterState = RowCounterState(targetRows: 40, repeatCycleLength: 4, stitchCount: 20)
    ) {
        self.schemaVersion = schemaVersion
        self.projects = projects
        self.stashYarns = stashYarns
        self.needles = needles
        self.shoppingList = shoppingList
        self.completedGuideStepIDs = completedGuideStepIDs
        self.quickCounter = quickCounter
    }
}

struct SeedBundle: Codable, Sendable {
    let schemaVersion: Int
    let yarnPresets: [YarnPreset]
    let projects: [KnittingProject]
    let stashYarns: [StashYarnItem]
    let needles: [NeedleItem]
    let shoppingList: [ShoppingItem]
    let guides: [KnittingGuide]
    let stitchPatterns: [StitchPattern]
    let abbreviations: [KnittingAbbreviation]
    let needleConversions: [NeedleSizeEntry]
    let quickCounter: RowCounterState
}
