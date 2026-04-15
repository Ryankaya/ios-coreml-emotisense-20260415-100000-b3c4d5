import Foundation
import NaturalLanguage
import CoreML

// MARK: - CoreMLAnalysisService
//
// Uses Apple's on-device Core ML models exposed through the Natural Language
// framework (NLTagger / NLLanguageRecognizer).  No external model download
// is required — Apple ships sentiment and language models inside the OS.

final class CoreMLAnalysisService {

    // NLTagger instances are NOT thread-safe; create fresh ones per call.
    // Singleton is fine here because all analysis is serialised on a
    // background Task.

    private let languageRecognizer = NLLanguageRecognizer()

    // MARK: - Public API

    func analyze(text: String) async throws -> EmotionAnalysis {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AnalysisError.emptyInput
        }

        // Offload heavy NLP work to a background thread.
        return try await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { throw AnalysisError.serviceUnavailable }
            return try self.performAnalysis(on: text)
        }.value
    }

    // MARK: - Core Analysis Pipeline

    private func performAnalysis(on text: String) throws -> EmotionAnalysis {
        // 1. Language detection
        let (langTag, langName) = detectLanguage(in: text)

        // 2. Overall sentiment score (Core ML backed)
        let overallScore = computeOverallSentiment(for: text, language: langTag)

        // 3. Sentence-level sentiment scores
        let sentenceScores = computeSentenceScores(for: text, language: langTag)

        // 4. Word-level sentiment
        let wordSentiments = computeWordSentiments(for: text, language: langTag)

        // 5. Key phrase extraction
        let keyPhrases = extractKeyPhrases(from: text, language: langTag)

        return EmotionAnalysis(
            inputText:        text,
            overallScore:     overallScore,
            sentenceScores:   sentenceScores,
            wordSentiments:   wordSentiments,
            keyPhrases:       keyPhrases,
            detectedLanguage: langTag,
            languageName:     langName
        )
    }

    // MARK: - Language Detection

    private func detectLanguage(in text: String) -> (tag: String, name: String) {
        languageRecognizer.reset()
        languageRecognizer.processString(text)
        let dominant = languageRecognizer.dominantLanguage ?? .undetermined
        let tag  = dominant.rawValue
        let name = Locale.current.localizedString(forLanguageCode: tag) ?? "Unknown"
        return (tag, name)
    }

    // MARK: - Overall Sentiment (Core ML model via NLTagger)

    private func computeOverallSentiment(for text: String, language: String) -> Double {
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text
        if let lang = NLLanguage(rawValue: language) != .undetermined
            ? NLLanguage(rawValue: language) : nil {
            tagger.setLanguage(lang, range: text.startIndex ..< text.endIndex)
        }
        let (tag, _) = tagger.tag(
            at: text.startIndex,
            unit: .paragraph,
            scheme: .sentimentScore
        )
        return Double(tag?.rawValue ?? "0") ?? 0.0
    }

    // MARK: - Sentence-Level Scores

    private func computeSentenceScores(for text: String, language: String) -> [Double] {
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text
        var scores: [Double] = []

        tagger.enumerateTags(
            in: text.startIndex ..< text.endIndex,
            unit: .sentence,
            scheme: .sentimentScore,
            options: [.omitWhitespace, .joinContractions]
        ) { tag, _ in
            let score = Double(tag?.rawValue ?? "0") ?? 0.0
            scores.append(score)
            return true
        }
        return scores.isEmpty ? [computeOverallSentiment(for: text, language: language)] : scores
    }

    // MARK: - Word-Level Sentiment

    private func computeWordSentiments(for text: String, language: String) -> [WordSentiment] {
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = text
        var results: [WordSentiment] = []

        tagger.enumerateTags(
            in: text.startIndex ..< text.endIndex,
            unit: .word,
            scheme: .sentimentScore,
            options: [.omitWhitespace, .omitPunctuation, .joinContractions]
        ) { tag, tokenRange in
            let word  = String(text[tokenRange])
            let score = Double(tag?.rawValue ?? "0") ?? 0.0
            if !word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                results.append(WordSentiment(word: word, score: score))
            }
            return true
        }
        return results
    }

    // MARK: - Key Phrase Extraction (nouns + adjectives via lexicalClass)

    private func extractKeyPhrases(from text: String, language: String) -> [KeyPhrase] {
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = text

        // Set language hint to improve tagging accuracy
        if let nlLang = NLLanguage(rawValue: language),
           nlLang != .undetermined {
            tagger.setLanguage(nlLang, range: text.startIndex ..< text.endIndex)
        }

        var phrases: [KeyPhrase] = []
        let targetClasses: Set<NLTag> = [.noun, .adjective, .verb]

        tagger.enumerateTags(
            in: text.startIndex ..< text.endIndex,
            unit: .word,
            scheme: .lexicalClass,
            options: [.omitWhitespace, .omitPunctuation, .joinContractions]
        ) { tag, tokenRange in
            guard let tag else { return true }
            if targetClasses.contains(tag) {
                let word = String(text[tokenRange])
                if word.count > 2 {
                    phrases.append(KeyPhrase(text: word, type: tag.rawValue))
                }
            }
            return true
        }

        // Return top-20 unique phrases preserving order
        var seen = Set<String>()
        return phrases.filter { seen.insert($0.text.lowercased()).inserted }.prefix(20).map { $0 }
    }
}

// MARK: - Errors

enum AnalysisError: LocalizedError {
    case emptyInput
    case serviceUnavailable

    var errorDescription: String? {
        switch self {
        case .emptyInput:          return "Please enter some text to analyse."
        case .serviceUnavailable:  return "Analysis service is unavailable."
        }
    }
}
