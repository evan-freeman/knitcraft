import Foundation

enum ProjectStatus: String, CaseIterable, Codable, Identifiable, Sendable {
    case planned
    case inProgress
    case paused
    case completed

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .planned: return "Planned"
        case .inProgress: return "In Progress"
        case .paused: return "Paused"
        case .completed: return "Completed"
        }
    }

    var systemImage: String {
        switch self {
        case .planned: return "calendar"
        case .inProgress: return "flame.fill"
        case .paused: return "pause.circle.fill"
        case .completed: return "checkmark.circle.fill"
        }
    }

    var tintHex: String {
        switch self {
        case .planned: return "4E6070"
        case .inProgress: return "B85D43"
        case .paused: return "C78D3B"
        case .completed: return "5E7A66"
        }
    }
}

enum SkillLevel: String, CaseIterable, Codable, Identifiable, Sendable {
    case beginner
    case easy
    case intermediate
    case advanced

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .easy: return "Easy"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }

    var tintHex: String {
        switch self {
        case .beginner: return "5E7A66"
        case .easy: return "4E6070"
        case .intermediate: return "C78D3B"
        case .advanced: return "7A546E"
        }
    }
}

struct ProjectStep: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var order: Int
    var sectionTitle: String
    var instruction: String
    var rowHint: String?
    var abbreviationsUsed: [String]
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        order: Int,
        sectionTitle: String,
        instruction: String,
        rowHint: String? = nil,
        abbreviationsUsed: [String] = [],
        isCompleted: Bool = false
    ) {
        self.id = id
        self.order = order
        self.sectionTitle = sectionTitle
        self.instruction = instruction
        self.rowHint = rowHint
        self.abbreviationsUsed = abbreviationsUsed
        self.isCompleted = isCompleted
    }
}

struct LinkedCounter: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var currentValue: Int
    var cycleLength: Int
    var completedCycles: Int
    var autoWrap: Bool
    var linkedToMainRow: Bool
    var startRow: Int
    var alertOnWrap: String?
    var tintHex: String

    init(
        id: UUID = UUID(),
        name: String,
        currentValue: Int = 0,
        cycleLength: Int = 4,
        completedCycles: Int = 0,
        autoWrap: Bool = true,
        linkedToMainRow: Bool = true,
        startRow: Int = 1,
        alertOnWrap: String? = nil,
        tintHex: String = "5E7A66"
    ) {
        self.id = id
        self.name = name
        self.currentValue = max(0, currentValue)
        self.cycleLength = max(0, cycleLength)
        self.completedCycles = max(0, completedCycles)
        self.autoWrap = autoWrap
        self.linkedToMainRow = linkedToMainRow
        self.startRow = max(1, startRow)
        self.alertOnWrap = alertOnWrap
        self.tintHex = tintHex
    }
}

struct RowReminder: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var message: String
    var triggerRow: Int?
    var everyNRows: Int?
    var startRow: Int

    init(
        id: UUID = UUID(),
        title: String,
        message: String,
        triggerRow: Int? = nil,
        everyNRows: Int? = nil,
        startRow: Int = 1
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.triggerRow = triggerRow
        self.everyNRows = everyNRows
        self.startRow = max(1, startRow)
    }

    var ruleSummary: String {
        if let triggerRow {
            return "Row \(triggerRow)"
        }
        if let everyNRows, everyNRows > 0 {
            return startRow > 1 ? "Every \(everyNRows) from row \(startRow)" : "Every \(everyNRows) rows"
        }
        return "Custom"
    }
}

struct RowCounterState: Codable, Hashable, Sendable {
    var currentRow: Int
    var targetRows: Int
    var repeatCount: Int
    var repeatCycleLength: Int
    var autoWrapRepeat: Bool
    var stitchCount: Int
    var linkedCounters: [LinkedCounter]
    var rowReminders: [RowReminder]

    init(
        currentRow: Int = 0,
        targetRows: Int = 60,
        repeatCount: Int = 0,
        repeatCycleLength: Int = 4,
        autoWrapRepeat: Bool = true,
        stitchCount: Int = 0,
        linkedCounters: [LinkedCounter] = [],
        rowReminders: [RowReminder] = []
    ) {
        self.currentRow = max(0, currentRow)
        self.targetRows = max(1, targetRows)
        self.repeatCount = max(0, repeatCount)
        self.repeatCycleLength = max(0, repeatCycleLength)
        self.autoWrapRepeat = autoWrapRepeat
        self.stitchCount = max(0, stitchCount)
        self.linkedCounters = linkedCounters
        self.rowReminders = rowReminders
    }

    var rowProgress: Double {
        guard targetRows > 0 else { return 0 }
        return min(1.0, max(0.0, Double(currentRow) / Double(targetRows)))
    }
}

enum ChartKnittingMode: String, Codable, Hashable, Sendable {
    case flat
    case inTheRound
}

