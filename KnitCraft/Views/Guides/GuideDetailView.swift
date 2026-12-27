import SwiftUI

struct GuideDetailView: View {
    @Environment(KnitCraftStore.self) private var store
    let guideID: UUID

    @State private var viewMode: GuideViewMode = .guided
    @State private var currentStepIndex = 0

    enum GuideViewMode: String, CaseIterable, Identifiable {
        case guided = "Step-by-Step Cards"
        case checklist = "Full Checklist"
        var id: String { rawValue }
    }

    private var guide: KnittingGuide? {
        store.guide(by: guideID)
    }

    var body: some View {
        Group {
            if let guide {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        headerCard(guide)

                        Picker("View Mode", selection: $viewMode) {
                            ForEach(GuideViewMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)

                        if viewMode == .guided {
                            guidedStepCard(guide)
                        } else {
                            fullChecklistCard(guide)
                        }

                        materialsCard(guide)
                        mistakesCard(guide)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(KnitTheme.pageBackground)
                .navigationTitle(guide.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Reset") {
                            store.resetGuideProgress(for: guide)
                            currentStepIndex = 0
                        }
                        .font(.subheadline)
                    }
                }
            } else {
                ContentUnavailableView("Guide Not Found", systemImage: "book.pages")
            }
        }
    }

    private func headerCard(_ guide: KnittingGuide) -> some View {
        let progress = store.guideProgress(for: guide)
        return VStack(alignment: .leading, spacing: 10) {
            StitchTexturePreview(style: guide.visualStyle, accentHex: guide.accentHex, height: 112)
            Text(guide.title)
                .font(KnitTheme.editorialTitle)
            Text(guide.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                MetaTag(icon: "chart.bar", text: guide.skillLevel.displayName)
                MetaTag(icon: "clock", text: "\(guide.estimatedMinutes) min")
                MetaTag(icon: "list.number", text: "\(guide.steps.count) steps")
            }
            VStack(alignment: .leading, spacing: 4) {
                ProgressView(value: progress)
                    .tint(Color(hex: guide.accentHex))
                Text("\(Int((progress * 100).rounded()))% complete")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .knitCard()
    }

    private func guidedStepCard(_ guide: KnittingGuide) -> some View {
        let safeIndex = min(max(0, currentStepIndex), max(0, guide.steps.count - 1))
        let step = guide.steps[safeIndex]
        let isDone = store.completedGuideStepIDs.contains(step.id)

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("STEP \(step.stepNumber) OF \(guide.steps.count)")
                    .font(.caption.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(Color(hex: guide.accentHex))
                Spacer()
                HStack(spacing: 6) {
                    ForEach(0..<guide.steps.count, id: \.self) { idx in
                        let stepCompleted = store.completedGuideStepIDs.contains(guide.steps[idx].id)
                        Circle()
                            .fill(idx == safeIndex ? Color(hex: guide.accentHex) : (stepCompleted ? KnitTheme.sage : Color.secondary.opacity(0.3)))
                            .frame(width: idx == safeIndex ? 10 : 7, height: idx == safeIndex ? 10 : 7)
                    }
                }
            }

            Text(step.title)
                .font(.title3.weight(.semibold))

            Text(step.instruction)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            if let tip = step.tip {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(KnitTheme.ochre)
                    Text(tip)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(KnitTheme.ochre.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            Button {
                store.toggleGuideStep(stepID: step.id)
            } label: {
                Label(
                    isDone ? "Completed — Tap to Uncheck" : "Mark Step Done",
                    systemImage: isDone ? "checkmark.circle.fill" : "circle"
                )
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(isDone ? KnitTheme.sage : Color(hex: guide.accentHex))

            HStack {
                Button {
                    currentStepIndex = max(0, safeIndex - 1)
                } label: {
                    Label("Previous", systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
                .disabled(safeIndex == 0)

                Spacer()

                Button {
                    currentStepIndex = min(guide.steps.count - 1, safeIndex + 1)
                } label: {
                    Label("Next Step", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.bordered)
                .disabled(safeIndex >= guide.steps.count - 1)
            }
        }
        .knitCard(padding: 16, cornerRadius: 18)
    }

    private func fullChecklistCard(_ guide: KnittingGuide) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(guide.steps) { step in
                let isDone = store.completedGuideStepIDs.contains(step.id)
                HStack(alignment: .top, spacing: 10) {
                    Button {
                        store.toggleGuideStep(stepID: step.id)
                    } label: {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(isDone ? KnitTheme.sage : Color.secondary)
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(step.stepNumber). \(step.title)")
                            .font(.subheadline.weight(.semibold))
                            .strikethrough(isDone, color: .secondary)
                        Text(step.instruction)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        if let tip = step.tip {
                            Text("Tip: \(tip)")
                                .font(.caption)
                                .foregroundStyle(KnitTheme.ochre)
                        }
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(KnitTheme.pageBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .knitCard()
    }

    private func materialsCard(_ guide: KnittingGuide) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Materials Needed", systemImage: "shippingbox")
                .font(KnitTheme.sectionHeader)
            ForEach(guide.materialsNeeded, id: \.self) { item in
                HStack(spacing: 8) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 5))
                        .foregroundStyle(KnitTheme.accent)
                    Text(item)
                        .font(.subheadline)
                }
            }
        }
        .knitCard()
    }

    private func mistakesCard(_ guide: KnittingGuide) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Common Mistakes to Avoid", systemImage: "exclamationmark.triangle")
                .font(KnitTheme.sectionHeader)
            ForEach(guide.commonMistakes, id: \.self) { mistake in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(KnitTheme.accent)
                        .padding(.top, 3)
                    Text(mistake)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .knitCard()
    }
}
