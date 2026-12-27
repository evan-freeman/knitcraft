import Foundation

enum StitchVisualStyle: String, Codable, Hashable, Sendable {
    case garter
    case stockinette
    case ribbing
    case seed
    case basketweave
    case cable
    case yarnLabel
    case castOn
    case bindOff
    case shaping
    case round
}

struct GuideStep: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var stepNumber: Int
    var title: String
    var instruction: String
    var tip: String?

    init(
        id: UUID = UUID(),
        stepNumber: Int,
        title: String,
        instruction: String,
        tip: String? = nil
    ) {
        self.id = id
        self.stepNumber = stepNumber
        self.title = title
        self.instruction = instruction
        self.tip = tip
    }
}

struct KnittingGuide: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var subtitle: String
    var skillLevel: SkillLevel
    var estimatedMinutes: Int
    var visualStyle: StitchVisualStyle
    var accentHex: String
    var materialsNeeded: [String]
    var steps: [GuideStep]
    var commonMistakes: [String]

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        skillLevel: SkillLevel,
        estimatedMinutes: Int,
        visualStyle: StitchVisualStyle,
        accentHex: String,
        materialsNeeded: [String],
        steps: [GuideStep],
        commonMistakes: [String]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.skillLevel = skillLevel
        self.estimatedMinutes = estimatedMinutes
        self.visualStyle = visualStyle
        self.accentHex = accentHex
        self.materialsNeeded = materialsNeeded
        self.steps = steps
        self.commonMistakes = commonMistakes
    }
}

struct StitchPattern: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var skillLevel: SkillLevel
    var stitchMultiple: String
    var rowRepeatCount: Int
    var isReversible: Bool
    var visualStyle: StitchVisualStyle
    var accentHex: String
    var description: String
    var rowInstructions: [String]
    var bestFor: [String]

    init(
        id: UUID = UUID(),
        name: String,
        skillLevel: SkillLevel,
        stitchMultiple: String,
        rowRepeatCount: Int,
        isReversible: Bool,
        visualStyle: StitchVisualStyle,
        accentHex: String,
        description: String,
        rowInstructions: [String],
        bestFor: [String]
    ) {
        self.id = id
        self.name = name
        self.skillLevel = skillLevel
        self.stitchMultiple = stitchMultiple
        self.rowRepeatCount = rowRepeatCount
        self.isReversible = isReversible
        self.visualStyle = visualStyle
        self.accentHex = accentHex
        self.description = description
        self.rowInstructions = rowInstructions
        self.bestFor = bestFor
    }
}

struct KnittingAbbreviation: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var code: String
    var fullName: String
    var explanation: String
    var category: String

    init(
        id: UUID = UUID(),
        code: String,
        fullName: String,
        explanation: String,
        category: String
    ) {
        self.id = id
        self.code = code
        self.fullName = fullName
        self.explanation = explanation
        self.category = category
    }
}