struct ChartSymbolLegend: Identifiable, Codable, Hashable, Sendable {
    var id: String { code }
    let code: String
    let label: String
    let symbol: String
    let hex: String
    let isLightText: Bool
}

struct StitchChart: Codable, Hashable, Sendable {
    let title: String
    let mode: ChartKnittingMode
    let startRow: Int
    let legend: [ChartSymbolLegend]
    /// Ordered bottom-up: rows[0] corresponds to chart Row 1.
    let rows: [[String]]

    var columnCount: Int { rows.first?.count ?? 0 }
    var rowCount: Int { rows.count }

    func legendEntry(for code: String) -> ChartSymbolLegend? {
        legend.first(where: { $0.code == code })
    }
}

struct ProjectMaterialRequirement: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var yarnPresetID: UUID?
    var name: String
    var category: ProductCategory
    var quantityNeeded: Int
    var unitLabel: String
    var colorwayName: String?
    var colorwayHex: String?

    init(
        id: UUID = UUID(),
        yarnPresetID: UUID? = nil,
        name: String,
        category: ProductCategory,
        quantityNeeded: Int,
        unitLabel: String,
        colorwayName: String? = nil,
        colorwayHex: String? = nil
    ) {
        self.id = id
        self.yarnPresetID = yarnPresetID
        self.name = name
        self.category = category
        self.quantityNeeded = max(1, quantityNeeded)
        self.unitLabel = unitLabel
        self.colorwayName = colorwayName
        self.colorwayHex = colorwayHex
    }
}

struct KnittingProject: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var subtitle: String
    var status: ProjectStatus
    var difficulty: SkillLevel
    var estimatedHours: Double
    var yarnWeight: YarnWeight
    var needleSizeUS: String
    var needleSizeMM: String
    var gaugeSummary: String
    var finishedDimensions: String
    var materials: [ProjectMaterialRequirement]
    var steps: [ProjectStep]
    var counter: RowCounterState
    var stitchChart: StitchChart?
    var totalTrackedSeconds: Int
    var trackedRowsLogged: Int
    var notes: String
    var accentHex: String
    var createdAt: Date
    var updatedAt: Date
    var isCustom: Bool

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        status: ProjectStatus = .planned,
        difficulty: SkillLevel = .beginner,
        estimatedHours: Double = 8,
        yarnWeight: YarnWeight = .worsted,
        needleSizeUS: String = "US 8",
        needleSizeMM: String = "5.0 mm",
        gaugeSummary: String = "18 sts x 24 rows = 4 in",
        finishedDimensions: String = "One size",
        materials: [ProjectMaterialRequirement] = [],
        steps: [ProjectStep] = [],
        counter: RowCounterState = RowCounterState(),
        stitchChart: StitchChart? = nil,
        totalTrackedSeconds: Int = 0,
        trackedRowsLogged: Int = 0,
        notes: String = "",
        accentHex: String = "B85D43",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isCustom: Bool = false
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.status = status
        self.difficulty = difficulty
        self.estimatedHours = estimatedHours
        self.yarnWeight = yarnWeight
        self.needleSizeUS = needleSizeUS
        self.needleSizeMM = needleSizeMM
        self.gaugeSummary = gaugeSummary
        self.finishedDimensions = finishedDimensions
        self.materials = materials
        self.steps = steps
        self.counter = counter
        self.stitchChart = stitchChart
        self.totalTrackedSeconds = max(0, totalTrackedSeconds)
        self.trackedRowsLogged = max(0, trackedRowsLogged)
        self.notes = notes
        self.accentHex = accentHex
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isCustom = isCustom
    }

    var completedStepCount: Int {
        steps.filter(\.isCompleted).count
    }

    var stepCompletionRatio: Double {
        guard !steps.isEmpty else { return counter.rowProgress }
        return Double(completedStepCount) / Double(steps.count)
    }

    var overallProgress: Double {
        if status == .completed { return 1.0 }
        guard !steps.isEmpty else { return counter.rowProgress }
        return (stepCompletionRatio * 0.65) + (counter.rowProgress * 0.35)
    }

    var nextPendingStep: ProjectStep? {
        steps.sorted(by: { $0.order < $1.order }).first(where: { !$0.isCompleted })
    }

    var formattedTrackedTime: String {
        Self.formatDuration(seconds: totalTrackedSeconds)
    }

    var minutesPerRowText: String? {
        guard totalTrackedSeconds > 0, trackedRowsLogged > 0 else { return nil }
        let mins = (Double(totalTrackedSeconds) / 60.0) / Double(trackedRowsLogged)
        return String(format: "%.1f min/row", mins)
    }

    static func formatDuration(seconds: Int) -> String {
        let clamped = max(0, seconds)
        let hours = clamped / 3600
        let mins = (clamped % 3600) / 60
        let secs = clamped % 60
        if hours > 0 {
            return String(format: "%dh %02dm", hours, mins)
        }
        return String(format: "%d:%02d", mins, secs)
    }
}
