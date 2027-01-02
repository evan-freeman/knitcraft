import SwiftUI

struct ProjectsView: View {
    @Environment(KnitCraftStore.self) private var store
    @State private var searchText = ""
    @State private var selectedStatus: ProjectStatus?
    @State private var showingAddProject = false

    private var filteredProjects: [KnittingProject] {
        store.projects.filter { project in
            let matchesStatus = selectedStatus == nil || project.status == selectedStatus
            let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = trimmed.isEmpty ||
                project.title.localizedCaseInsensitiveContains(trimmed) ||
                project.subtitle.localizedCaseInsensitiveContains(trimmed) ||
                project.yarnWeight.displayName.localizedCaseInsensitiveContains(trimmed)
            return matchesStatus && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    statsRibbon
                    statusFilterBar

                    if filteredProjects.isEmpty {
                        emptyStateView
                    } else {
                        ForEach(filteredProjects) { project in
                            NavigationLink(value: project.id) {
                                ProjectSummaryCard(project: project)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                ForEach(ProjectStatus.allCases) { status in
                                    Button {
                                        store.updateProjectStatus(status, for: project.id)
                                    } label: {
                                        Label("Mark as \(status.displayName)", systemImage: status.systemImage)
                                    }
                                }
                                Divider()
                                Button(role: .destructive) {
                                    store.deleteProject(id: project.id)
                                } label: {
                                    Label("Delete Project", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(KnitTheme.pageBackground)
            .navigationTitle("Projects")
            .searchable(text: $searchText, prompt: "Search projects or yarn weight")
            .navigationDestination(for: UUID.self) { projectID in
                ProjectDetailView(projectID: projectID)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("New Project")
                }
            }
            .sheet(isPresented: $showingAddProject) {
                AddEditProjectView()
            }
        }
    }

    private var statsRibbon: some View {
        HStack(spacing: 10) {
            ProjectStatPill(
                title: "Active",
                value: "\(store.activeProjectsCount)",
                icon: "flame.fill",
                tint: KnitTheme.accent
            )
            ProjectStatPill(
                title: "Rows Logged",
                value: "\(store.totalRowsKnitted)",
                icon: "number.circle.fill",
                tint: KnitTheme.ochre
            )
            ProjectStatPill(
                title: "Time Knit",
                value: KnittingProject.formatDuration(seconds: store.totalTrackedSeconds),
                icon: "stopwatch.fill",
                tint: KnitTheme.sage
            )
        }
    }

    private var statusFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChipButton(
                    title: "All (\(store.projects.count))",
                    isSelected: selectedStatus == nil
                ) {
                    selectedStatus = nil
                }
                ForEach(ProjectStatus.allCases) { status in
                    let count = store.projects.filter { $0.status == status }.count
                    FilterChipButton(
                        title: "\(status.displayName) (\(count))",
                        isSelected: selectedStatus == status
                    ) {
                        selectedStatus = selectedStatus == status ? nil : status
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var emptyStateView: some View {
        ContentUnavailableView(
            "No Matching Projects",
            systemImage: "list.clipboard",
            description: Text("Try clearing your filter or tap + to cast on a new knitting project.")
        )
        .padding(.top, 36)
    }
}

private struct ProjectStatPill: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .knitCard(padding: 12, cornerRadius: 14)
    }
}

struct FilterChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(isSelected ? KnitTheme.accent : KnitTheme.cardBackground, in: Capsule())
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : KnitTheme.subtleBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct ProjectSummaryCard: View {
    let project: KnittingProject

    var body: some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: project.accentHex))
                .frame(width: 5)
                .padding(.vertical, 8)
                .padding(.trailing, 12)

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(project.title)
                            .font(.system(.headline, design: .serif).weight(.semibold))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        Text(project.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 8)
                    StatusBadge(status: project.status)
                }

                HStack(spacing: 6) {
                    MetaTag(icon: "circle.grid.cross", text: project.yarnWeight.badgeLabel)
                    MetaTag(icon: "pencil.and.ruler", text: project.needleSizeUS)
                    if project.stitchChart != nil {
                        MetaTag(icon: "square.grid.3x3", text: "Chart")
                    }
                    Spacer()
                    Text("Row \(project.counter.currentRow)/\(project.counter.targetRows)")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(KnitTheme.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(KnitTheme.accent.opacity(0.12), in: Capsule())
                }

                VStack(alignment: .leading, spacing: 5) {
                    ProgressView(value: project.overallProgress)
                        .tint(Color(hex: project.accentHex))
                    HStack {
                        Text("\(project.completedStepCount) of \(project.steps.count) steps done")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(Int((project.overallProgress * 100).rounded()))%")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .knitCard(padding: 14, cornerRadius: 16)
    }
}

struct StatusBadge: View {
    let status: ProjectStatus

    var body: some View {
        Label(status.displayName, systemImage: status.systemImage)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(hex: status.tintHex).opacity(0.15), in: Capsule())
            .foregroundStyle(Color(hex: status.tintHex))
    }
}

struct MetaTag: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption2.weight(.medium))
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(KnitTheme.pageBackground, in: Capsule())
    }
}
