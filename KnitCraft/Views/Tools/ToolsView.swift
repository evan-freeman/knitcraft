import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct KnitCraftBackupDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.json]

    var text: String

    init(text: String = "") {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let content = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        text = content
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

struct ToolsView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var selectedTool: KnittingToolTab = .counter
    @State private var showingResetAlert = false

    // Backup export / import state
    @State private var isExporting = false
    @State private var exportDocument = KnitCraftBackupDocument()
    @State private var isImporting = false
    @State private var showingPasteSheet = false
    @State private var pasteBuffer = ""
    @State private var backupMessage: String?
    @State private var backupIsError = false

    // Gauge calculator state
    @State private var unit: MeasurementUnit = .inches
    @State private var swatchStitches = "18"
    @State private var swatchRows = "24"
    @State private var swatchSize = "4"
    @State private var targetWidth = "20"
    @State private var targetLength = "60"
    @State private var stitchMultiple = 2

    // Yardage calculator state
    @State private var projectType: ProjectTypeEstimate = .beanie
    @State private var yarnWeight: YarnWeight = .worsted
    @State private var garmentSize: GarmentSize = .medium
    @State private var yardsPerSkeinText = "218"
    @State private var includeBuffer = true

    // Substitution calculator state
    @State private var origSkeins = 4.0
    @State private var origYardsText = "218"
    @State private var subYardsText = "190"
    @State private var origWeight: YarnWeight = .worsted
    @State private var subWeight: YarnWeight = .worsted

    // Converter state
    @State private var sliderMM: Double = 5.0

    enum KnittingToolTab: String, CaseIterable, Identifiable {
        case counter = "Counter"
        case gauge = "Gauge"
        case yardage = "Yardage"
        case chart = "Needles"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Tool", selection: $selectedTool) {
                        ForEach(KnittingToolTab.allCases) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch selectedTool {
                    case .counter:
                        quickCounterCard
                    case .gauge:
                        gaugeCalculatorCard
                    case .yardage:
                        yardageEstimatorCard
                        substitutionCard
                    case .chart:
                        needleConverterCard
                        cycWeightChartCard
                    }

                    backupAndDataCard
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(KnitTheme.pageBackground)
            .navigationTitle("Tools")
            .alert("Reset to Demo Data?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetToDemoData()
                    setBackupStatus("Restored starter demo data.", isError: false)
                }
            } message: {
                Text("This restores the 4 sample projects, starter yarn stash, needles, shopping list, and quick counter.")
            }
            .fileExporter(
                isPresented: $isExporting,
                document: exportDocument,
                contentType: .json,
                defaultFilename: "knitcraft-backup.json"
            ) { result in
                switch result {
                case .success:
                    setBackupStatus("Backup JSON exported successfully.", isError: false)
                case .failure(let error):
                    setBackupStatus("Export failed: \(error.localizedDescription)", isError: true)
                }
            }
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.json]
            ) { result in
                switch result {
                case .success(let url):
                    let accessed = url.startAccessingSecurityScopedResource()
                    defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                    do {
                        let json = try String(contentsOf: url, encoding: .utf8)
                        try store.importSnapshotJSON(json)
                        setBackupStatus("Backup imported! Your projects & stash are synced.", isError: false)
                    } catch {
                        setBackupStatus("Import failed: \(error.localizedDescription)", isError: true)
                    }
                case .failure(let error):
                    setBackupStatus("Import canceled: \(error.localizedDescription)", isError: true)
                }
            }
            .sheet(isPresented: $showingPasteSheet) {
                copyPasteBackupSheet
            }
        }
    }

    // MARK: - 1. Standalone Quick Counter

    private var quickCounterCard: some View {
        let qc = store.quickCounter
        return VStack(spacing: 14) {
            HStack {
                Label("Quick Swatch Counter", systemImage: "plus.circle.fill")
                    .font(KnitTheme.sectionHeader)
                Spacer()
                if store.canUndoQuickCounter {
                    Button {
                        store.undoQuickCounter()
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(KnitTheme.slate.opacity(0.14), in: Capsule())
                            .foregroundStyle(KnitTheme.slate)
                    }
                }
                Button("Reset") {
                    store.resetQuickCounter()
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.red)
            }

            VStack(spacing: 4) {
                Text("SWATCH / SCRATCH ROW")
                    .font(.caption2.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(.secondary)
                Text("\(qc.currentRow)")
                    .font(.system(size: 68, weight: .bold, design: .rounded).monospacedDigit())
                Text("of \(qc.targetRows) target rows")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ProgressView(value: qc.rowProgress)
                    .tint(KnitTheme.accent)
                    .padding(.top, 4)
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: qc.currentRow)

            Button {
                store.incrementQuickCounter(by: 1)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.bold))
                    Text("Next Row")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 82)
                .background(KnitTheme.accent, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                Button {
                    store.incrementQuickCounter(by: -1)
                } label: {
                    Label("-1 Row", systemImage: "minus.circle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .disabled(qc.currentRow <= 0)

                Button {
                    store.incrementQuickRepeat(by: 1)
                } label: {
                    VStack(spacing: 1) {
                        Text("Repeat: \(qc.repeatCount)")
                            .font(.subheadline.weight(.semibold).monospacedDigit())
                        Text(qc.repeatCycleLength > 0 ? "cycle of \(qc.repeatCycleLength)" : "free count")
                            .font(.caption2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                }
                .buttonStyle(.bordered)
                .tint(KnitTheme.sage)
            }

            Text("Independent of projects — ideal for gauge swatches, sleeves, or quick repeats.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .knitCard()
    }

    // MARK: - 2. Gauge Calculator

    private var gaugeResult: GaugeCalculationResult {
        KnittingCalculators.calculateGauge(
            stitchesPerSwatch: Double(swatchStitches) ?? 0,
            rowsPerSwatch: Double(swatchRows) ?? 0,
            swatchSize: Double(swatchSize) ?? 0,
            targetWidth: Double(targetWidth) ?? 0,
            targetLength: Double(targetLength) ?? 0,
            stitchMultiple: stitchMultiple
        )
    }

    private var gaugeCalculatorCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Gauge & Cast-On Calculator", systemImage: "ruler")
                    .font(KnitTheme.sectionHeader)
                Spacer()
                Picker("Unit", selection: $unit) {
                    ForEach(MeasurementUnit.allCases) { u in
                        Text(u.shortLabel).tag(u)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 96)
                .onChange(of: unit) { _, newUnit in
                    swatchSize = String(format: "%.0f", newUnit.defaultSwatchSize)
                }
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                LabeledNumberField(title: "Stitches in Swatch", text: $swatchStitches)
                LabeledNumberField(title: "Rows in Swatch", text: $swatchRows)
                LabeledNumberField(title: "Swatch Size (\(unit.shortLabel))", text: $swatchSize)
                LabeledNumberField(title: "Target Width (\(unit.shortLabel))", text: $targetWidth)
                LabeledNumberField(title: "Target Length (\(unit.shortLabel))", text: $targetLength)
                VStack(alignment: .leading, spacing: 4) {
                    Text("STITCH MULTIPLE")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                    Stepper("× \(stitchMultiple)", value: $stitchMultiple, in: 1...16)
                        .font(.subheadline.weight(.semibold))
                        .padding(8)
                        .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 10))
                }
            }

            Divider()

            HStack(spacing: 12) {
                ResultMetricTile(
                    label: "Cast On",
                    value: "\(gaugeResult.recommendedCastOn) sts",
                    subtitle: String(format: "exact %.1f sts", gaugeResult.exactStitches),
                    tint: KnitTheme.accent
                )
                ResultMetricTile(
                    label: "Total Rows",
                    value: "\(gaugeResult.recommendedRows) rows",
                    subtitle: String(format: "%.2f sts / %@", gaugeResult.stitchesPerUnit, unit.shortLabel),
                    tint: KnitTheme.sage
                )
            }
        }
        .knitCard()
    }

    // MARK: - 3. Yardage & Substitution

    private var yardageResult: YardageEstimateResult {
        KnittingCalculators.estimateYardage(
            projectType: projectType,
            weight: yarnWeight,
            size: garmentSize,
            yardsPerSkein: Int(yardsPerSkeinText) ?? yarnWeight.defaultYardsPer100g,
            includeTenPercentBuffer: includeBuffer
        )
    }

    private var yardageEstimatorCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Yardage & Skein Estimator", systemImage: "chart.bar.fill")
                .font(KnitTheme.sectionHeader)

            VStack(spacing: 10) {
                HStack {
                    Text("Project")
                        .font(.subheadline)
                    Spacer()
                    Picker("Project Type", selection: $projectType) {
                        ForEach(ProjectTypeEstimate.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }
                HStack {
                    Text("Size")
                        .font(.subheadline)
                    Spacer()
                    Picker("Size", selection: $garmentSize) {
                        ForEach(GarmentSize.allCases) { size in
                            Text(size.displayName).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 220)
                }
                HStack {
                    Text("Yarn Weight")
                        .font(.subheadline)
                    Spacer()
                    Picker("Weight", selection: $yarnWeight) {
                        ForEach(YarnWeight.allCases) { weight in
                            Text(weight.badgeLabel).tag(weight)
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                LabeledNumberField(title: "Yards per Skein", text: $yardsPerSkeinText)
                Menu {
                    ForEach(store.yarnPresets) { preset in
                        Button("\(preset.name) (\(preset.yardagePerSkein) yds)") {
                            yarnWeight = preset.yarnWeight
                            yardsPerSkeinText = "\(preset.yardagePerSkein)"
                        }
                    }
                } label: {
                    Label("Preset", systemImage: "sparkles")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(KnitTheme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                }
            }

            Toggle("Include 10% safety buffer (swatch & tails)", isOn: $includeBuffer)
                .font(.subheadline)

            Divider()

            HStack(spacing: 12) {
                ResultMetricTile(
                    label: "Buy Skeins",
                    value: "\(yardageResult.skeinsNeeded) skein\(yardageResult.skeinsNeeded == 1 ? "" : "s")",
                    subtitle: includeBuffer ? "with 10% buffer" : "exact estimate",
                    tint: KnitTheme.accent
                )
                ResultMetricTile(
                    label: "Est. Length",
                    value: "\(yardageResult.estimatedYards) yds",
                    subtitle: "≈ \(yardageResult.estimatedMeters) m",
                    tint: KnitTheme.sage
                )
            }
        }
        .knitCard()
    }

    private var substitutionResult: YarnSubstitutionResult {
        KnittingCalculators.calculateSubstitution(
            originalSkeins: origSkeins,
            originalYardsPerSkein: Int(origYardsText) ?? 0,
            substituteYardsPerSkein: Int(subYardsText) ?? 0,
            originalWeight: origWeight,
            substituteWeight: subWeight
        )
    }

    private var substitutionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Yarn Substitution Calculator", systemImage: "arrow.left.arrow.right")
                .font(KnitTheme.sectionHeader)

            VStack(alignment: .leading, spacing: 10) {
                Text("ORIGINAL PATTERN YARN")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                Stepper(value: $origSkeins, in: 0.5...40, step: 0.5) {
                    Text("Pattern Skeins: \(String(format: "%.1f", origSkeins))")
                        .font(.subheadline)
                }
                HStack(spacing: 10) {
                    LabeledNumberField(title: "Orig. Yds / Skein", text: $origYardsText)
                    Picker("Original Weight", selection: $origWeight) {
                        ForEach(YarnWeight.allCases) { w in
                            Text(w.displayName).tag(w)
                        }
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("SUBSTITUTE YARN")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    LabeledNumberField(title: "Sub. Yds / Skein", text: $subYardsText)
                    Picker("Substitute Weight", selection: $subWeight) {
                        ForEach(YarnWeight.allCases) { w in
                            Text(w.displayName).tag(w)
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                ResultMetricTile(
                    label: "Substitute Needed",
                    value: "\(substitutionResult.substituteSkeinsNeeded) skein\(substitutionResult.substituteSkeinsNeeded == 1 ? "" : "s")",
                    subtitle: "\(substitutionResult.totalYardsNeeded) yds required",
                    tint: KnitTheme.accent
                )
                ResultMetricTile(
                    label: "Leftover",
                    value: "\(substitutionResult.leftoverYards) yds",
                    subtitle: "spare for swatches",
                    tint: KnitTheme.plum
                )
            }

            if let warning = substitutionResult.weightMismatchWarning {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(KnitTheme.ochre)
                    Text(warning)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(10)
                .background(KnitTheme.ochre.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .knitCard()
    }

    // MARK: - 4. Needle Converter & CYC Chart

    private var activeNeedle: NeedleSizeEntry {
        KnittingCalculators.closestNeedle(forMM: sliderMM)
    }

    private var needleConverterCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Needle Size Converter", systemImage: "arrow.triangle.2.circlepath")
                .font(KnitTheme.sectionHeader)

            HStack(spacing: 10) {
                ResultMetricTile(label: "US Size", value: activeNeedle.us, subtitle: "North America", tint: KnitTheme.accent)
                ResultMetricTile(label: "Metric", value: activeNeedle.formattedMM, subtitle: "Standard mm", tint: KnitTheme.sage)
                ResultMetricTile(label: "UK Size", value: activeNeedle.uk, subtitle: "Classic UK", tint: KnitTheme.slate)
            }

            Slider(value: $sliderMM, in: 2.0...15.0, step: 0.25)
                .tint(KnitTheme.accent)
            HStack {
                Text("2.0 mm (US 0)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("15.0 mm (US 19)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .knitCard()
    }

    private var cycWeightChartCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("CYC Yarn Weight Chart (0–7)", systemImage: "list.bullet.rectangle")
                .font(KnitTheme.sectionHeader)

            ForEach(YarnWeight.allCases) { weight in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(weight.badgeLabel)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(KnitTheme.accent)
                        Spacer()
                        Text("\(weight.needleRangeUS) • \(weight.needleRangeMM)")
                            .font(.caption.weight(.semibold))
                    }
                    Text("Gauge: \(weight.gaugeRangePer4Inches) / 4 in — \(weight.typicalUses)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
                if weight != .jumbo {
                    Divider()
                }
            }
        }
        .knitCard()
    }

    // MARK: - Portable JSON Backup

    private var backupAndDataCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Portable Backup (iOS ↔ Web)", systemImage: "arrow.up.arrow.down.circle.fill")
                .font(KnitTheme.sectionHeader)
            Text("Export your projects, linked counters, stash, needles, and quick counter as schema v2 JSON — open it directly in the GitHub Pages preview or another iPhone.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button {
                    do {
                        let json = try store.exportSnapshotJSON()
                        exportDocument = KnitCraftBackupDocument(text: json)
                        isExporting = true
                    } catch {
                        setBackupStatus("Could not build backup: \(error.localizedDescription)", isError: true)
                    }
                } label: {
                    Label("Export JSON", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.borderedProminent)
                .tint(KnitTheme.sage)

                Button {
                    isImporting = true
                } label: {
                    Label("Import JSON", systemImage: "square.and.arrow.down")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.bordered)
            }

            HStack {
                Button("Copy / Paste JSON") {
                    pasteBuffer = (try? store.exportSnapshotJSON()) ?? ""
                    showingPasteSheet = true
                }
                .font(.caption.weight(.semibold))
                Spacer()
                Button(role: .destructive) {
                    showingResetAlert = true
                } label: {
                    Label("Reset Demo Data", systemImage: "arrow.counterclockwise")
                        .font(.caption.weight(.semibold))
                }
            }

            if let backupMessage {
                Text(backupMessage)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(backupIsError ? Color.red : KnitTheme.sage)
            }
        }
        .knitCard()
    }

    private var copyPasteBackupSheet: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("Copy this JSON to move your data to the web preview, or paste JSON exported from GitHub Pages below.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TextEditor(text: $pasteBuffer)
                    .font(.system(.caption, design: .monospaced))
                    .padding(6)
                    .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 10))
                HStack(spacing: 12) {
                    Button("Copy All") {
                        UIPasteboard.general.string = pasteBuffer
                        setBackupStatus("Copied backup JSON to clipboard.", isError: false)
                        showingPasteSheet = false
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)

                    Button("Import Pasted") {
                        do {
                            try store.importSnapshotJSON(pasteBuffer)
                            setBackupStatus("Imported pasted JSON backup.", isError: false)
                            showingPasteSheet = false
                        } catch {
                            setBackupStatus("Invalid backup JSON: \(error.localizedDescription)", isError: true)
                            showingPasteSheet = false
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(KnitTheme.accent)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
            .navigationTitle("Backup JSON")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { showingPasteSheet = false }
                }
            }
        }
    }

    private func setBackupStatus(_ message: String, isError: Bool) {
        backupMessage = message
        backupIsError = isError
    }
}

private struct LabeledNumberField: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
            TextField("0", text: $text)
                .keyboardType(.decimalPad)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .padding(9)
                .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}

private struct ResultMetricTile: View {
    let label: String
    let value: String
    let subtitle: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.headline, design: .rounded).weight(.bold).monospacedDigit())
                .foregroundStyle(tint)
                .minimumScaleFactor(0.8)
                .lineLimit(1)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
    }
}
