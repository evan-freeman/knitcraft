import Foundation
import Testing
@testable import KnitCraft

@Suite("CounterEngine & StitchChart (Shared Contract Fixtures)")
struct CounterAndChartTests {
    @Test("Linked counters, wrap alerts, reminders, and clamping match shared fixtures")
    func counterAdvanceFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.counterAdvanceCases {
            let result = CounterEngine.advanceMainRow(tc.initial, by: tc.delta)
            #expect(result.counter.currentRow == tc.expected.currentRow, "\(tc.name): currentRow")
            #expect(result.wrapAlerts.count == tc.expected.wrapAlertsCount, "\(tc.name): wrapAlertsCount")

            let activeTitles = result.activeReminders.map(\.title)
            #expect(activeTitles == tc.expected.activeReminderTitlesAtNewRow, "\(tc.name): activeReminders")

            #expect(result.counter.linkedCounters.count == tc.expected.linkedValues.count, "\(tc.name): linked count")
            for expectedLinked in tc.expected.linkedValues {
                let actual = try #require(
                    result.counter.linkedCounters.first(where: { $0.name == expectedLinked.name }),
                    "\(tc.name): missing linked counter \(expectedLinked.name)"
                )
                #expect(actual.currentValue == expectedLinked.currentValue, "\(tc.name)/\(expectedLinked.name): currentValue")
                #expect(actual.completedCycles == expectedLinked.completedCycles, "\(tc.name)/\(expectedLinked.name): completedCycles")
            }
        }
    }

    @Test("StitchChart active row and RS/WS direction match shared fixtures")
    func chartRowFixtures() throws {
        let fixtures = try ContractFixtures.load()
        for tc in fixtures.chartRowCases {
            let state = CounterEngine.chartState(
                mode: tc.mode,
                startRow: tc.startRow,
                rowCount: tc.rowCount,
                projectRow: tc.projectRow
            )
            #expect(state.isActive == tc.expected.isActive, "\(tc.name): isActive")
            #expect(state.activeRowIndex == tc.expected.activeRowIndex, "\(tc.name): activeRowIndex")
            #expect(state.activeRowNumber == tc.expected.activeRowNumber, "\(tc.name): activeRowNumber")
            #expect(state.repeatNumber == tc.expected.repeatNumber, "\(tc.name): repeatNumber")
            #expect(state.isRightSide == tc.expected.isRightSide, "\(tc.name): isRightSide")
            #expect(state.arrowSymbol == tc.expected.arrowSymbol, "\(tc.name): arrowSymbol")
        }
    }
}
