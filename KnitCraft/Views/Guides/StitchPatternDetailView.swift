import SwiftUI

struct StitchPatternDetailView: View {
    let pattern: StitchPattern

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                StitchTexturePreview(style: pattern.visualStyle, accentHex: pattern.accentHex, height: 150)

                VStack(alignment: .leading, spacing: 8) {
                    Text(pattern.name)
                        .font(KnitTheme.editorialTitle)
                    Text(pattern.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        MetaTag(icon: "chart.bar", text: pattern.skillLevel.displayName)
                        MetaTag(icon: "repeat", text: "\(pattern.rowRepeatCount)-row repeat")
                        if pattern.isReversible {
                            MetaTag(icon: "arrow.left.and.right", text: "Reversible")
                        }
                    }
                }
                .knitCard()

                VStack(alignment: .leading, spacing: 8) {
                    Label("Cast-On Multiple", systemImage: "grid")
                        .font(KnitTheme.sectionHeader)
                    Text(pattern.stitchMultiple)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color(hex: pattern.accentHex))
                }
                .knitCard()

                VStack(alignment: .leading, spacing: 10) {
                    Label("Row-by-Row Instructions", systemImage: "list.number")
                        .font(KnitTheme.sectionHeader)
                    ForEach(Array(pattern.rowInstructions.enumerated()), id: \.offset) { index, line in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(.white)
                                .frame(width: 22, height: 22)
                                .background(Color(hex: pattern.accentHex), in: Circle())
                            Text(line)
                                .font(.subheadline)
                        }
                    }
                }
                .knitCard()

                VStack(alignment: .leading, spacing: 8) {
                    Label("Best For", systemImage: "sparkles")
                        .font(KnitTheme.sectionHeader)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(pattern.bestFor, id: \.self) { use in
                                Text(use)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color(hex: pattern.accentHex).opacity(0.14), in: Capsule())
                                    .foregroundStyle(Color(hex: pattern.accentHex))
                            }
                        }
                    }
                }
                .knitCard()
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(KnitTheme.pageBackground)
        .navigationTitle(pattern.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
