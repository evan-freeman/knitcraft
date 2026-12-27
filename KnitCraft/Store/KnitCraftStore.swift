import Foundation
import Observation

@MainActor
@Observable
final class KnitCraftStore {
    var catalog: [CatalogProduct] = []
    var projects: [KnittingProject] = []
    var stashYarns: [StashYarnItem] = []
    var needles: [NeedleItem] = []
    var shoppingList: [ShoppingItem] = []
    var completedGuideStepIDs: Set<UUID> = []
    var lastPersistenceError: String?

    let guides: [KnittingGuide] = SeedGuides.guides
    let stitchPatterns: [StitchPattern] = SeedGuides.stitchPatterns
    let abbreviations: [KnittingAbbreviation] = SeedGuides.abbreviations

    private let persistence: StorePersistence

    init(persistence: StorePersistence = JSONFilePersistence()) {
        self.persistence = persistence
        loadOrSeed()
    }

    private func loadOrSeed() {
        do {
            if let snapshot = try persistence.load() {
                catalog = snapshot.catalog
                projects = snapshot.projects
                stashYarns = snapshot.stashYarns
                needles = snapshot.needles
                shoppingList = snapshot.shoppingList
                completedGuideStepIDs = snapshot.completedGuideStepIDs
                return
            }
        } catch {
            lastPersistenceError = "Could not load saved data: \(error.localizedDescription)"
        }
        applySeedData()
        saveSnapshot()
    }

    private func applySeedData() {
        catalog = SeedCatalog.products
        projects = SeedProjects.projects
        stashYarns = SeedProjects.starterStashYarns
        needles = SeedProjects.starterNeedles
        shoppingList = SeedProjects.starterShoppingList
        completedGuideStepIDs = []
    }

    private func saveSnapshot() {
        let snapshot = AppSnapshot(
            catalog: catalog,
            projects: projects,
            stashYarns: stashYarns,
            needles: needles,
            shoppingList: shoppingList,
            completedGuideStepIDs: completedGuideStepIDs
        )
        do {
            try persistence.save(snapshot)
            lastPersistenceError = nil
        } catch {
            lastPersistenceError = "Could not save changes: \(error.localizedDescription)"
        }
    }

    func resetToDemoData() {
        applySeedData()
        saveSnapshot()
    }

    // MARK: - Lookups

    func project(by id: UUID) -> KnittingProject? {
        projects.first(where: { $0.id == id })
    }

    func product(by id: UUID) -> CatalogProduct? {
        catalog.first(where: { $0.id == id })
    }

    func guide(by id: UUID) -> KnittingGuide? {
        guides.first(where: { $0.id == id })
    }

    func projectsUsing(productID: UUID) -> [KnittingProject] {
        projects.filter { project in
            project.materials.contains(where: { $0.catalogProductID == productID })
        }
    }

    func stashSkeinsAvailable(for catalogProductID: UUID) -> Double {
        stashYarns
            .filter { $0.catalogProductID == catalogProductID }
            .reduce(0) { $0 + $1.skeinsOwned }
    }

    func hasNeedle(matchingMM mm: Double) -> Bool {
        needles.contains { abs($0.sizeMM - mm) < 0.05 }
    }

    func abbreviation(for code: String) -> KnittingAbbreviation? {
        abbreviations.first { $0.code.caseInsensitiveCompare(code) == .orderedSame }
    }

    // MARK: - Summary Metrics

    var activeProjectsCount: Int {
        projects.filter { $0.status == .inProgress }.count
    }

    var completedProjectsCount: Int {
        projects.filter { $0.status == .completed }.count
    }

    var totalRowsKnitted: Int {
        projects.reduce(0) { $0 + $1.counter.currentRow }
    }

    var totalStashSkeins: Double {
        stashYarns.reduce(0) { $0 + $1.skeinsOwned }
    }

    var totalStashYards: Int {
        stashYarns.reduce(0) { $0 + $1.totalYards }
    }

    var shoppingListSubtotal: Double {
        shoppingList.reduce(0) { $0 + $1.lineTotal }
    }

    var purchasedShoppingItemsCount: Int {
        shoppingList.filter(\.isPurchased).count
    }

    // MARK: - Project & Counter Mutations

    func addProject(_ project: KnittingProject) {
        var newProject = project
        newProject.createdAt = Date()
        newProject.updatedAt = Date()
        projects.insert(newProject, at: 0)
        saveSnapshot()
    }

    func updateProject(_ project: KnittingProject) {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else { return }
        var updated = project
        updated.updatedAt = Date()
        projects[index] = updated
        saveSnapshot()
    }

