import Foundation

struct AppSnapshot: Codable, Sendable {
    static let currentSchemaVersion = 1

    var schemaVersion: Int
    var catalog: [CatalogProduct]
    var projects: [KnittingProject]
    var stashYarns: [StashYarnItem]
    var needles: [NeedleItem]
    var shoppingList: [ShoppingItem]
    var completedGuideStepIDs: Set<UUID>

    init(
        schemaVersion: Int = AppSnapshot.currentSchemaVersion,
        catalog: [CatalogProduct],
        projects: [KnittingProject],
        stashYarns: [StashYarnItem],
        needles: [NeedleItem],
        shoppingList: [ShoppingItem],
        completedGuideStepIDs: Set<UUID>
    ) {
        self.schemaVersion = schemaVersion
        self.catalog = catalog
        self.projects = projects
        self.stashYarns = stashYarns
        self.needles = needles
        self.shoppingList = shoppingList
        self.completedGuideStepIDs = completedGuideStepIDs
    }
}
