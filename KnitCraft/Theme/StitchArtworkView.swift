import SwiftUI

struct YarnSwatchBadge: View {
    let hex: String
    var size: CGFloat = 32
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: hex).opacity(0.82),
                            Color(hex: hex)
                        ],
                        center: .topLeading,
                        startRadius: size * 0.08,
                        endRadius: size * 0.65
                    )
                )
            Canvas { context, canvasSize in
                let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
                let radius = min(canvasSize.width, canvasSize.height) / 2
                let strandColor = Color.white.opacity(0.24)
                let shadowColor = Color.black.opacity(0.14)

                for index in 0..<4 {
                    let offset = CGFloat(index) * radius * 0.24 - radius * 0.32
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: center.y + offset))
                    path.addQuadCurve(
                        to: CGPoint(x: canvasSize.width, y: center.y + offset * 0.4),
                        control: CGPoint(x: center.x, y: center.y + offset - radius * 0.22)
                    )
                    context.stroke(path, with: .color(index.isMultiple(of: 2) ? strandColor : shadowColor), lineWidth: max(1, size * 0.035))
                }

                for index in 0..<3 {
                    let xOffset = CGFloat(index) * radius * 0.30 - radius * 0.25
                    var path = Path()
                    path.move(to: CGPoint(x: center.x + xOffset, y: 0))
                    path.addQuadCurve(
                        to: CGPoint(x: center.x + xOffset * 0.2, y: canvasSize.height),
                        control: CGPoint(x: center.x + xOffset + radius * 0.26, y: center.y)
                    )
                    context.stroke(path, with: .color(shadowColor.opacity(0.75)), lineWidth: max(1, size * 0.03))
                }
            }
            .clipShape(Circle())

            Circle()
                .strokeBorder(Color.black.opacity(0.08), lineWidth: 1)

            if isSelected {
                Circle()
                    .strokeBorder(KnitTheme.accent, lineWidth: 2.5)
                    .padding(-3.5)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Yarn color swatch")
    }
}

struct YarnSkeinBanner: View {
    let colorways: [YarnColorway]
    let selectedIndex: Int
    let title: String

    private var activeColorway: YarnColorway? {
        guard colorways.indices.contains(selectedIndex) else { return colorways.first }
        return colorways[selectedIndex]
    }

    var body: some View {
        let baseHex = activeColorway?.hex ?? "B85D43"
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: baseHex).opacity(0.95),
                            Color(hex: baseHex).opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Canvas { context, size in
                let strandSpacing: CGFloat = 14
                var x: CGFloat = -size.height
                while x < size.width + size.height {
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: size.height))
                    path.addCurve(
                        to: CGPoint(x: x + size.height * 0.85, y: 0),
                        control1: CGPoint(x: x + size.height * 0.25, y: size.height * 0.65),
                        control2: CGPoint(x: x + size.height * 0.55, y: size.height * 0.28)
                    )
                    context.stroke(path, with: .color(.white.opacity(0.14)), lineWidth: 3.5)
                    context.stroke(path, with: .color(.black.opacity(0.08)), lineWidth: 1.0)
                    x += strandSpacing
                }

                // Subtle woven paper band across the skein
                let bandRect = CGRect(
                    x: size.width * 0.58,
                    y: 0,
                    width: size.width * 0.24,
                    height: size.height
                )
                context.fill(Path(bandRect), with: .color(Color.white.opacity(0.18)))
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                if let activeColorway {
                    Text(activeColorway.name.uppercased())
                        .font(.caption.weight(.bold))
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.24), in: Capsule())
                }
                Text(title)
                    .font(.system(.title2, design: .serif).weight(.bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.22), radius: 2, y: 1)
            }
            .padding(18)
        }
        .frame(height: 170)
    }
}

