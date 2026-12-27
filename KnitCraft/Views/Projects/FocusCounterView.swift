import SwiftUI
import UIKit

struct FocusCounterView: View {
    @Environment(KnitCraftStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let projectID: UUID

    @State private var keepScreenAwake = true
    @State private var showingResetConfirm = false

    private var project: KnittingProject? {
        store.project(by: projectID)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let project {
                    VStack(spacing: 22) {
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

                        VStack(spacing: 8) {
                            Text("ROW")
                                .font(.caption.weight(.bold))
                                .tracking(2)
                                .foregroundStyle(.secondary)
                            Text("\(project.counter.currentRow)")
                                .font(.system(size: 86, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(.primary)
                            Text("of \(project.counter.targetRows) target rows")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            ProgressView(value: project.counter.rowProgress)
                                .tint(Color(hex: project.accentHex))
                                .padding(.horizontal, 20)
                                .padding(.top, 4)
                        }
                        .sensoryFeedback(.impact(flexibility: .solid), trigger: project.counter.currentRow)

                        Button {
                            store.incrementRow(for: project.id, by: 1)
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 38, weight: .bold))
                                Text("Next Row")
                                    .font(.headline)
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 150)
                            .background(Color(hex: project.accentHex), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        HStack(spacing: 14) {
                            Button {
                                store.incrementRow(for: project.id, by: -1)
                            } label: {
                                Label("-1 Row", systemImage: "minus.circle")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                            }
                            .buttonStyle(.bordered)

                            Button {
                                store.incrementRepeat(for: project.id, by: 1)
                            } label: {
                                VStack(spacing: 2) {
                                    Text("Repeat: \(project.counter.repeatCount)")
                                        .font(.headline.monospacedDigit())
                                    if project.counter.repeatCycleLength > 0 {
                                        Text("Tap +1 (cycle \(project.counter.repeatCycleLength))")
                                            .font(.caption2)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(.bordered)
                            .tint(KnitTheme.sage)
                        }

                        Toggle(isOn: $keepScreenAwake) {
                            Label("Keep Screen Awake", systemImage: "sun.max")
                                .font(.subheadline.weight(.medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(KnitTheme.cardBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        Spacer()
                    }
                    .padding()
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
                            Button("Done") { dismiss() }
                                .fontWeight(.semibold)
                        }
                    }
                    .confirmationDialog("Reset row and repeat counters?", isPresented: $showingResetConfirm) {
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
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}
