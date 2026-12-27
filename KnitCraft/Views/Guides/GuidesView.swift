import SwiftUI

struct GuidesView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var selectedSection: GuideSection = .tutorials
    @State private var abbreviationSearch = ""

    enum GuideSection: String, CaseIterable, Identifiable {
        case tutorials = "Tutorials"
        case stitches = "Stitches"
        case abbreviations = "Abbreviations"

        var id: String { rawValue }
    }

    private var filteredAbbreviations: [KnittingAbbreviation] {
        let trimmed = abbreviationSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return store.abbreviations }
        return store.abbreviations.filter {
            $0.code.localizedCaseInsensitiveContains(trimmed) ||
            $0.fullName.localizedCaseInsensitiveContains(trimmed) ||
            $0.explanation.localizedCaseInsensitiveContains(trimmed) ||
            $0.category.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private var groupedAbbreviations: [(String, [KnittingAbbreviation])] {
        let grouped = Dictionary(grouping: filteredAbbreviations, by: \.category)
        return grouped.keys.sorted().map { key in
            (key, grouped[key] ?? [])
        }
    }

    private let stitchColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $selectedSection) {
                    ForEach(GuideSection.allCases) { section in
                        Text(section.rawValue).tag(section)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(KnitTheme.pageBackground)

                switch selectedSection {
                case .tutorials:
                    tutorialsList
                case .stitches:
                    stitchLibraryGrid
                case .abbreviations:
                    abbreviationsList
                }
            }
            .background(KnitTheme.pageBackground)
            .navigationTitle("Guides")
        }
    }

    private var tutorialsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(store.guides) { guide in
                    let progress = store.guideProgress(for: guide)
                    NavigationLink {
                        GuideDetailView(guideID: guide.id)
                    } label: {
                        HStack(spacing: 12) {
                            StitchTexturePreview(style: guide.visualStyle, accentHex: guide.accentHex, height: 78)
                                .frame(width: 84)

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(guide.skillLevel.displayName.uppercased())
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background(Color(hex: guide.skillLevel.tintHex).opacity(0.15), in: Capsule())
                                        .foregroundStyle(Color(hex: guide.skillLevel.tintHex))
                                    Spacer()
                                    Text("\(guide.estimatedMinutes) min")
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(.secondary)
                                }

                                Text(guide.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)

                                Text(guide.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)

                                HStack(spacing: 6) {
                                    ProgressView(value: progress)
                                        .tint(Color(hex: guide.accentHex))
                                    Text("\(Int((progress * 100).rounded()))%")
                                        .font(.caption2.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .knitCard(padding: 12, cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    private var stitchLibraryGrid: some View {
        ScrollView {
            LazyVGrid(columns: stitchColumns, spacing: 12) {
                ForEach(store.stitchPatterns) { pattern in
                    NavigationLink {
                        StitchPatternDetailView(pattern: pattern)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            StitchTexturePreview(style: pattern.visualStyle, accentHex: pattern.accentHex, height: 92)

                            Text(pattern.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .lineLimit(1)

                            Text(pattern.stitchMultiple)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)

                            HStack {
                                Text(pattern.skillLevel.displayName)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(Color(hex: pattern.skillLevel.tintHex))
                                Spacer()
                                if pattern.isReversible {
                                    Text("Reversible")
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(KnitTheme.sage)
                                }
                            }
                        }
                        .knitCard(padding: 10, cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    private var abbreviationsList: some View {
        List {
            ForEach(groupedAbbreviations, id: \.0) { category, items in
                Section(category) {
                    ForEach(items) { abbr in
                        HStack(alignment: .top, spacing: 12) {
                            Text(abbr.code)
                                .font(.system(.subheadline, design: .monospaced).weight(.bold))
                                .foregroundStyle(KnitTheme.plum)
                                .frame(width: 62, alignment: .leading)
                                .padding(.vertical, 4)
                                .padding(.horizontal, 6)
                                .background(KnitTheme.plum.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(abbr.fullName)
                                    .font(.subheadline.weight(.semibold))
                                Text(abbr.explanation)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $abbreviationSearch, prompt: "Search abbreviation (e.g., k2tog, ssk)")
    }
}