struct StitchTexturePreview: View {
    let style: StitchVisualStyle
    var accentHex: String = "B85D43"
    var height: CGFloat = 86

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(hex: accentHex).opacity(0.14))

            Canvas { context, size in
                let primary = Color(hex: accentHex).opacity(0.82)
                let secondary = Color(hex: accentHex).opacity(0.36)

                switch style {
                case .garter:
                    let rows = max(4, Int(size.height / 14))
                    let rowH = size.height / CGFloat(rows)
                    for row in 0..<rows {
                        let y = CGFloat(row) * rowH + rowH * 0.5
                        let cols = max(5, Int(size.width / 16))
                        let colW = size.width / CGFloat(cols)
                        for col in 0..<cols {
                            let x = CGFloat(col) * colW
                            var bump = Path()
                            bump.move(to: CGPoint(x: x + 2, y: y + (row.isMultiple(of: 2) ? 2 : -2)))
                            bump.addQuadCurve(
                                to: CGPoint(x: x + colW - 2, y: y + (row.isMultiple(of: 2) ? 2 : -2)),
                                control: CGPoint(x: x + colW * 0.5, y: y + (row.isMultiple(of: 2) ? -5 : 5))
                            )
                            context.stroke(bump, with: .color(row.isMultiple(of: 2) ? primary : secondary), lineWidth: 2.2)
                        }
                    }

                case .stockinette:
                    let cols = max(5, Int(size.width / 18))
                    let rows = max(4, Int(size.height / 16))
                    let colW = size.width / CGFloat(cols)
                    let rowH = size.height / CGFloat(rows)
                    for row in 0..<rows {
                        for col in 0..<cols {
                            let cx = CGFloat(col) * colW + colW * 0.5
                            let cy = CGFloat(row) * rowH + rowH * 0.5
                            var vPath = Path()
                            vPath.move(to: CGPoint(x: cx - colW * 0.28, y: cy - rowH * 0.26))
                            vPath.addLine(to: CGPoint(x: cx, y: cy + rowH * 0.30))
                            vPath.addLine(to: CGPoint(x: cx + colW * 0.28, y: cy - rowH * 0.26))
                            context.stroke(vPath, with: .color(primary), style: StrokeStyle(lineWidth: 2.1, lineCap: .round, lineJoin: .round))
                        }
                    }

                case .ribbing:
                    let cols = max(6, Int(size.width / 14))
                    let colW = size.width / CGFloat(cols)
                    for col in 0..<cols {
                        let isKnit = (col / 2).isMultiple(of: 2)
                        let rect = CGRect(x: CGFloat(col) * colW + 1.5, y: 6, width: colW - 3, height: size.height - 12)
                        context.fill(
                            Path(roundedRect: rect, cornerRadius: 4),
                            with: .color(isKnit ? primary : secondary)
                        )
                    }

                case .seed:
                    let cols = max(6, Int(size.width / 16))
                    let rows = max(4, Int(size.height / 15))
                    let colW = size.width / CGFloat(cols)
                    let rowH = size.height / CGFloat(rows)
                    for row in 0..<rows {
                        for col in 0..<cols {
                            let cx = CGFloat(col) * colW + colW * 0.5
                            let cy = CGFloat(row) * rowH + rowH * 0.5
                            if (row + col).isMultiple(of: 2) {
                                let rect = CGRect(x: cx - 3.5, y: cy - 3.5, width: 7, height: 7)
                                context.fill(Path(ellipseIn: rect), with: .color(primary))
                            } else {
                                var v = Path()
                                v.move(to: CGPoint(x: cx - 4, y: cy - 3))
                                v.addLine(to: CGPoint(x: cx, y: cy + 4))
                                v.addLine(to: CGPoint(x: cx + 4, y: cy - 3))
                                context.stroke(v, with: .color(secondary), lineWidth: 2)
                            }
                        }
                    }

                case .basketweave:
                    let blockW = size.width / 4
                    let blockH = size.height / 3
                    for row in 0..<3 {
                        for col in 0..<4 {
                            let rect = CGRect(
                                x: CGFloat(col) * blockW + 2,
                                y: CGFloat(row) * blockH + 2,
                                width: blockW - 4,
                                height: blockH - 4
                            )
                            let filled = (row + col).isMultiple(of: 2)
                            context.fill(
                                Path(roundedRect: rect, cornerRadius: 4),
                                with: .color(filled ? primary : secondary)
                            )
                        }
                    }

                case .cable:
                    let strands = max(2, Int(size.width / 44))
                    let spacing = size.width / CGFloat(strands)
                    for i in 0..<strands {
                        let cx = CGFloat(i) * spacing + spacing * 0.5
                        var s1 = Path()
                        var s2 = Path()
                        s1.move(to: CGPoint(x: cx - 10, y: 0))
                        s2.move(to: CGPoint(x: cx + 10, y: 0))
                        let steps = 4
                        let segH = size.height / CGFloat(steps)
                        for s in 0..<steps {
                            let y0 = CGFloat(s) * segH
                            let y1 = y0 + segH
                            let swap = s.isMultiple(of: 2)
                            s1.addCurve(
                                to: CGPoint(x: cx + (swap ? 10 : -10), y: y1),
                                control1: CGPoint(x: cx - 10, y: y0 + segH * 0.4),
                                control2: CGPoint(x: cx + 10, y: y0 + segH * 0.6)
                            )
                            s2.addCurve(
                                to: CGPoint(x: cx + (swap ? -10 : 10), y: y1),
                                control1: CGPoint(x: cx + 10, y: y0 + segH * 0.4),
                                control2: CGPoint(x: cx - 10, y: y0 + segH * 0.6)
                            )
                        }
                        context.stroke(s2, with: .color(secondary), lineWidth: 5.5)
                        context.stroke(s1, with: .color(primary), lineWidth: 5.5)
                    }

                case .yarnLabel:
                    let rect = CGRect(x: size.width * 0.14, y: size.height * 0.2, width: size.width * 0.72, height: size.height * 0.6)
                    context.fill(Path(roundedRect: rect, cornerRadius: 8), with: .color(secondary))
                    for line in 0..<3 {
                        let y = rect.minY + 12 + CGFloat(line) * 11
                        let bar = CGRect(x: rect.minX + 12, y: y, width: rect.width * (line == 0 ? 0.55 : 0.72), height: 4)
                        context.fill(Path(roundedRect: bar, cornerRadius: 2), with: .color(primary))
                    }

                case .castOn, .bindOff:
                    let y = size.height * 0.52
                    var line = Path()
                    line.move(to: CGPoint(x: 10, y: y))
                    line.addLine(to: CGPoint(x: size.width - 10, y: y))
                    context.stroke(line, with: .color(primary), lineWidth: 3)
                    let loops = max(5, Int(size.width / 18))
                    let step = (size.width - 20) / CGFloat(loops)
                    for idx in 0..<loops {
                        let lx = 10 + CGFloat(idx) * step + step * 0.5
                        let loopRect = CGRect(
                            x: lx - 5,
                            y: style == .castOn ? y - 16 : y - 4,
                            width: 10,
                            height: 20
                        )
                        context.stroke(Path(ellipseIn: loopRect), with: .color(primary), lineWidth: 2)
                    }

                case .shaping:
                    let cx = size.width * 0.5
                    for idx in -3...3 {
                        let x = cx + CGFloat(idx) * 12
                        var line = Path()
                        line.move(to: CGPoint(x: cx + CGFloat(idx) * 4, y: size.height - 10))
                        line.addLine(to: CGPoint(x: x, y: 10))
                        context.stroke(line, with: .color(idx == 0 ? primary : secondary), lineWidth: 2.5)
                    }

                case .round:
                    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                    for r in [12.0, 24.0, 36.0] {
                        let radius = CGFloat(r) * min(size.width, size.height) / 96.0
                        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                        context.stroke(
                            Path(ellipseIn: rect),
                            with: .color(r == 24.0 ? primary : secondary),
                            style: StrokeStyle(lineWidth: 2.4, dash: r == 12.0 ? [4, 3] : [])
                        )
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .frame(height: height)
    }
}
