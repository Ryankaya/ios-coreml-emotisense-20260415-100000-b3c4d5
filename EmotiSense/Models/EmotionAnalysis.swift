import Foundation
import SwiftUI

// MARK: - SentimentCategory

enum SentimentCategory: String, Codable, CaseIterable, Identifiable {
    case veryPositive = "Very Positive"
    case positive     = "Positive"
    case neutral      = "Neutral"
    case negative     = "Negative"
    case veryNegative = "Very Negative"

    var id: String { rawValue }

    init(score: Double) {
        switch score {
        case  0.5 ... 1.0:  self = .veryPositive
        case  0.1 ..< 0.5:  self = .positive
        case -0.1 ..< 0.1:  self = .neutral
        case -0.5 ..< -0.1: self = .negative
        default:            self = .veryNegative
        }
    }

    var emoji: String {
        switch self {
        case .veryPositive: return "😄"
        case .positive:     return "🙂"
        case .neutral:      return "😐"
        case .negative:     return "😟"
        case .veryNegative: return "😢"
        }
    }

    var colorHex: Color {
        switch self {
        case .veryPositive: return Color(red: 0.18, green: 0.90, blue: 0.58)
        case .positive:     return Color(red: 0.40, green: 0.85, blue: 0.60)
        case .neutral:      return Color(red: 0.70, green: 0.70, blue: 0.80)
        case .negative:     return Color(red: 0.95, green: 0.55, blue: 0.35)
        case .veryNegative: return Color(red: 0.95, green: 0.25, blue: 0.30)
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .veryPositive: return [Color(red: 0.10, green: 0.80, blue: 0.60), Color(red: 0.10, green: 0.60, blue: 0.90)]
        case .positive:     return [Color(red: 0.30, green: 0.80, blue: 0.60), Color(red: 0.20, green: 0.60, blue: 0.80)]
        case .neutral:      return [Color(red: 0.50, green: 0.55, blue: 0.70), Color(red: 0.40, green: 0.45, blue: 0.60)]
        case .negative:     return [Color(red: 0.90, green: 0.45, blue: 0.25), Color(red: 0.80, green: 0.25, blue: 0.40)]
        case .veryNegative: return [Color(red: 0.90, green: 0.20, blue: 0.25), Color(red: 0.60, green: 0.10, blue: 0.35)]
        }
    }

    /// Normalized position on a 0…1 scale for gauge rendering.
    var gaugePosition: Double {
        switch self {
        case .veryPositive: return 0.90
        case .positive:     return 0.70
        case .neutral:      return 0.50
        case .negative:     return 0.30
        case .veryNegative: return 0.10
        }
    }
}

// MARK: - WordSentiment

struct WordSentiment: Identifiable, Codable {
    let id: UUID
    let word: String
    let score: Double
    var category: SentimentCategory { SentimentCategory(score: score) }

    init(word: String, score: Double) {
        self.id    = UUID()
        self.word  = word
        self.score = score
    }
}

// MARK: - KeyPhrase

struct KeyPhrase: Identifiable, Codable {
    let id: UUID
    let text: String
    let type: String  // noun, verb, adjective…

    init(text: String, type: String) {
        self.id   = UUID()
        self.text = text
        self.type = type
    }
}

// MARK: - EmotionAnalysis

struct EmotionAnalysis: Identifiable, Codable {
    let id: UUID
    let inputText: String
    let overallScore: Double         // -1.0 … 1.0
    let sentenceScores: [Double]     // per-sentence breakdown
    let wordSentiments: [WordSentiment]
    let keyPhrases: [KeyPhrase]
    let detectedLanguage: String     // BCP-47 tag, e.g. "en"
    let languageName: String         // e.g. "English"
    let charCount: Int
    let wordCount: Int
    let timestamp: Date

    var category: SentimentCategory { SentimentCategory(score: overallScore) }

    /// Readable score as a percentage string.
    var scoreDisplay: String {
        let pct = Int((overallScore + 1.0) / 2.0 * 100)
        return "\(pct)%"
    }

    /// Dominant sentence tone description.
    var toneDescription: String {
        let pos = sentenceScores.filter { $0 > 0.1 }.count
        let neg = sentenceScores.filter { $0 < -0.1 }.count
        let neu = sentenceScores.count - pos - neg
        if pos > neg && pos > neu { return "Mostly uplifting" }
        if neg > pos && neg > neu { return "Predominantly critical" }
        if neu >= pos && neu >= neg { return "Largely balanced" }
        return "Mixed tone"
    }

    init(
        id: UUID = UUID(),
        inputText: String,
        overallScore: Double,
        sentenceScores: [Double],
        wordSentiments: [WordSentiment],
        keyPhrases: [KeyPhrase],
        detectedLanguage: String,
        languageName: String,
        timestamp: Date = Date()
    ) {
        self.id               = id
        self.inputText        = inputText
        self.overallScore     = overallScore
        self.sentenceScores   = sentenceScores
        self.wordSentiments   = wordSentiments
        self.keyPhrases       = keyPhrases
        self.detectedLanguage = detectedLanguage
        self.languageName     = languageName
        self.charCount        = inputText.count
        self.wordCount        = inputText.split(separator: " ").count
        self.timestamp        = timestamp
    }
}
