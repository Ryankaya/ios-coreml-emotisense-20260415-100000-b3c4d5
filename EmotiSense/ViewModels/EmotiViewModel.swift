import Foundation
import SwiftUI
import Combine

// MARK: - EmotiViewModel
//
// Single source of truth for the app.  All Core ML calls go through
// CoreMLAnalysisService; the ViewModel only orchestrates UI state.

@MainActor
final class EmotiViewModel: ObservableObject {

    // MARK: Input
    @Published var inputText: String = ""

    // MARK: Results
    @Published var currentAnalysis: EmotionAnalysis?
    @Published var history: [EmotionAnalysis] = []

    // MARK: UI State
    @Published var isAnalyzing: Bool = false
    @Published var showResults: Bool = false
    @Published var errorMessage: String?
    @Published var selectedTab: AppTab = .analyze

    // MARK: Private
    private let analysisService = CoreMLAnalysisService()
    private var analysisTask: Task<Void, Never>?

    // MARK: - Example prompts for first-launch UX
    let examplePrompts: [String] = [
        "I just got promoted at work! This is the best day of my life.",
        "The service was terrible and the food arrived cold. Very disappointing.",
        "The weather today is partly cloudy with a chance of afternoon showers.",
        "I can't believe how beautiful the sunset looked from the mountain peak.",
        "The project deadline was missed again. I'm really frustrated with the team."
    ]

    // MARK: - Public Actions

    func analyze() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter some text to analyse."
            return
        }

        analysisTask?.cancel()
        isAnalyzing  = true
        errorMessage = nil
        showResults  = false

        let textToAnalyze = inputText

        analysisTask = Task {
            do {
                let result = try await analysisService.analyze(text: textToAnalyze)
                guard !Task.isCancelled else { return }
                currentAnalysis = result
                history.insert(result, at: 0)
                if history.count > 50 { history = Array(history.prefix(50)) }
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                    showResults = true
                }
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
            }
            isAnalyzing = false
        }
    }

    func loadExample(_ text: String) {
        inputText   = text
        showResults = false
        currentAnalysis = nil
    }

    func clearInput() {
        inputText       = ""
        showResults     = false
        currentAnalysis = nil
        errorMessage    = nil
    }

    func deleteHistoryItem(_ item: EmotionAnalysis) {
        history.removeAll { $0.id == item.id }
    }

    func clearHistory() {
        history.removeAll()
    }

    func reloadFromHistory(_ item: EmotionAnalysis) {
        inputText       = item.inputText
        currentAnalysis = item
        showResults     = true
        selectedTab     = .analyze
    }

    // MARK: - Computed Helpers

    var canAnalyze: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isAnalyzing
    }

    var moodBoardItems: [(label: String, value: String)] {
        guard let a = currentAnalysis else { return [] }
        return [
            ("Language",    a.languageName),
            ("Tone",        a.toneDescription),
            ("Words",       "\(a.wordCount)"),
            ("Characters",  "\(a.charCount)"),
            ("Sentences",   "\(a.sentenceScores.count)"),
            ("Mood Score",  a.scoreDisplay)
        ]
    }
}

// MARK: - AppTab

enum AppTab: String, CaseIterable, Identifiable {
    case analyze = "Analyze"
    case history = "History"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .analyze: return "brain.head.profile"
        case .history: return "clock.arrow.circlepath"
        }
    }
}
