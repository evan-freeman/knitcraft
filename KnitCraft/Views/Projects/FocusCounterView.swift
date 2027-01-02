import SwiftUI
import UIKit

struct FocusCounterView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let projectID: UUID

    @State private var keepScreenAwake = true
    @State private var showingResetConfirm = false
    @State private var isTimerRunning = false
    @State private var sessionSeconds = 0
    @State private var sessionRowsDelta = 0
    @State private var timerTask: Task<Void, Never>?

    private var project: KnittingProject? {
        store.project(by: projectID)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let project {
                    let activeReminders = CounterEngine.activeAlerts(for: project.counter.currentRow, counter: project.counter)

                    ScrollView {
                        VStack(spacing: 16) {
                            // Session Stopwatch Bar
                            HStack(spacing: 12) {
                                Image(systemName: isTimerRunning ? "stopwatch.fill" : "stopwatch")
                                    .font(.title3)
                                    .foregroundStyle(isTimerRunning ? KnitTheme.accent : .secondary)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(KnittingProject.formatDuration(seconds: sessionSeconds))
                                        .font(.system(.headline, design: .rounded).weight(.bold).monospacedDigit())
                                    Text("Total: \(KnittingProject.formatDuration(seconds: project.totalTrackedSeconds + sessionSeconds))" + (project.minutesPerRowText.map { " • \($0)" } ?? ""))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button {
                                    toggleTimer()
                                } label: {
                                    Label(isTimerRunning ? "Pause" : "Start", systemImage: isTimerRunning ? "pause.fill" : "play.fill")
                                        .font(.caption.weight(.bold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(isTimerRunning ? KnitTheme.ochre : KnitTheme.sage)
                            }
                            .knitCard(padding: 12, cornerRadius: 14)

                            // Active Row Reminder / Wrap Alert Banner
                            if let banner = store.lastCounterAlertBanner {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "bell.badge.fill")
                                        .foregroundStyle(KnitTheme.ochre)
                                    Text(banner)
                                        .font(.subheadline.weight(.medium))
                                    Spacer()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(KnitTheme.ochre.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            } else if let rem = activeReminders.first {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "bell.fill")
                                        .foregroundStyle(KnitTheme.ochre)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(rem.title)
                                            .font(.caption.weight(.bold))
                                        Text(rem.message)
                                            .font(.caption)
                                    }
                                    Spacer()
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(KnitTheme.ochre.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }

                            // Current Step Card
                            if let nextStep = project.nextPendingStep {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("CURRENT STEP • \(nextStep.sectionTitle.uppercased())")
                                        .font(.caption2.weight(.bold))
                                        .tracking(0.8)
                                        .foregroundStyle(KnitTheme.accent)
                                    Text(nextStep.instruction)
                                        .font(.subheadline)
                                        .lineLimit(3)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .knitCard(padding: 12, cornerRadius: 14)
                            }

                            // Compact Chart Row Strip
                            if let chart = project.stitchChart {
                                ActiveChartRowStrip(chart: chart, currentRow: project.counter.currentRow)
                            }

                            // Big Row Readout
                            VStack(spacing: 6) {
                                Text("ROW")
                                    .font(.caption.weight(.bold))
                                    .tracking(2)
                                    .foregroundStyle(.secondary)
                                Text("\(project.counter.currentRow)")
                                    .font(.system(size: 82, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(.primary)
                                Text("of \(project.counter.targetRows) target rows")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                ProgressView(value: project.counter.rowProgress)
                                    .tint(Color(hex: project.accentHex))
                                    .padding(.horizontal, 16)
                                    .padding(.top, 2)
                            }
                            .sensoryFeedback(.impact(flexibility: .solid), trigger: project.counter.currentRow)

                            // Oversized Next Row Button
                            Button {
                                store.incrementRow(for: project.id, by: 1)
                                sessionRowsDelta += 1
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 36, weight: .bold))
                                    Text("Next Row")
                                        .font(.headline)
                                }
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 132)
                                .background(Color(hex: project.accentHex), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                            }
                            .buttonStyle(.plain)

                            // -1 / Undo Row
                            HStack(spacing: 12) {
                                Button {
                                    store.incrementRow(for: project.id, by: -1)
                                    sessionRowsDelta = max(0, sessionRowsDelta - 1)
                                } label: {
                                    Label("-1 Row", systemImage: "minus.circle")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                }
                                .buttonStyle(.bordered)
                                .disabled(project.counter.currentRow <= 0)

                                Button {
                                    store.undoLastCounterAction(for: project.id)
                                } label: {
                                    Label("Undo", systemImage: "arrow.uturn.backward")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                }
                                .buttonStyle(.bordered)
                                .tint(KnitTheme.slate)
                                .disabled(!store.canUndoCounter(for: project.id))
                            }

                            // Linked Counter Chips
                            if !project.counter.linkedCounters.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("LINKED COUNTERS")
                                        .font(.caption2.weight(.bold))
                                        .tracking(0.8)
                                        .foregroundStyle(.secondary)
                                    ForEach(project.counter.linkedCounters) { lc in
                                        HStack(spacing: 10) {
                                            Circle()
                                                .fill(Color(hex: lc.tintHex))
                                                .frame(width: 8, height: 8)
                                            VStack(alignment: .leading, spacing: 1) {
                                                Text(lc.name)
                                                    .font(.caption.weight(.semibold))
                                                Text(lc.cycleLength > 0 ? "\(lc.currentValue)/\(lc.cycleLength) • \(lc.completedCycles) done" : "\(lc.currentValue)")
                                                    .font(.caption2.monospacedDigit())
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            if lc.linkedToMainRow {
                                                Text("Linked")
                                                    .font(.caption2.weight(.semibold))
                                                    .foregroundStyle(KnitTheme.sage)
                                            }
                                            Button {
                                                store.incrementLinkedCounter(projectID: project.id, counterID: lc.id, by: 1)
                                            } label: {
                                                Image(systemName: "plus.circle.fill")
                                                    .font(.title3)
                                                    .foregroundStyle(Color(hex: lc.tintHex))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                        .padding(10)
                                        .background(KnitTheme.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                }
                            }

                            Toggle(isOn: $keepScreenAwake) {
                                Label("Keep Screen Awake", systemImage: "sun.max")
                                    .font(.subheadline.weight(.medium))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(KnitTheme.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .padding()
                    }
                    .background(KnitTheme.pageBackground)
                    .navigationTitle(project.title)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Reset") {
                                showingResetConfirm = true
                            }
                            .foregroundStyle(.red)
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") {
                                commitPendingSession()
                                dismiss()
                            }
                            .fontWeight(.semibold)
                        }
                    }
                    .confirmationDialog("Reset row and linked counters?", isPresented: $showingResetConfirm) {
                        Button("Reset to 0", role: .destructive) {
                            store.resetCounters(for: project.id)
                        }
                    }
                }
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = keepScreenAwake
        }
        .onChange(of: keepScreenAwake) { _, newValue in
            UIApplication.shared.isIdleTimerDisabled = newValue
        }
        .onDisappear {
            commitPendingSession()
            timerTask?.cancel()
            timerTask = nil
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func toggleTimer() {
        if isTimerRunning {
            isTimerRunning = false
            timerTask?.cancel()
            timerTask = nil
            commitPendingSession()
        } else {
            isTimerRunning = true
            timerTask = Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(1))
                    if Task.isCancelled { break }
                    await MainActor.run {
                        sessionSeconds += 1
                    }
                }
            }
        }
    }

    private func commitPendingSession() {
        guard sessionSeconds > 0 || sessionRowsDelta > 0 else { return }
        store.recordSessionTime(for: projectID, seconds: sessionSeconds, rowsDelta: sessionRowsDelta)
        sessionSeconds = 0
        sessionRowsDelta = 0
    }
}
