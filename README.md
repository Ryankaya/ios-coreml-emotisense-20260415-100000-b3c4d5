# EmotiSense

**On-device emotion & sentiment intelligence powered by Apple Core ML.**

EmotiSense analyses the emotional tone of any text entirely on-device using Apple's built-in Core ML natural language models — no network request, no API key, no third-party dependency.

---

## Feature: Core ML + Natural Language Framework

iOS ships with powerful on-device machine learning models surfaced through the `NaturalLanguage` framework.  EmotiSense exploits three of them:

| API | What it does |
|-----|-------------|
| `NLTagger(tagSchemes: [.sentimentScore])` | Returns a sentiment score (`-1.0 … +1.0`) at paragraph, sentence, and word level via an embedded Core ML model |
| `NLLanguageRecognizer` | Identifies the dominant language of the input text using a Core ML classifier |
| `NLTagger(tagSchemes: [.lexicalClass])` | Tags each token as noun, verb, adjective, etc. to extract key phrases |

All inference runs synchronously in a `Task.detached` block — zero UI blocking.

---

## Architecture: MVVM

```
EmotiSense/
├── Models/
│   └── EmotionAnalysis.swift      – value-type data model (Codable structs + enums)
├── Services/
│   └── CoreMLAnalysisService.swift – encapsulates all NL/CoreML calls
├── ViewModels/
│   └── EmotiViewModel.swift       – @MainActor ObservableObject, zero UIKit
└── Views/
    ├── ContentView.swift           – root navigation + custom tab bar
    ├── InputView.swift             – text entry + example prompts
    ├── ResultsView.swift           – collapsible results accordion
    ├── SentimentMeterView.swift    – animated arc gauge + sentence bars
    └── HistoryView.swift           – swipeable analysis history
```

**Rules enforced:**
- Models: pure value types, `Codable`, no UI imports.
- ViewModel: `@MainActor`, `@Published`, all async work via structured concurrency.
- Views: SwiftUI only, no business logic, bind to ViewModel exclusively.

---

## Screenshots / Features

- **Animated arc gauge** — smoothly springs to the computed sentiment score.
- **Sentence-level breakdown** — centred bidirectional bars, one per sentence.
- **Word sentiment cloud** — colour-coded chips for every emotionally charged token.
- **Key phrases** — nouns, verbs, adjectives extracted and grouped.
- **Mood board** — at-a-glance stats: language, tone, word count, score.
- **Example prompts** — one-tap sample texts covering the full sentiment spectrum.
- **History** — persistent in-memory list, swipe-to-delete, tap to reload.
- **Fully offline** — no camera, microphone, or network permission required.

---

## Apple Documentation References

1. **NLTagger — Sentiment Analysis**  
   https://developer.apple.com/documentation/naturallanguage/nltagger

2. **Analysing Sentiment With the Natural Language Framework**  
   https://developer.apple.com/documentation/naturallanguage/performing_sentiment_analysis_of_natural_language_text

3. **NLLanguageRecognizer**  
   https://developer.apple.com/documentation/naturallanguage/nllanguagerecognizer

4. **Core ML — Overview**  
   https://developer.apple.com/documentation/coreml

5. **NLTagger — lexicalClass tag scheme**  
   https://developer.apple.com/documentation/naturallanguage/nltagger/tagscheme/lexicalclass

---

## Requirements

| Requirement | Value |
|------------|-------|
| iOS         | 16.2+ |
| Xcode       | 15.0+ |
| Swift       | 5.9   |
| Permissions | None  |

---

## Build

```bash
# Install XcodeGen if needed
brew install xcodegen

# Re-generate the .xcodeproj (already committed)
xcodegen generate

# Open in Xcode
open EmotiSense.xcodeproj
```

Select any simulator or device running iOS 16.2+ and press **Run**.

---

*Generated 2026-04-15 · iOS Automation Series · Feature: Core ML / NaturalLanguage*
