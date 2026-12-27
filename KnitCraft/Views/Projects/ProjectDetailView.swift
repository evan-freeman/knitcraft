import SwiftUI

struct ProjectDetailView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let projectID: UUID

    @State private var showingFocusCounter = false
    @State private var showingEditProject = false
    @State private var showingAddStep = false
    @State private var showingCounterSettings = false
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
                SpecItem(label: "Est. Time", value: String(format: "%.0f hrs", project.estimatedHours))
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
        VStack(spacing: 14) {
            HStack {
                Label("Row & Repeat Counter", systemImage: "number.circle.fill")
                    .font(KnitTheme.sectionHeader)
                Spacer()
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

            HStack(spacing: 16) {
                // Row Counter
                VStack(spacing: 8) {
                    Text("ROW")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    Text("\(project.counter.currentRow)")
                        .font(KnitTheme.compactCounterDigits)
                    Text("of \(project.counter.targetRows)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        Button {
                            store.incrementRow(for: project.id, by: -1)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityLabel("Decrease Row")

                        Button {
                            store.incrementRow(for: project.id, by: 1)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundStyle(KnitTheme.accent)
                        }
                        .accessibilityLabel("Increase Row")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .sensoryFeedback(.impact(flexibility: .soft), trigger: project.counter.currentRow)

                // Repeat Counter
                VStack(spacing: 8) {
                    Text("REPEAT")
                        .font(.caption2.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    Text("\(project.counter.repeatCount)")
                        .font(KnitTheme.compactCounterDigits)
                    Text(project.counter.repeatCycleLength > 0 ? "cycle of \(project.counter.repeatCycleLength)" : "free count")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        Button {
                            store.incrementRepeat(for: project.id, by: -1)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityLabel("Decrease Repeat")

                        Button {
                            store.incrementRepeat(for: project.id, by: 1)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundStyle(KnitTheme.sage)
                        }
                        .accessibilityLabel("Increase Repeat")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .sensoryFeedback(.selection, trigger: project.counter.repeatCount)
            }

            if project.counter.stitchCount > 0 {
                HStack {
                    Image(systemName: "circle.grid.2x2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Active Stitch Count: \(project.counter.stitchCount) sts")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Reset") {
                        store.resetCounters(for: project.id)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(KnitTheme.accent)
                }
            }
        }
        .knitCard()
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

                    if material.category == .yarn, let productID = material.catalogProductID {
                        let owned = store.stashSkeinsAvailable(for: productID)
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
                        Label("Reset Row & Repeat Counters to 0", systemImage: "arrow.counterclockwise")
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
            try? await Task.sleep(for: .seconds(2.4))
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