    func deleteProject(id: UUID) {
        projects.removeAll { $0.id == id }
        saveSnapshot()
    }

    func updateProjectStatus(_ status: ProjectStatus, for projectID: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].status = status
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func incrementRow(for projectID: UUID, by delta: Int = 1) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        let updatedRow = max(0, projects[index].counter.currentRow + delta)
        projects[index].counter.currentRow = updatedRow
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func incrementRepeat(for projectID: UUID, by delta: Int = 1) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        let cycle = projects[index].counter.repeatCycleLength
        let autoWrap = projects[index].counter.autoWrapRepeat
        let current = projects[index].counter.repeatCount

        if autoWrap && cycle > 0 {
            let next = ((current + delta) % cycle + cycle) % cycle
            projects[index].counter.repeatCount = next
        } else {
            projects[index].counter.repeatCount = max(0, current + delta)
        }
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func updateCounterConfig(
        for projectID: UUID,
        targetRows: Int,
        repeatCycleLength: Int,
        autoWrapRepeat: Bool,
        stitchCount: Int
    ) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].counter.targetRows = max(1, targetRows)
        projects[index].counter.repeatCycleLength = max(0, repeatCycleLength)
        projects[index].counter.autoWrapRepeat = autoWrapRepeat
        projects[index].counter.stitchCount = max(0, stitchCount)
        if autoWrapRepeat && repeatCycleLength > 0 {
            projects[index].counter.repeatCount %= repeatCycleLength
        }
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func resetCounters(for projectID: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].counter.currentRow = 0
        projects[index].counter.repeatCount = 0
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func toggleProjectStep(projectID: UUID, stepID: UUID) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }),
              let sIndex = projects[pIndex].steps.firstIndex(where: { $0.id == stepID }) else { return }
        projects[pIndex].steps[sIndex].isCompleted.toggle()
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func addProjectStep(projectID: UUID, sectionTitle: String, instruction: String, rowHint: String?) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        let nextOrder = (projects[pIndex].steps.map(\.order).max() ?? 0) + 1
        let trimmedHint = rowHint?.trimmingCharacters(in: .whitespacesAndNewlines)
        let step = ProjectStep(
            order: nextOrder,
            sectionTitle: sectionTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            instruction: instruction.trimmingCharacters(in: .whitespacesAndNewlines),
            rowHint: (trimmedHint?.isEmpty == false) ? trimmedHint : nil
        )
        projects[pIndex].steps.append(step)
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func deleteProjectStep(projectID: UUID, stepID: UUID) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[pIndex].steps.removeAll { $0.id == stepID }
        for idx in projects[pIndex].steps.indices {
            projects[pIndex].steps[idx].order = idx + 1
        }
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func updateProjectNotes(projectID: UUID, notes: String) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[pIndex].notes = notes
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    // MARK: - Catalog Mutations

    func addCatalogProduct(_ product: CatalogProduct) {
        catalog.insert(product, at: 0)
        saveSnapshot()
    }

    // MARK: - Stash & Needle Inventory Mutations

    func addYarnToStash(
        from product: CatalogProduct,
        colorway: YarnColorway,
        skeins: Double,
        dyeLot: String = "",
        location: String = "Main Basket"
    ) {
        let clamped = max(0.5, skeins)
        if let existingIndex = stashYarns.firstIndex(where: {
            $0.catalogProductID == product.id &&
            $0.colorwayName.caseInsensitiveCompare(colorway.name) == .orderedSame
        }) {
            stashYarns[existingIndex].skeinsOwned += clamped
            if !dyeLot.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                stashYarns[existingIndex].dyeLot = dyeLot
            }
            if !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                stashYarns[existingIndex].storageLocation = location
            }
        } else {
            let item = StashYarnItem(
                catalogProductID: product.id,
                name: product.name,
                brand: product.brand,
                yarnWeight: product.yarnWeight ?? .worsted,
                fiberContent: product.fiberContent ?? "Mixed Fiber",
                colorwayName: colorway.name,
                colorwayHex: colorway.hex,
                dyeLot: dyeLot.isEmpty ? colorway.dyeLotHint : dyeLot,
                skeinsOwned: clamped,
                yardsPerSkein: product.yardagePerSkein ?? 200,
                gramsPerSkein: product.gramsPerSkein ?? 100,
                storageLocation: location.isEmpty ? "Main Basket" : location
            )
            stashYarns.insert(item, at: 0)
        }
        saveSnapshot()
    }

    func addCustomStashYarn(_ item: StashYarnItem) {
        stashYarns.insert(item, at: 0)
        saveSnapshot()
    }

    func adjustStashSkeins(id: UUID, delta: Double) {
        guard let index = stashYarns.firstIndex(where: { $0.id == id }) else { return }
        let updated = max(0, (stashYarns[index].skeinsOwned + delta))
        stashYarns[index].skeinsOwned = (updated * 10).rounded() / 10
        saveSnapshot()
    }

    func deleteStashYarn(id: UUID) {
        stashYarns.removeAll { $0.id == id }
        saveSnapshot()
    }

    func addNeedle(_ needle: NeedleItem) {
        needles.insert(needle, at: 0)
        saveSnapshot()
    }

    func deleteNeedle(id: UUID) {
        needles.removeAll { $0.id == id }
        saveSnapshot()
    }

    // MARK: - Shopping List Mutations

    func addToShoppingList(from product: CatalogProduct, colorway: YarnColorway? = nil, quantity: Int = 1) {
        let resolvedColorway = colorway ?? product.colorways.first
        let qty = max(1, quantity)

        if let existingIndex = shoppingList.firstIndex(where: {
            $0.catalogProductID == product.id &&
            ($0.colorwayName ?? "").caseInsensitiveCompare(resolvedColorway?.name ?? "") == .orderedSame &&
            !$0.isPurchased
        }) {
            shoppingList[existingIndex].quantity += qty
        } else {
            let parsedMM = Self.extractFirstDouble(from: product.recommendedNeedleMM)
            let inferredNeedleType: NeedleType? = {
                switch product.category {
                case .needles:
                    let lower = product.name.lowercased()
                    if lower.contains("interchangeable") { return .interchangeable }
                    if lower.contains("double-pointed") || lower.contains("dpn") { return .doublePointed }
                    if lower.contains("straight") { return .straight }
                    return .circular
                case .hooks:
                    return .crochetHook
                default:
                    return nil
                }
            }()

            let item = ShoppingItem(
                catalogProductID: product.id,
                name: product.name,
                brand: product.brand,
                category: product.category,
                colorwayName: resolvedColorway?.name,
                colorwayHex: resolvedColorway?.hex,
                quantity: qty,
                estimatedUnitPrice: product.priceUSD,
                isPurchased: false,
                yarnWeight: product.yarnWeight,
                yardsPerSkein: product.yardagePerSkein,
                gramsPerSkein: product.gramsPerSkein,
                fiberContent: product.fiberContent,
                needleSizeUS: product.recommendedNeedleUS,
                needleSizeMM: parsedMM,
                needleType: inferredNeedleType
            )
            shoppingList.insert(item, at: 0)
        }
        saveSnapshot()
    }

    @discardableResult
    func addMissingMaterialsToShoppingList(for projectID: UUID) -> Int {
        guard let project = project(by: projectID) else { return 0 }
        var addedCount = 0

        for material in project.materials {
            let linkedProduct = material.catalogProductID.flatMap { product(by: $0) }
            if material.category == .yarn {
                let owned = material.catalogProductID.map { stashSkeinsAvailable(for: $0) } ?? 0
                let missing = Int(ceil(max(0, Double(material.quantityNeeded) - owned)))
                guard missing > 0 else { continue }

                if let linkedProduct {
                    let matchedColor = linkedProduct.colorways.first {
                        $0.name.caseInsensitiveCompare(material.colorwayName ?? "") == .orderedSame
                    } ?? linkedProduct.colorways.first
                    addToShoppingList(from: linkedProduct, colorway: matchedColor, quantity: missing)
                } else {
                    let item = ShoppingItem(
                        name: material.name,
                        category: .yarn,
                        colorwayName: material.colorwayName,
                        colorwayHex: material.colorwayHex,
                        quantity: missing,
                        estimatedUnitPrice: 0,
                        notes: "Needed for \(project.title)",
                        yarnWeight: project.yarnWeight,
                        yardsPerSkein: project.yarnWeight.defaultYardsPer100g,
                        gramsPerSkein: 100
                    )
                    shoppingList.insert(item, at: 0)
                    saveSnapshot()
                }
                addedCount += 1
            } else if material.category == .needles {
                let needleMM = Self.extractFirstDouble(from: linkedProduct?.recommendedNeedleMM ?? project.needleSizeMM)
                if let needleMM, hasNeedle(matchingMM: needleMM) {
                    continue
                }
                if let linkedProduct {
                    addToShoppingList(from: linkedProduct, quantity: material.quantityNeeded)
                } else {
                    let item = ShoppingItem(
                        name: material.name,
                        category: .needles,
                        quantity: material.quantityNeeded,
                        notes: "Needed for \(project.title)",
                        needleSizeUS: project.needleSizeUS,
                        needleSizeMM: needleMM,
                        needleType: .circular
                    )
                    shoppingList.insert(item, at: 0)
                    saveSnapshot()
                }
                addedCount += 1
            } else if let linkedProduct {
                let alreadyListed = shoppingList.contains {
                    $0.catalogProductID == linkedProduct.id && !$0.isPurchased
                }
                if !alreadyListed {
                    addToShoppingList(from: linkedProduct, quantity: material.quantityNeeded)
                    addedCount += 1
                }
            }
        }

        return addedCount
    }

    func addCustomShoppingItem(_ item: ShoppingItem) {
        shoppingList.insert(item, at: 0)
        saveSnapshot()
    }

    func toggleShoppingItemPurchased(id: UUID) {
        guard let index = shoppingList.firstIndex(where: { $0.id == id }) else { return }
        shoppingList[index].isPurchased.toggle()
        saveSnapshot()
    }

    func updateShoppingItemQuantity(id: UUID, quantity: Int) {
        guard let index = shoppingList.firstIndex(where: { $0.id == id }) else { return }
        shoppingList[index].quantity = max(1, quantity)
        saveSnapshot()
    }

    func deleteShoppingItem(id: UUID) {
        shoppingList.removeAll { $0.id == id }
        saveSnapshot()
    }

    @discardableResult
    func movePurchasedItemsToInventory() -> Int {
        let purchased = shoppingList.filter(\.isPurchased)
        guard !purchased.isEmpty else { return 0 }

        var movedCount = 0
        for item in purchased {
            if item.category == .yarn {
                let resolvedColorName = item.colorwayName ?? "Natural"
                let resolvedHex = item.colorwayHex ?? "B85D43"
                if let existingIdx = stashYarns.firstIndex(where: {
                    if let pid = item.catalogProductID, $0.catalogProductID == pid {
                        return $0.colorwayName.caseInsensitiveCompare(resolvedColorName) == .orderedSame
                    }
                    return $0.name.caseInsensitiveCompare(item.name) == .orderedSame &&
                        $0.colorwayName.caseInsensitiveCompare(resolvedColorName) == .orderedSame
                }) {
                    stashYarns[existingIdx].skeinsOwned += Double(item.quantity)
                } else {
                    let stashItem = StashYarnItem(
                        catalogProductID: item.catalogProductID,
                        name: item.name,
                        brand: item.brand,
                        yarnWeight: item.yarnWeight ?? .worsted,
                        fiberContent: item.fiberContent ?? "Mixed Fiber",
                        colorwayName: resolvedColorName,
                        colorwayHex: resolvedHex,
                        dyeLot: "New Purchase",
                        skeinsOwned: Double(item.quantity),
                        yardsPerSkein: item.yardsPerSkein ?? 200,
                        gramsPerSkein: item.gramsPerSkein ?? 100,
                        storageLocation: "Main Basket",
                        notes: item.notes
                    )
                    stashYarns.insert(stashItem, at: 0)
                }
                movedCount += 1
            } else if item.category == .needles || item.category == .hooks {
                let needle = NeedleItem(
                    catalogProductID: item.catalogProductID,
                    type: item.needleType ?? (item.category == .hooks ? .crochetHook : .circular),
                    sizeUS: item.needleSizeUS ?? "US 8",
                    sizeMM: item.needleSizeMM ?? 5.0,
                    material: "Standard",
                    brand: item.brand,
                    notes: item.notes
                )
                needles.insert(needle, at: 0)
                movedCount += 1
            } else {
                movedCount += 1
            }
        }

        shoppingList.removeAll(where: \.isPurchased)
        saveSnapshot()
        return movedCount
    }

    // MARK: - Guide Progress Mutations

    func toggleGuideStep(stepID: UUID) {
        if completedGuideStepIDs.contains(stepID) {
            completedGuideStepIDs.remove(stepID)
        } else {
            completedGuideStepIDs.insert(stepID)
        }
        saveSnapshot()
    }

    func guideProgress(for guide: KnittingGuide) -> Double {
        guard !guide.steps.isEmpty else { return 0 }
        let completed = guide.steps.filter { completedGuideStepIDs.contains($0.id) }.count
        return Double(completed) / Double(guide.steps.count)
    }

    func resetGuideProgress(for guide: KnittingGuide) {
        for step in guide.steps {
            completedGuideStepIDs.remove(step.id)
        }
        saveSnapshot()
    }

    // MARK: - Helpers

    static func extractFirstDouble(from text: String?) -> Double? {
        guard let text else { return nil }
        let pattern = #"\d+(\.\d+)?"#
        guard let range = text.range(of: pattern, options: .regularExpression) else { return nil }
        return Double(text[range])
    }
}
