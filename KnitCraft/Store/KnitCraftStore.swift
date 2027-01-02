import Foundation
import Observation

@MainActor
@Observable
final class KnitCraftStore {
    var projects: [KnittingProject] = []
    var stashYarns: [StashYarnItem] = []
    var needles: [NeedleItem] = []
    var shoppingList: [ShoppingItem] = []
    var completedGuideStepIDs: Set<UUID> = []
    var quickCounter: RowCounterState = RowCounterState(targetRows: 40, repeatCycleLength: 4, stitchCount: 20)
    var lastPersistenceError: String?
    var lastCounterAlertBanner: String?

    let yarnPresets: [YarnPreset] = SeedLoader.bundle.yarnPresets
    let guides: [KnittingGuide] = SeedLoader.bundle.guides
    let stitchPatterns: [StitchPattern] = SeedLoader.bundle.stitchPatterns
    let abbreviations: [KnittingAbbreviation] = SeedLoader.bundle.abbreviations

    private let persistence: StorePersistence
    private var counterUndoStacks: [UUID: [RowCounterState]] = [:]
    private var quickCounterUndoStack: [RowCounterState] = []
    private let maxUndoDepth = 25

    init(persistence: StorePersistence = JSONFilePersistence()) {
        self.persistence = persistence
        loadOrSeed()
    }

    private func loadOrSeed() {
        do {
            if let snapshot = try persistence.load() {
                applySnapshot(snapshot)
                return
            }
        } catch {
            lastPersistenceError = "Could not load saved data: \(error.localizedDescription)"
        }
        applySeedData()
        saveSnapshot()
    }

    private func applySnapshot(_ snapshot: AppSnapshot) {
        projects = snapshot.projects
        stashYarns = snapshot.stashYarns
        needles = snapshot.needles
        shoppingList = snapshot.shoppingList
        completedGuideStepIDs = snapshot.completedGuideStepIDs
        quickCounter = snapshot.quickCounter
        counterUndoStacks.removeAll()
        quickCounterUndoStack.removeAll()
    }

    private func applySeedData() {
        let seed = SeedLoader.bundle
        projects = seed.projects
        stashYarns = seed.stashYarns
        needles = seed.needles
        shoppingList = seed.shoppingList
        completedGuideStepIDs = []
        quickCounter = seed.quickCounter
        counterUndoStacks.removeAll()
        quickCounterUndoStack.removeAll()
        lastCounterAlertBanner = nil
    }

    var currentSnapshot: AppSnapshot {
        AppSnapshot(
            schemaVersion: AppSnapshot.currentSchemaVersion,
            projects: projects,
            stashYarns: stashYarns,
            needles: needles,
            shoppingList: shoppingList,
            completedGuideStepIDs: completedGuideStepIDs,
            quickCounter: quickCounter
        )
    }

    private func saveSnapshot() {
        do {
            try persistence.save(currentSnapshot)
            lastPersistenceError = nil
        } catch {
            lastPersistenceError = "Could not save changes: \(error.localizedDescription)"
        }
    }

    func resetToDemoData() {
        applySeedData()
        saveSnapshot()
    }

    // MARK: - Portable Backup (iOS <-> Web)

    func exportSnapshotJSON() throws -> String {
        try SnapshotCodec.encodeString(currentSnapshot)
    }

    func importSnapshotJSON(_ jsonString: String) throws {
        let snapshot = try SnapshotCodec.decode(from: jsonString)
        applySnapshot(snapshot)
        saveSnapshot()
    }

    // MARK: - Lookups

    func project(by id: UUID) -> KnittingProject? {
        projects.first(where: { $0.id == id })
    }

    func yarnPreset(by id: UUID) -> YarnPreset? {
        yarnPresets.first(where: { $0.id == id })
    }

    func guide(by id: UUID) -> KnittingGuide? {
        guides.first(where: { $0.id == id })
    }

