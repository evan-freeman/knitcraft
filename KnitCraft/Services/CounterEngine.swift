import Foundation

struct RowAlert: Identifiable, Hashable, Sendable {
    var id: String { "\(row)-\(title)-\(message)" }
    let row: Int
    let title: String
    let message: String
    let isWrapAlert: Bool
}

struct CounterAdvanceResult: Hashable, Sendable {
    let counter: RowCounterState
    let wrapAlerts: [RowAlert]
    let activeReminders: [RowAlert]
}

struct ChartActiveRowState: Hashable, Sendable {
    let isActive: Bool
    let activeRowIndex: Int
    let activeRowNumber: Int
    let repeatNumber: Int
    let isRightSide: Bool
    let directionLabel: String
    let arrowSymbol: String
}

enum CounterEngine {
    static func advanceMainRow(_ initial: RowCounterState, by delta: Int) -> CounterAdvanceResult {
        var counter = initial
        let oldRow = counter.currentRow
        let newRow = max(0, oldRow + delta)
        counter.currentRow = newRow

        var wrapAlerts: [RowAlert] = []

        if newRow > oldRow {
            for row in (oldRow + 1)...newRow {
                for idx in counter.linkedCounters.indices {
                    guard counter.linkedCounters[idx].linkedToMainRow else { continue }
                    guard row >= counter.linkedCounters[idx].startRow else { continue }

                    let cycle = counter.linkedCounters[idx].cycleLength
                    if counter.linkedCounters[idx].autoWrap && cycle > 0 {
                        let nextValue = counter.linkedCounters[idx].currentValue + 1
                        if nextValue >= cycle {
                            counter.linkedCounters[idx].currentValue = 0
                            counter.linkedCounters[idx].completedCycles += 1
                            if let msg = counter.linkedCounters[idx].alertOnWrap?.trimmingCharacters(in: .whitespacesAndNewlines),
                               !msg.isEmpty {
                                wrapAlerts.append(
                                    RowAlert(
                                        row: row,
                                        title: counter.linkedCounters[idx].name,
                                        message: msg,
                                        isWrapAlert: true
                                    )
                                )
                            }
                        } else {
                            counter.linkedCounters[idx].currentValue = nextValue
                        }
                    } else {
                        counter.linkedCounters[idx].currentValue += 1
                    }
                }
            }
        } else if newRow < oldRow {
            for row in stride(from: oldRow, through: newRow + 1, by: -1) {
                for idx in counter.linkedCounters.indices {
                    guard counter.linkedCounters[idx].linkedToMainRow else { continue }
                    guard row >= counter.linkedCounters[idx].startRow else { continue }

                    let cycle = counter.linkedCounters[idx].cycleLength
                    if counter.linkedCounters[idx].autoWrap && cycle > 0 {
                        if counter.linkedCounters[idx].currentValue > 0 {
                            counter.linkedCounters[idx].currentValue -= 1
                        } else if counter.linkedCounters[idx].completedCycles > 0 {
                            counter.linkedCounters[idx].completedCycles -= 1
                            counter.linkedCounters[idx].currentValue = cycle - 1
                        }
                    } else {
                        counter.linkedCounters[idx].currentValue = max(0, counter.linkedCounters[idx].currentValue - 1)
                    }
                }
            }
        }

        let reminders = activeAlerts(for: newRow, counter: counter)
        return CounterAdvanceResult(counter: counter, wrapAlerts: wrapAlerts, activeReminders: reminders)
    }

    static func incrementLinkedCounter(_ initial: LinkedCounter, by delta: Int) -> (counter: LinkedCounter, didWrap: Bool) {
        var lc = initial
        var didWrap = false
        let cycle = lc.cycleLength

        if delta > 0 {
            for _ in 0..<delta {
                if lc.autoWrap && cycle > 0 {
                    let next = lc.currentValue + 1
                    if next >= cycle {
                        lc.currentValue = 0
                        lc.completedCycles += 1
                        didWrap = true
                    } else {
                        lc.currentValue = next
                    }
                } else {
                    lc.currentValue += 1
                }
            }
        } else if delta < 0 {
            for _ in 0..<(-delta) {
                if lc.autoWrap && cycle > 0 {
                    if lc.currentValue > 0 {
                        lc.currentValue -= 1
                    } else if lc.completedCycles > 0 {
                        lc.completedCycles -= 1
                        lc.currentValue = cycle - 1
                    }
                } else {
                    lc.currentValue = max(0, lc.currentValue - 1)
                }
            }
        }

        return (lc, didWrap)
    }

    static func activeAlerts(for row: Int, counter: RowCounterState) -> [RowAlert] {
        guard row >= 1 else { return [] }
        var alerts: [RowAlert] = []
        for reminder in counter.rowReminders {
            if let triggerRow = reminder.triggerRow, triggerRow == row {
                alerts.append(
                    RowAlert(row: row, title: reminder.title, message: reminder.message, isWrapAlert: false)
                )
            } else if let interval = reminder.everyNRows, interval > 0,
                      row >= reminder.startRow,
                      (row - reminder.startRow) % interval == 0 {
                alerts.append(
                    RowAlert(row: row, title: reminder.title, message: reminder.message, isWrapAlert: false)
                )
            }
        }
        return alerts
    }

    static func chartState(
        mode: ChartKnittingMode,
        startRow: Int,
        rowCount: Int,
        projectRow: Int
    ) -> ChartActiveRowState {
        guard rowCount > 0 else {
            return ChartActiveRowState(
                isActive: false,
                activeRowIndex: 0,
                activeRowNumber: 1,
                repeatNumber: 0,
                isRightSide: true,
                directionLabel: "Empty chart",
                arrowSymbol: "←"
            )
        }

        if projectRow < startRow {
            return ChartActiveRowState(
                isActive: false,
                activeRowIndex: 0,
                activeRowNumber: 1,
                repeatNumber: 0,
                isRightSide: true,
                directionLabel: "Starts row \(startRow)",
                arrowSymbol: "←"
            )
        }

        let offset = projectRow - startRow
        let activeRowIndex = offset % rowCount
        let activeRowNumber = activeRowIndex + 1
        let repeatNumber = (offset / rowCount) + 1
        let isRightSide = (mode == .inTheRound) ? true : (activeRowNumber % 2 == 1)
        let directionLabel = isRightSide ? "RS (read R → L)" : "WS (read L → R)"
        let arrowSymbol = isRightSide ? "←" : "→"

        return ChartActiveRowState(
            isActive: true,
            activeRowIndex: activeRowIndex,
            activeRowNumber: activeRowNumber,
            repeatNumber: repeatNumber,
            isRightSide: isRightSide,
            directionLabel: directionLabel,
            arrowSymbol: arrowSymbol
        )
    }

    static func chartState(for chart: StitchChart, projectRow: Int) -> ChartActiveRowState {
        chartState(mode: chart.mode, startRow: chart.startRow, rowCount: chart.rowCount, projectRow: projectRow)
    }
}
