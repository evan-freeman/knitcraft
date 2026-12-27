import SwiftUI

struct ToolsView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var selectedTool: KnittingToolTab = .gauge
    @State private var showingResetAlert = false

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
        case gauge = "Gauge"
        case yardage = "Yardage"
        case sub = "Sub Yarn"
        case chart = "Needles"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Calculator", selection: $selectedTool) {
                        ForEach(KnittingToolTab.allCases) { tab in
                            Text(tab.rawValue).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch selectedTool {
                    case .gauge:
                        gaugeCalculatorCard
                    case .yardage:
                        yardageEstimatorCard
                    case .sub:
                        substitutionCard
                    case .chart:
                        needleConverterCard
                        cycWeightChartCard
                    }

                    resetDemoFooter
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
                }
            } message: {
                Text("This restores the original 6 sample projects, starter yarn stash, needles, and shopping list.")
            }
        }
    }

    // MARK: - 1. Gauge Calculator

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

    // MARK: - 2. Yardage & Skein Estimator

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
                    ForEach(store.catalog.filter { $0.category == .yarn }) { product in
                        Button("\(product.name) (\(product.yardagePerSkein ?? 200) yds)") {
                            if let w = product.yarnWeight {
                                yarnWeight = w
                            }
                            yardsPerSkeinText = "\(product.yardagePerSkein ?? 200)"
                        }
                    }
                } label: {
                    Label("Pick Yarn", systemImage: "bag")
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

    // MARK: - 3. Yarn Substitution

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

    private var resetDemoFooter: some View {
        Button(role: .destructive) {
            showingResetAlert = true
        } label: {
            Label("Restore Starter Demo Data", systemImage: "arrow.counterclockwise")
                .font(.caption.weight(.semibold))
        }
        .padding(.top, 8)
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
