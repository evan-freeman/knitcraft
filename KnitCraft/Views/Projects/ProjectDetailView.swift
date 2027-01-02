import SwiftUI

struct ProjectDetailView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let projectID: UUID

    @State private var showingFocusCounter = false
    @State private var showingEditProject = false
    @State private var showingAddStep = false
    @State private var showingCounterSettings = false
    @State private var showingAddLinkedCounter = false
    @State private var showingAddReminder = false
    @State private var showingDeleteConfirm = false
    @State private var selectedAbbreviation: KnittingAbbreviation?
    @State private var toastMessage: String?

    @State private var newStepTitle = ""
    @State private var newStepInstruction = ""
    @State private var newStepHint = ""

    @State private var editTargetRows = 60
    @State private var editCycleLength = 4
    @State private var editAutoWrap = true
    @State private var editStitchCount = 0

    @State private var newLinkedName = ""
    @State private var newLinkedCycle = 8
    @State private var newLinkedStartRow = 1
    @State private var newLinkedAutoWrap = true
    @State private var newLinkedToMain = true
    @State private var newLinkedAlert = ""

    @State private var newRemTitle = ""
    @State private var newRemMessage = ""
    @State private var newRemMode = 0 // 0 = exact row, 1 = every N rows
    @State private var newRemRow = 20
    @State private var newRemInterval = 6
    @State private var newRemStartRow = 1

    private var project: KnittingProject? {
        store.project(by: projectID)
    }

    var body: some View {
        Group {
            if let project {
                ScrollView {
                    VStack(spacing: 16) {
                        headerCard(project)
                        counterCard(project)
                        if let chart = project.stitchChart {
                            StitchChartView(chart: chart, currentRow: project.counter.currentRow) { delta in
                                store.incrementRow(for: project.id, by: delta)
                            }
                        }
                        stepsCard(project)
                        materialsCard(project)
                        notesAndGaugeCard(project)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(KnitTheme.pageBackground)
                .navigationTitle(project.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                showingEditProject = true
                            } label: {
                                Label("Edit Project", systemImage: "pencil")
                            }
                            Button {
                                showingFocusCounter = true
                            } label: {
                                Label("Open Focus Counter", systemImage: "timer")
                            }
                            Divider()
                            Button(role: .destructive) {
                                showingDeleteConfirm = true
                            } label: {
                                Label("Delete Project", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
                .overlay(alignment: .bottom) {
                    if let toastMessage {
                        Text(toastMessage)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Color.primary.opacity(0.88), in: Capsule())
                            .padding(.bottom, 16)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: toastMessage)
                .fullScreenCover(isPresented: $showingFocusCounter) {
                    FocusCounterView(projectID: projectID)
                }
                .sheet(isPresented: $showingEditProject) {
                    AddEditProjectView(editingProject: project)
                }
                .sheet(isPresented: $showingAddStep) {
                    addStepSheet
                }
                .sheet(isPresented: $showingCounterSettings) {
                    counterSettingsSheet(project)
                }
                .sheet(isPresented: $showingAddLinkedCounter) {
                    addLinkedCounterSheet(project)
                }
                .sheet(isPresented: $showingAddReminder) {
                    addReminderSheet(project)
                }
                .sheet(item: $selectedAbbreviation) { abbr in
                    AbbreviationDetailSheet(abbreviation: abbr)
                        .presentationDetents([.height(220)])
                }
                .confirmationDialog(
                    "Delete \(project.title)?",
                    isPresented: $showingDeleteConfirm,
                    titleVisibility: .visible
                ) {
                    Button("Delete Project", role: .destructive) {
                        store.deleteProject(id: projectID)
                        dismiss()
                    }
                }
            } else {
                ContentUnavailableView(
                    "Project Not Found",
                    systemImage: "exclamationmark.triangle",
                    description: Text("This project may have been deleted.")
                )
            }
        }
    }

    // MARK: - Sections

    private func headerCard(_ project: KnittingProject) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.title)
                        .font(KnitTheme.editorialTitle)
                    Text(project.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    ForEach(ProjectStatus.allCases) { status in
                        Button {
                            store.updateProjectStatus(status, for: project.id)
                        } label: {
                            Label(status.displayName, systemImage: status.systemImage)
                        }
                    }
                } label: {
                    StatusBadge(status: project.status)
                }
            }

            Divider()

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 10) {
                SpecItem(label: "Yarn Weight", value: project.yarnWeight.badgeLabel)
                SpecItem(label: "Needles", value: "\(project.needleSizeUS) (\(project.needleSizeMM))")
                SpecItem(label: "Skill Level", value: project.difficulty.displayName)
                SpecItem(label: "Time Knit", value: project.totalTrackedSeconds > 0 ? (project.formattedTrackedTime + (project.minutesPerRowText.map { " • \($0)" } ?? "")) : "Not started")
            }

            VStack(alignment: .leading, spacing: 5) {
                ProgressView(value: project.overallProgress)
                    .tint(Color(hex: project.accentHex))
                HStack {
                    Text("Overall Progress")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int((project.overallProgress * 100).rounded()))%")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(Color(hex: project.accentHex))
                }
            }
        }
        .knitCard()
    }

    private func counterCard(_ project: KnittingProject) -> some View {
        let activeReminders = CounterEngine.activeAlerts(for: project.counter.currentRow, counter: project.counter)

        return VStack(spacing: 14) {
            HStack {
                Label("Row & Linked Counters", systemImage: "number.circle.fill")
                    .font(KnitTheme.sectionHeader)
                Spacer()
                if store.canUndoCounter(for: project.id) {
                    Button {
                        store.undoLastCounterAction(for: project.id)
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(KnitTheme.slate.opacity(0.14), in: Capsule())
                            .foregroundStyle(KnitTheme.slate)
                    }
                }
                Button {
                    editTargetRows = project.counter.targetRows
                    editCycleLength = project.counter.repeatCycleLength
                    editAutoWrap = project.counter.autoWrapRepeat
                    editStitchCount = project.counter.stitchCount
                    showingCounterSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.subheadline)
                }
                .accessibilityLabel("Configure Counter")

                Button {
                    showingFocusCounter = true
                } label: {
                    Label("Focus", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(KnitTheme.accent.opacity(0.14), in: Capsule())
                }
            }

            // Active Row Reminder / Wrap Alert Banner
            if !activeReminders.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(activeReminders) { alert in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "bell.badge.fill")
                                .foregroundStyle(KnitTheme.ochre)
                                .font(.caption)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Row \(project.counter.currentRow) • \(alert.title)")
                                    .font(.caption.weight(.bold))
                                Text(alert.message)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                }
                .padding(10)
                .background(KnitTheme.ochre.opacity(0.15), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            // Primary Row Counter Box
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MAIN ROW")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(project.counter.currentRow)")
                            .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
                        Text("/ \(project.counter.targetRows)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    if project.counter.stitchCount > 0 {
                        Text("\(project.counter.stitchCount) active sts")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                HStack(spacing: 12) {
                    Button {
                        store.incrementRow(for: project.id, by: -1)
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Decrease Row")
                    .disabled(project.counter.currentRow <= 0)

                    Button {
                        let alerts = store.incrementRow(for: project.id, by: 1)
                        if let wrap = alerts.first(where: \.isWrapAlert) {
                            showToast("\(wrap.title): \(wrap.message)")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(KnitTheme.accent)
                    }
                    .accessibilityLabel("Increase Row")
                }
            }
            .padding(12)
            .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .sensoryFeedback(.impact(flexibility: .soft), trigger: project.counter.currentRow)

            // Linked Secondary Counters
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("LINKED COUNTERS")
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        newLinkedName = ""
                        newLinkedCycle = 8
                        newLinkedStartRow = max(1, project.counter.currentRow)
                        newLinkedAutoWrap = true
                        newLinkedToMain = true
                        newLinkedAlert = ""
                        showingAddLinkedCounter = true
                    } label: {
                        Label("Add Counter", systemImage: "plus")
                            .font(.caption.weight(.semibold))
                    }
                }

                if project.counter.linkedCounters.isEmpty {
                    Text("Add a linked counter to track repeats, cable twists, or decreases alongside the main row.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(project.counter.linkedCounters) { lc in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(Color(hex: lc.tintHex))
                                .frame(width: 10, height: 10)

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(lc.name)
                                        .font(.subheadline.weight(.semibold))
                                    Button {
                                        store.toggleLinkedCounterLink(projectID: project.id, counterID: lc.id)
                                    } label: {
                                        Text(lc.linkedToMainRow ? "Linked" : "Manual")
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background((lc.linkedToMainRow ? KnitTheme.sage : KnitTheme.slate).opacity(0.15), in: Capsule())
                                            .foregroundStyle(lc.linkedToMainRow ? KnitTheme.sage : KnitTheme.slate)
                                    }
                                    .buttonStyle(.plain)
                                }
                                Text(linkedCounterSubtitle(lc))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            HStack(spacing: 8) {
                                Button {
                                    store.incrementLinkedCounter(projectID: project.id, counterID: lc.id, by: -1)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .font(.title3)
                                        .foregroundStyle(.secondary)
                                }
                                .buttonStyle(.plain)

                                Text(lc.cycleLength > 0 ? "\(lc.currentValue)/\(lc.cycleLength)" : "\(lc.currentValue)")
                                    .font(.subheadline.weight(.bold).monospacedDigit())
                                    .frame(minWidth: 38)

                                Button {
                                    store.incrementLinkedCounter(projectID: project.id, counterID: lc.id, by: 1)
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(Color(hex: lc.tintHex))
                                }
                                .buttonStyle(.plain)

                                Button(role: .destructive) {
                                    store.deleteLinkedCounter(projectID: project.id, counterID: lc.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary.opacity(0.6))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(10)
                        .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }

            Divider()

            // Row Reminders List
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("ROW REMINDERS")
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        newRemTitle = ""
                        newRemMessage = ""
                        newRemMode = 0
                        newRemRow = max(1, project.counter.currentRow + 2)
                        newRemInterval = 6
                        newRemStartRow = max(1, project.counter.currentRow)
                        showingAddReminder = true
                    } label: {
                        Label("Add Reminder", systemImage: "bell.badge.plus")
                            .font(.caption.weight(.semibold))
                    }
                }

                if project.counter.rowReminders.isEmpty {
                    Text("No row reminders yet — schedule alerts for shaping, twists, or color changes.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(project.counter.rowReminders) { rem in
                        let isActiveNow = activeReminders.contains { $0.title == rem.title && $0.message == rem.message }
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: isActiveNow ? "bell.badge.fill" : "bell")
                                .font(.caption)
                                .foregroundStyle(isActiveNow ? KnitTheme.ochre : .secondary)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(rem.title)
                                        .font(.caption.weight(.semibold))
                                    Text(rem.ruleSummary)
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1)
                                        .background((isActiveNow ? KnitTheme.ochre : KnitTheme.slate).opacity(0.14), in: Capsule())
                                        .foregroundStyle(isActiveNow ? KnitTheme.ochre : KnitTheme.slate)
                                }
                                Text(rem.message)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                store.deleteRowReminder(projectID: project.id, reminderID: rem.id)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary.opacity(0.6))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(8)
                        .background(
                            (isActiveNow ? KnitTheme.ochre.opacity(0.10) : KnitTheme.pageBackground),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                    }
                }
            }
        }
        .knitCard()
    }

    private func linkedCounterSubtitle(_ lc: LinkedCounter) -> String {
        var parts: [String] = []
        if lc.startRow > 1 { parts.append("from row \(lc.startRow)") }
        if lc.cycleLength > 0 { parts.append("\(lc.completedCycles) done") }
        if let alert = lc.alertOnWrap, !alert.isEmpty { parts.append("alert on wrap") }
        return parts.isEmpty ? "free count" : parts.joined(separator: " • ")
    }

    private func stepsCard(_ project: KnittingProject) -> some View {
        let sortedSteps = project.steps.sorted(by: { $0.order < $1.order })
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Step-by-Step Instructions", systemImage: "checklist")
                    .font(KnitTheme.sectionHeader)
                Spacer()
                Button {
                    newStepTitle = ""
                    newStepInstruction = ""
                    newStepHint = ""
                    showingAddStep = true
                } label: {
                    Label("Add", systemImage: "plus")
                        .font(.caption.weight(.semibold))
                }
            }

            if sortedSteps.isEmpty {
                Text("No steps added yet. Tap Add to record pattern instructions.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(sortedSteps) { step in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 10) {
                            Button {
                                store.toggleProjectStep(projectID: project.id, stepID: step.id)
                            } label: {
                                Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(step.isCompleted ? KnitTheme.sage : Color.secondary)
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("\(step.order). \(step.sectionTitle)")
                                        .font(.subheadline.weight(.semibold))
                                        .strikethrough(step.isCompleted, color: .secondary)
                                        .foregroundStyle(step.isCompleted ? .secondary : .primary)
                                    Spacer()
                                    if let hint = step.rowHint {
                                        Text(hint)
                                            .font(.caption2.weight(.semibold))
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(KnitTheme.pageBackground, in: Capsule())
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Text(step.instruction)
                                    .font(.subheadline)
                                    .foregroundStyle(step.isCompleted ? .secondary : .primary)
                                    .fixedSize(horizontal: false, vertical: true)

                                if !step.abbreviationsUsed.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 6) {
                                            ForEach(step.abbreviationsUsed, id: \.self) { code in
                                                Button {
                                                    if let found = store.abbreviation(for: code) {
                                                        selectedAbbreviation = found
                                                    }
                                                } label: {
                                                    Text(code)
                                                        .font(.caption2.weight(.bold))
                                                        .padding(.horizontal, 7)
                                                        .padding(.vertical, 3)
                                                        .background(KnitTheme.plum.opacity(0.14), in: Capsule())
                                                        .foregroundStyle(KnitTheme.plum)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }
                                }
                            }

                            Button(role: .destructive) {
                                store.deleteProjectStep(projectID: project.id, stepID: step.id)
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(.secondary.opacity(0.6))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(10)
                    .background(KnitTheme.pageBackground.opacity(step.isCompleted ? 0.55 : 1.0), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .knitCard()
    }

    private func materialsCard(_ project: KnittingProject) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Materials & Stash Check", systemImage: "archivebox")
                    .font(KnitTheme.sectionHeader)
                Spacer()
            }

            ForEach(project.materials) { material in
                HStack(spacing: 10) {
                    if let hex = material.colorwayHex {
                        YarnSwatchBadge(hex: hex, size: 28)
                    } else {
                        Image(systemName: material.category.systemImage)
                            .font(.subheadline)
                            .foregroundStyle(KnitTheme.accent)
                            .frame(width: 28, height: 28)
                            .background(KnitTheme.accent.opacity(0.12), in: Circle())
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(material.name)
                            .font(.subheadline.weight(.medium))
                        Text("\(material.quantityNeeded) \(material.unitLabel)" + (material.colorwayName.map { " • \($0)" } ?? ""))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if material.category == .yarn {
                        let owned = store.stashSkeinsAvailable(for: material)
                        let enough = owned >= Double(material.quantityNeeded)
                        Text(enough ? "In Stash" : String(format: "%.1f/%d", owned, material.quantityNeeded))
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background((enough ? KnitTheme.sage : KnitTheme.ochre).opacity(0.15), in: Capsule())
                            .foregroundStyle(enough ? KnitTheme.sage : KnitTheme.ochre)
                    }
                }
            }

            Button {
                let added = store.addMissingMaterialsToShoppingList(for: project.id)
                if added > 0 {
                    showToast("Added \(added) missing item\(added == 1 ? "" : "s") to Shopping List")
                } else {
                    showToast("All yarn & needles already in stash!")
                }
            } label: {
                Label("Add Missing Materials to Shopping List", systemImage: "cart.badge.plus")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(KnitTheme.sage)
        }
        .knitCard()
    }

    private func notesAndGaugeCard(_ project: KnittingProject) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Gauge, Dimensions & Notes", systemImage: "note.text")
                .font(KnitTheme.sectionHeader)

            SpecItem(label: "Target Gauge", value: project.gaugeSummary)
            SpecItem(label: "Finished Size", value: project.finishedDimensions)

            Divider()

            Text("Project Notes")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            TextEditor(
                text: Binding(
                    get: { project.notes },
                    set: { store.updateProjectNotes(projectID: project.id, notes: $0) }
                )
            )
            .frame(minHeight: 80)
            .padding(6)
            .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .knitCard()
    }

    // MARK: - Sheets

    private var addStepSheet: some View {
        NavigationStack {
            Form {
                Section("Step Details") {
                    TextField("Section Title (e.g., Cuff Ribbing)", text: $newStepTitle)
                    TextField("Row Hint (optional, e.g., Rows 1–12)", text: $newStepHint)
                    TextEditor(text: $newStepInstruction)
                        .frame(minHeight: 110)
                }
            }
            .navigationTitle("Add Pattern Step")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddStep = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.addProjectStep(
                            projectID: projectID,
                            sectionTitle: newStepTitle,
                            instruction: newStepInstruction,
                            rowHint: newStepHint
                        )
                        showingAddStep = false
                    }
                    .disabled(newStepTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                              newStepInstruction.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addLinkedCounterSheet(_ project: KnittingProject) -> some View {
        NavigationStack {
            Form {
                Section("Counter Setup") {
                    TextField("Name (e.g., Sleeve Decrease)", text: $newLinkedName)
                    Stepper("Cycle Length: \(newLinkedCycle == 0 ? "Free" : "\(newLinkedCycle) rows")", value: $newLinkedCycle, in: 0...100)
                    Stepper("Start at Main Row: \(newLinkedStartRow)", value: $newLinkedStartRow, in: 1...max(1, project.counter.targetRows))
                    Toggle("Auto-Wrap Repeat", isOn: $newLinkedAutoWrap)
                    Toggle("Link to Main Row Counter", isOn: $newLinkedToMain)
                    TextField("Alert message on wrap (optional)", text: $newLinkedAlert)
                }
            }
            .navigationTitle("New Linked Counter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddLinkedCounter = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let counter = LinkedCounter(
                            name: newLinkedName.trimmingCharacters(in: .whitespaces),
                            cycleLength: newLinkedCycle,
                            autoWrap: newLinkedAutoWrap,
                            linkedToMainRow: newLinkedToMain,
                            startRow: newLinkedStartRow,
                            alertOnWrap: newLinkedAlert.trimmingCharacters(in: .whitespaces).isEmpty ? nil : newLinkedAlert.trimmingCharacters(in: .whitespaces),
                            tintHex: "5E7A66"
                        )
                        store.addLinkedCounter(for: project.id, counter: counter)
                        showingAddLinkedCounter = false
                    }
                    .disabled(newLinkedName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addReminderSheet(_ project: KnittingProject) -> some View {
        NavigationStack {
            Form {
                Section("Reminder Details") {
                    TextField("Title (e.g., Twist Cable)", text: $newRemTitle)
                    TextField("Message", text: $newRemMessage)
                    Picker("Trigger Type", selection: $newRemMode) {
                        Text("Specific Row").tag(0)
                        Text("Every N Rows").tag(1)
                    }
                    .pickerStyle(.segmented)
                    if newRemMode == 0 {
                        Stepper("On Row: \(newRemRow)", value: $newRemRow, in: 1...2000)
                    } else {
                        Stepper("Every \(newRemInterval) rows", value: $newRemInterval, in: 2...100)
                        Stepper("Starting Row: \(newRemStartRow)", value: $newRemStartRow, in: 1...2000)
                    }
                }
            }
            .navigationTitle("New Row Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddReminder = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let rem = RowReminder(
                            title: newRemTitle.trimmingCharacters(in: .whitespaces),
                            message: newRemMessage.trimmingCharacters(in: .whitespaces),
                            triggerRow: newRemMode == 0 ? newRemRow : nil,
                            everyNRows: newRemMode == 1 ? newRemInterval : nil,
                            startRow: newRemMode == 1 ? newRemStartRow : 1
                        )
                        store.addRowReminder(for: project.id, reminder: rem)
                        showingAddReminder = false
                    }
                    .disabled(newRemTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                              newRemMessage.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func counterSettingsSheet(_ project: KnittingProject) -> some View {
        NavigationStack {
            Form {
                Section("Counter Limits") {
                    Stepper("Target Rows: \(editTargetRows)", value: $editTargetRows, in: 1...2000)
                    Stepper("Repeat Cycle: \(editCycleLength)", value: $editCycleLength, in: 0...100)
                    Toggle("Auto-Wrap Repeat Counter", isOn: $editAutoWrap)
                    Stepper("Stitch Count: \(editStitchCount)", value: $editStitchCount, in: 0...1000)
                }
                Section {
                    Button(role: .destructive) {
                        store.resetCounters(for: project.id)
                        showingCounterSettings = false
                    } label: {
                        Label("Reset Row & Linked Counters to 0", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Counter Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingCounterSettings = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        store.updateCounterConfig(
                            for: project.id,
                            targetRows: editTargetRows,
                            repeatCycleLength: editCycleLength,
                            autoWrapRepeat: editAutoWrap,
                            stitchCount: editStitchCount
                        )
                        showingCounterSettings = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func showToast(_ message: String) {
        toastMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2.6))
            await MainActor.run {
                if toastMessage == message {
                    toastMessage = nil
                }
            }
        }
    }
}

struct SpecItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
    }
}

struct AbbreviationDetailSheet: View {
    let abbreviation: KnittingAbbreviation

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(abbreviation.code)
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(KnitTheme.plum)
                Spacer()
                Text(abbreviation.category)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(KnitTheme.plum.opacity(0.14), in: Capsule())
                    .foregroundStyle(KnitTheme.plum)
            }
            Text(abbreviation.fullName)
                .font(.headline)
            Text(abbreviation.explanation)
                .font(.body)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(20)
    }
}
