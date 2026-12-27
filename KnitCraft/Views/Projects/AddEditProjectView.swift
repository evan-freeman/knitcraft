import SwiftUI

struct AddEditProjectView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var editingProject: KnittingProject?
    var preselectedProduct: CatalogProduct?
    var preselectedColorway: YarnColorway?

    @State private var title = ""
    @State private var subtitle = ""
    @State private var status: ProjectStatus = .planned
    @State private var difficulty: SkillLevel = .beginner
    @State private var estimatedHours: Double = 8
    @State private var selectedYarnID: UUID?
    @State private var skeinsNeeded: Int = 2
    @State private var yarnWeight: YarnWeight = .worsted
    @State private var needleSizeUS = "US 8"
    @State private var needleSizeMM = "5.0 mm"
    @State private var gaugeSummary = "18 sts x 24 rows = 4 in"
    @State private var finishedDimensions = "One size"
    @State private var targetRows = 80
    @State private var repeatCycleLength = 4
    @State private var stitchCount = 40
    @State private var notes = ""
    @State private var accentHex = "B85D43"
    @State private var draftSteps: [ProjectStep] = [
        ProjectStep(order: 1, sectionTitle: "Cast On", instruction: "Cast on stitches loosely using the long-tail method.", rowHint: "Setup", abbreviationsUsed: ["CO"]),
        ProjectStep(order: 2, sectionTitle: "Body", instruction: "Work main pattern stitch to desired length.", rowHint: "Rows 1–76", abbreviationsUsed: ["k", "p"]),
        ProjectStep(order: 3, sectionTitle: "Bind Off", instruction: "Bind off loosely in pattern and weave in ends.", rowHint: "Finish", abbreviationsUsed: ["BO"])
    ]
    @State private var newStepTitle = ""
    @State private var newStepText = ""

    private var yarnCatalogProducts: [CatalogProduct] {
        store.catalog.filter { $0.category == .yarn }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Project Overview") {
                    TextField("Project Title", text: $title)
                    TextField("Short Description", text: $subtitle)
                    Picker("Status", selection: $status) {
                        ForEach(ProjectStatus.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(SkillLevel.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    Stepper("Estimated Hours: \(Int(estimatedHours))", value: $estimatedHours, in: 1...200)
                }

                Section("Primary Yarn & Needles") {
                    Picker("Catalog Yarn", selection: $selectedYarnID) {
                        Text("Custom / Unlisted").tag(UUID?.none)
                        ForEach(yarnCatalogProducts) { product in
                            Text(product.name).tag(UUID?.some(product.id))
                        }
                    }
                    Stepper("Skeins Needed: \(skeinsNeeded)", value: $skeinsNeeded, in: 1...40)
                    Picker("Yarn Weight", selection: $yarnWeight) {
                        ForEach(YarnWeight.allCases) { weight in
                            Text(weight.badgeLabel).tag(weight)
                        }
                    }
                    HStack {
                        TextField("US Size", text: $needleSizeUS)
                        Divider()
                        TextField("Metric (mm)", text: $needleSizeMM)
                    }
                    TextField("Gauge Summary", text: $gaugeSummary)
                    TextField("Finished Dimensions", text: $finishedDimensions)
                }

                Section("Row Counter Defaults") {
                    Stepper("Target Rows: \(targetRows)", value: $targetRows, in: 1...2000)
                    Stepper("Repeat Cycle Length: \(repeatCycleLength)", value: $repeatCycleLength, in: 0...100)
                    Stepper("Starting Stitch Count: \(stitchCount)", value: $stitchCount, in: 0...1000)
                }

                Section("Step-by-Step Plan") {
                    ForEach(draftSteps) { step in
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(step.order). \(step.sectionTitle)")
                                .font(.subheadline.weight(.semibold))
                            Text(step.instruction)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indices in
                        draftSteps.remove(atOffsets: indices)
                        for idx in draftSteps.indices {
                            draftSteps[idx].order = idx + 1
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        TextField("New step title", text: $newStepTitle)
                        TextField("Instruction", text: $newStepText)
                        Button("Add Step to List") {
                            let step = ProjectStep(
                                order: draftSteps.count + 1,
                                sectionTitle: newStepTitle.trimmingCharacters(in: .whitespaces),
                                instruction: newStepText.trimmingCharacters(in: .whitespaces)
                            )
                            draftSteps.append(step)
                            newStepTitle = ""
                            newStepText = ""
                        }
                        .disabled(newStepTitle.trimmingCharacters(in: .whitespaces).isEmpty ||
                                  newStepText.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 70)
                }
            }
            .navigationTitle(editingProject == nil ? "New Project" : "Edit Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveProject()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: hydrateFields)
            .onChange(of: selectedYarnID) { _, newID in
                guard editingProject == nil,
                      let newID,
                      let product = store.product(by: newID) else { return }
                if let weight = product.yarnWeight {
                    yarnWeight = weight
                }
                if let us = product.recommendedNeedleUS {
                    needleSizeUS = us.components(separatedBy: "–").first ?? us
                }
                if let mm = product.recommendedNeedleMM {
                    needleSizeMM = mm.components(separatedBy: "–").first.map { "\($0) mm".replacingOccurrences(of: " mm mm", with: " mm") } ?? mm
                }
                accentHex = product.primaryColorHex
            }
        }
    }

    private func hydrateFields() {
        if let project = editingProject {
            title = project.title
            subtitle = project.subtitle
            status = project.status
            difficulty = project.difficulty
            estimatedHours = project.estimatedHours
            yarnWeight = project.yarnWeight
            needleSizeUS = project.needleSizeUS
            needleSizeMM = project.needleSizeMM
            gaugeSummary = project.gaugeSummary
            finishedDimensions = project.finishedDimensions
            targetRows = project.counter.targetRows
            repeatCycleLength = project.counter.repeatCycleLength
            stitchCount = project.counter.stitchCount
            notes = project.notes
            accentHex = project.accentHex
            draftSteps = project.steps.sorted(by: { $0.order < $1.order })
            if let yarnMat = project.materials.first(where: { $0.category == .yarn }) {
                selectedYarnID = yarnMat.catalogProductID
                skeinsNeeded = yarnMat.quantityNeeded
            }
        } else if let product = preselectedProduct {
            selectedYarnID = product.id
            yarnWeight = product.yarnWeight ?? .worsted
            title = "\(product.name) Project"
            subtitle = "Custom knit using \(product.brand) \(product.name)"
            accentHex = preselectedColorway?.hex ?? product.primaryColorHex
            if let us = product.recommendedNeedleUS {
                needleSizeUS = us.components(separatedBy: "–").first ?? us
            }
            if let mm = product.recommendedNeedleMM {
                needleSizeMM = mm
            }
        }
    }

    private func saveProject() {
        var materials: [ProjectMaterialRequirement] = editingProject?.materials ?? []
        if let selectedYarnID, let product = store.product(by: selectedYarnID) {
            let colorway = preselectedColorway ?? product.colorways.first
            let requirement = ProjectMaterialRequirement(
                catalogProductID: product.id,
                name: product.name,
                category: .yarn,
                quantityNeeded: skeinsNeeded,
                unitLabel: skeinsNeeded == 1 ? "skein" : "skeins",
                colorwayName: colorway?.name,
                colorwayHex: colorway?.hex
            )
            if let idx = materials.firstIndex(where: { $0.category == .yarn }) {
                materials[idx] = requirement
            } else {
                materials.insert(requirement, at: 0)
            }
        }

        if var existing = editingProject {
            existing.title = title.trimmingCharacters(in: .whitespaces)
            existing.subtitle = subtitle.trimmingCharacters(in: .whitespaces)
            existing.status = status
            existing.difficulty = difficulty
            existing.estimatedHours = estimatedHours
            existing.yarnWeight = yarnWeight
            existing.needleSizeUS = needleSizeUS
            existing.needleSizeMM = needleSizeMM
            existing.gaugeSummary = gaugeSummary
            existing.finishedDimensions = finishedDimensions
            existing.materials = materials
            existing.steps = draftSteps
            existing.counter.targetRows = max(1, targetRows)
            existing.counter.repeatCycleLength = max(0, repeatCycleLength)
            existing.counter.stitchCount = max(0, stitchCount)
            existing.notes = notes
            existing.accentHex = accentHex
            store.updateProject(existing)
        } else {
            let newProject = KnittingProject(
                title: title.trimmingCharacters(in: .whitespaces),
                subtitle: subtitle.trimmingCharacters(in: .whitespaces).isEmpty ? "Custom knitting project" : subtitle.trimmingCharacters(in: .whitespaces),
                status: status,
                difficulty: difficulty,
                estimatedHours: estimatedHours,
                yarnWeight: yarnWeight,
                needleSizeUS: needleSizeUS,
                needleSizeMM: needleSizeMM,
                gaugeSummary: gaugeSummary,
                finishedDimensions: finishedDimensions,
                materials: materials,
                steps: draftSteps,
                counter: RowCounterState(
                    currentRow: 0,
                    targetRows: max(1, targetRows),
                    repeatCount: 0,
                    repeatCycleLength: max(0, repeatCycleLength),
                    autoWrapRepeat: true,
                    stitchCount: max(0, stitchCount)
                ),
                notes: notes,
                accentHex: accentHex,
                isCustom: true
            )
            store.addProject(newProject)
        }
    }
}
