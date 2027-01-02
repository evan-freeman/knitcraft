import SwiftUI

struct StitchChartView: View {
    let chart: StitchChart
    let currentRow: Int
    let onAdjustRow: (Int) -> Void

    private var activeState: ChartActiveRowState {
        CounterEngine.chartState(for: chart, projectRow: currentRow)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Label(chart.title, systemImage: "square.grid.3x3.fill")
                        .font(KnitTheme.sectionHeader)
                    Text(chart.mode == .inTheRound ? "Worked in the round • always RS" : "Worked flat • RS odd / WS even")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if activeState.isActive {
                    Text("Rpt \(activeState.repeatNumber) • Row \(activeState.activeRowNumber)/\(chart.rowCount)")
                        .font(.caption2.weight(.bold).monospacedDigit())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(KnitTheme.accent.opacity(0.14), in: Capsule())
                        .foregroundStyle(KnitTheme.accent)
                } else {
                    Text("Starts row \(chart.startRow)")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(KnitTheme.slate.opacity(0.14), in: Capsule())
                        .foregroundStyle(KnitTheme.slate)
                }
            }

            // Direction banner
            HStack(spacing: 8) {
                Text(activeState.arrowSymbol)
                    .font(.subheadline.weight(.bold))
                Text(activeState.isActive ? "Active: Row \(activeState.activeRowNumber) — \(activeState.directionLabel)" : "Row \(currentRow) is before chart start (row \(chart.startRow))")
                    .font(.caption.weight(.semibold))
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                (activeState.isActive ? (activeState.isRightSide ? KnitTheme.accent : KnitTheme.slate) : KnitTheme.slate).opacity(0.12),
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .foregroundStyle(activeState.isActive ? (activeState.isRightSide ? KnitTheme.accent : KnitTheme.slate) : .secondary)

            // Bottom-up grid rendered top-to-bottom (Row N at top, Row 1 at bottom)
            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 2) {
                    ForEach(Array(chart.rows.indices.reversed()), id: \.self) { rowIndex in
                        let rowNumber = rowIndex + 1
                        let isCurrent = activeState.isActive && activeState.activeRowIndex == rowIndex
                        let isCompleted = activeState.isActive && rowIndex < activeState.activeRowIndex
                        let isRS = chart.mode == .inTheRound ? true : (rowNumber % 2 == 1)

                        HStack(spacing: 2) {
                            Text("\(rowNumber)")
                                .font(.caption2.weight(isCurrent ? .bold : .medium).monospacedDigit())
                                .foregroundStyle(isCurrent ? KnitTheme.accent : .secondary)
                                .frame(width: 22, alignment: .trailing)

                            ForEach(Array(chart.rows[rowIndex].enumerated()), id: \.offset) { _, code in
                                let entry = chart.legendEntry(for: code)
                                ZStack {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .fill(Color(hex: entry?.hex ?? "DDD4C8"))
                                    if let symbol = entry?.symbol, !symbol.isEmpty {
                                        Text(symbol)
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(entry?.isLightText == true ? Color.white : Color.primary)
                                    }
                                }
                                .frame(width: 22, height: 22)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .stroke(isCurrent ? KnitTheme.accent : Color.black.opacity(0.10), lineWidth: isCurrent ? 1.5 : 0.5)
                                )
                            }

                            Text(isCurrent ? activeState.arrowSymbol : (isRS ? "RS" : "WS"))
                                .font(.system(size: isCurrent ? 12 : 9, weight: .bold))
                                .foregroundStyle(isCurrent ? KnitTheme.accent : .secondary)
                                .frame(width: 22, alignment: .leading)
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, isCurrent ? 2 : 0)
                        .opacity(isCurrent ? 1.0 : (isCompleted ? 0.52 : 0.85))
                        .background(
                            isCurrent ? KnitTheme.accent.opacity(0.14) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                        )
                    }
                }
            }

            // Legend
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(chart.legend) { item in
                        HStack(spacing: 5) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(Color(hex: item.hex))
                                if !item.symbol.isEmpty {
                                    Text(item.symbol)
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(item.isLightText ? Color.white : Color.primary)
                                }
                            }
                            .frame(width: 16, height: 16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .stroke(Color.black.opacity(0.18), lineWidth: 0.5)
                            )
                            Text(item.label)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // Quick controls
            HStack(spacing: 10) {
                Button {
                    onAdjustRow(-1)
                } label: {
                    Label("-1 Row", systemImage: "minus")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
                .disabled(currentRow <= 0)

                Button {
                    onAdjustRow(1)
                } label: {
                    Label("+1 Row", systemImage: "plus")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .tint(KnitTheme.accent)
            }
        }
        .knitCard()
    }
}

struct ActiveChartRowStrip: View {
    let chart: StitchChart
    let currentRow: Int

    private var activeState: ChartActiveRowState {
        CounterEngine.chartState(for: chart, projectRow: currentRow)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(activeState.isActive ? "CHART ROW \(activeState.activeRowNumber)/\(chart.rowCount) • \(activeState.arrowSymbol) \(activeState.isRightSide ? "RS" : "WS")" : "CHART STARTS ROW \(chart.startRow)")
                    .font(.caption2.weight(.bold))
                    .tracking(0.6)
                    .foregroundStyle(activeState.isActive ? (activeState.isRightSide ? KnitTheme.accent : KnitTheme.slate) : .secondary)
                Spacer()
                if activeState.isActive {
                    Text("Rpt \(activeState.repeatNumber)")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 3) {
                    let row = chart.rows[activeState.activeRowIndex]
                    ForEach(Array(row.enumerated()), id: \.offset) { _, code in
                        let entry = chart.legendEntry(for: code)
                        ZStack {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color(hex: entry?.hex ?? "DDD4C8"))
                            if let symbol = entry?.symbol, !symbol.isEmpty {
                                Text(symbol)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(entry?.isLightText == true ? Color.white : Color.primary)
                            }
                        }
                        .frame(width: 24, height: 24)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(Color.black.opacity(0.16), lineWidth: 0.75)
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .knitCard(padding: 10, cornerRadius: 12)
    }
}