    func stashSkeinsAvailable(for material: ProjectMaterialRequirement) -> Double {
        stashYarns.filter { item in
            if let presetID = material.yarnPresetID, item.yarnPresetID == presetID {
                return true
            }
            return item.name.caseInsensitiveCompare(material.name) == .orderedSame
        }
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

    var totalTrackedSeconds: Int {
        projects.reduce(0) { $0 + $1.totalTrackedSeconds }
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

    var unpurchasedShoppingCount: Int {
        shoppingList.filter { !$0.isPurchased }.count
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
        counterUndoStacks[id] = nil
        saveSnapshot()
    }

    func updateProjectStatus(_ status: ProjectStatus, for projectID: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].status = status
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    private func pushUndoState(_ state: RowCounterState, for projectID: UUID) {
        var stack = counterUndoStacks[projectID] ?? []
        stack.append(state)
        if stack.count > maxUndoDepth {
            stack.removeFirst(stack.count - maxUndoDepth)
        }
        counterUndoStacks[projectID] = stack
    }

    func canUndoCounter(for projectID: UUID) -> Bool {
        !(counterUndoStacks[projectID]?.isEmpty ?? true)
    }

    func undoLastCounterAction(for projectID: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }),
              var stack = counterUndoStacks[projectID],
              let previous = stack.popLast() else { return }
        counterUndoStacks[projectID] = stack
        projects[index].counter = previous
        projects[index].updatedAt = Date()
        lastCounterAlertBanner = nil
        saveSnapshot()
    }

    @discardableResult
    func incrementRow(for projectID: UUID, by delta: Int = 1) -> [RowAlert] {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return [] }
        let before = projects[index].counter
        pushUndoState(before, for: projectID)

        let result = CounterEngine.advanceMainRow(before, by: delta)
        projects[index].counter = result.counter
        projects[index].updatedAt = Date()

        if let wrap = result.wrapAlerts.last {
            lastCounterAlertBanner = "\(wrap.title): \(wrap.message)"
        } else if let rem = result.activeReminders.first {
            lastCounterAlertBanner = "\(rem.title): \(rem.message)"
        } else {
            lastCounterAlertBanner = nil
        }

        saveSnapshot()
        return result.wrapAlerts + result.activeReminders
    }

    func incrementRepeat(for projectID: UUID, by delta: Int = 1) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        pushUndoState(projects[index].counter, for: projectID)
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
        pushUndoState(projects[index].counter, for: projectID)
        projects[index].counter.currentRow = 0
        projects[index].counter.repeatCount = 0
        for idx in projects[index].counter.linkedCounters.indices {
            projects[index].counter.linkedCounters[idx].currentValue = 0
            projects[index].counter.linkedCounters[idx].completedCycles = 0
        }
        projects[index].updatedAt = Date()
        lastCounterAlertBanner = nil
        saveSnapshot()
    }

    // MARK: - Linked Counters & Row Reminders

    func addLinkedCounter(for projectID: UUID, counter: LinkedCounter) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].counter.linkedCounters.append(counter)
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    func incrementLinkedCounter(projectID: UUID, counterID: UUID, by delta: Int = 1) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }),
              let cIndex = projects[pIndex].counter.linkedCounters.firstIndex(where: { $0.id == counterID }) else { return }
        pushUndoState(projects[pIndex].counter, for: projectID)
        let current = projects[pIndex].counter.linkedCounters[cIndex]
        let (updated, didWrap) = CounterEngine.incrementLinkedCounter(current, by: delta)
        projects[pIndex].counter.linkedCounters[cIndex] = updated
        if didWrap, let msg = updated.alertOnWrap, !msg.isEmpty {
            lastCounterAlertBanner = "\(updated.name): \(msg)"
        }
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func toggleLinkedCounterLink(projectID: UUID, counterID: UUID) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }),
              let cIndex = projects[pIndex].counter.linkedCounters.firstIndex(where: { $0.id == counterID }) else { return }
        projects[pIndex].counter.linkedCounters[cIndex].linkedToMainRow.toggle()
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func deleteLinkedCounter(projectID: UUID, counterID: UUID) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[pIndex].counter.linkedCounters.removeAll { $0.id == counterID }
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func addRowReminder(for projectID: UUID, reminder: RowReminder) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[pIndex].counter.rowReminders.append(reminder)
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    func deleteRowReminder(projectID: UUID, reminderID: UUID) {
        guard let pIndex = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[pIndex].counter.rowReminders.removeAll { $0.id == reminderID }
        projects[pIndex].updatedAt = Date()
        saveSnapshot()
    }

    // MARK: - Session Timer

    func recordSessionTime(for projectID: UUID, seconds: Int, rowsDelta: Int = 0) {
        guard seconds > 0 || rowsDelta > 0 else { return }
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].totalTrackedSeconds += max(0, seconds)
        projects[index].trackedRowsLogged += max(0, rowsDelta)
        projects[index].updatedAt = Date()
        saveSnapshot()
    }

    // MARK: - Standalone Quick Counter (Tools Tab)

    var canUndoQuickCounter: Bool {
        !quickCounterUndoStack.isEmpty
    }

    func incrementQuickCounter(by delta: Int = 1) {
        quickCounterUndoStack.append(quickCounter)
        if quickCounterUndoStack.count > maxUndoDepth {
            quickCounterUndoStack.removeFirst(quickCounterUndoStack.count - maxUndoDepth)
        }
        quickCounter.currentRow = max(0, quickCounter.currentRow + delta)
        saveSnapshot()
    }

    func incrementQuickRepeat(by delta: Int = 1) {
        quickCounterUndoStack.append(quickCounter)
        if quickCounterUndoStack.count > maxUndoDepth {
            quickCounterUndoStack.removeFirst(quickCounterUndoStack.count - maxUndoDepth)
        }
        let cycle = quickCounter.repeatCycleLength
        if quickCounter.autoWrapRepeat && cycle > 0 {
            quickCounter.repeatCount = ((quickCounter.repeatCount + delta) % cycle + cycle) % cycle
        } else {
            quickCounter.repeatCount = max(0, quickCounter.repeatCount + delta)
        }
        saveSnapshot()
    }

    func undoQuickCounter() {
        guard let previous = quickCounterUndoStack.popLast() else { return }
        quickCounter = previous
        saveSnapshot()
    }

    func resetQuickCounter() {
        quickCounterUndoStack.append(quickCounter)
        quickCounter.currentRow = 0
        quickCounter.repeatCount = 0
        saveSnapshot()
    }

    func updateQuickCounterConfig(targetRows: Int, repeatCycleLength: Int, stitchCount: Int) {
        quickCounter.targetRows = max(1, targetRows)
        quickCounter.repeatCycleLength = max(0, repeatCycleLength)
        quickCounter.stitchCount = max(0, stitchCount)
        if quickCounter.autoWrapRepeat && quickCounter.repeatCycleLength > 0 {
            quickCounter.repeatCount %= quickCounter.repeatCycleLength
        }
        saveSnapshot()
    }

    // MARK: - Steps & Notes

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

    // MARK: - Stash & Needle Inventory Mutations

    func addStashYarn(_ item: StashYarnItem) {
        if let existingIndex = stashYarns.firstIndex(where: {
            if let pid = item.yarnPresetID, $0.yarnPresetID == pid {
                return $0.colorwayName.caseInsensitiveCompare(item.colorwayName) == .orderedSame
            }
            return $0.name.caseInsensitiveCompare(item.name) == .orderedSame &&
                $0.colorwayName.caseInsensitiveCompare(item.colorwayName) == .orderedSame
        }) {
            stashYarns[existingIndex].skeinsOwned += max(0.5, item.skeinsOwned)
            if !item.dyeLot.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                stashYarns[existingIndex].dyeLot = item.dyeLot
            }
            if !item.storageLocation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                stashYarns[existingIndex].storageLocation = item.storageLocation
            }
        } else {
            stashYarns.insert(item, at: 0)
        }
        saveSnapshot()
    }

    func adjustStashSkeins(id: UUID, delta: Double) {
        guard let index = stashYarns.firstIndex(where: { $0.id == id }) else { return }
        let updated = max(0, stashYarns[index].skeinsOwned + delta)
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

    @discardableResult
    func addMissingMaterialsToShoppingList(for projectID: UUID) -> Int {
        guard let project = project(by: projectID) else { return 0 }
        var addedCount = 0

        for material in project.materials {
            if material.category == .yarn {
                let owned = stashSkeinsAvailable(for: material)
                let missing = Int(ceil(max(0, Double(material.quantityNeeded) - owned)))
                guard missing > 0 else { continue }

                if let existingIdx = shoppingList.firstIndex(where: {
                    !$0.isPurchased &&
                    $0.category == .yarn &&
                    $0.name.caseInsensitiveCompare(material.name) == .orderedSame &&
                    ($0.colorwayName ?? "").caseInsensitiveCompare(material.colorwayName ?? "") == .orderedSame
                }) {
                    shoppingList[existingIdx].quantity = max(shoppingList[existingIdx].quantity, missing)
                } else {
                    let preset = material.yarnPresetID.flatMap { yarnPreset(by: $0) }
                    let item = ShoppingItem(
                        yarnPresetID: material.yarnPresetID,
                        name: material.name,
                        brand: preset?.brand ?? "",
                        category: .yarn,
                        colorwayName: material.colorwayName,
                        colorwayHex: material.colorwayHex ?? preset?.primaryHex,
                        quantity: missing,
                        estimatedUnitPrice: 14.00,
                        notes: "Needed for \(project.title)",
                        yarnWeight: preset?.yarnWeight ?? project.yarnWeight,
                        yardsPerSkein: preset?.yardagePerSkein ?? project.yarnWeight.defaultYardsPer100g,
                        gramsPerSkein: preset?.gramsPerSkein ?? 100,
                        fiberContent: preset?.fiberContent
                    )
                    shoppingList.insert(item, at: 0)
                }
                addedCount += 1
            } else if material.category == .needles {
                let needleMM = Self.extractFirstDouble(from: project.needleSizeMM)
                if let needleMM, hasNeedle(matchingMM: needleMM) {
                    continue
                }
                let alreadyListed = shoppingList.contains {
                    !$0.isPurchased && $0.name.caseInsensitiveCompare(material.name) == .orderedSame
                }
                if !alreadyListed {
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
                    addedCount += 1
                }
            } else {
                let alreadyListed = shoppingList.contains {
                    !$0.isPurchased && $0.name.caseInsensitiveCompare(material.name) == .orderedSame
                }
                if !alreadyListed {
                    let item = ShoppingItem(
                        name: material.name,
                        category: material.category,
                        quantity: material.quantityNeeded,
                        notes: "Needed for \(project.title)"
                    )
                    shoppingList.insert(item, at: 0)
                    addedCount += 1
                }
            }
        }

        if addedCount > 0 {
            saveSnapshot()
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
                    if let pid = item.yarnPresetID, $0.yarnPresetID == pid {
                        return $0.colorwayName.caseInsensitiveCompare(resolvedColorName) == .orderedSame
                    }
                    return $0.name.caseInsensitiveCompare(item.name) == .orderedSame &&
                        $0.colorwayName.caseInsensitiveCompare(resolvedColorName) == .orderedSame
                }) {
                    stashYarns[existingIdx].skeinsOwned += Double(item.quantity)
                } else {
                    let stashItem = StashYarnItem(
                        yarnPresetID: item.yarnPresetID,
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
