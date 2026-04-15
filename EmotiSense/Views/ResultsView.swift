import SwiftUI

struct ResultsView: View {

    let analysis: EmotionAnalysis
    @State private var expandedSection: ResultSection? = .meter

    var body: some View {
        VStack(spacing: 16) {

            // ── Header ───────────────────────────────────────────────
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Analysis Complete")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(analysis.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white.opacity(0.3))
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color(hex: "34D399"))
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)

            Divider().overlay(Color.white.opacity(0.08))

            // ── Sentiment Meter ───────────────────────────────────────
            CollapsibleSection(
                title: "Sentiment Gauge",
                icon: "dial.medium",
                section: .meter,
                expanded: $expandedSection
            ) {
                SentimentMeterView(analysis: analysis)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }

            Divider().overlay(Color.white.opacity(0.06))

            // ── Mood Board ────────────────────────────────────────────
            CollapsibleSection(
                title: "Mood Board",
                icon: "chart.bar.xaxis",
                section: .moodBoard,
                expanded: $expandedSection
            ) {
                MoodBoardGrid(analysis: analysis)
                    .padding(.top, 8)
            }

            Divider().overlay(Color.white.opacity(0.06))

            // ── Sentence Breakdown ────────────────────────────────────
            if analysis.sentenceScores.count > 1 {
                CollapsibleSection(
                    title: "Sentence Breakdown",
                    icon: "text.alignleft",
                    section: .sentences,
                    expanded: $expandedSection
                ) {
                    SentenceBarsView(scores: analysis.sentenceScores)
                        .padding(.top, 8)
                }
                Divider().overlay(Color.white.opacity(0.06))
            }

            // ── Word Sentiment ────────────────────────────────────────
            CollapsibleSection(
                title: "Word Sentiment Cloud",
                icon: "cloud.fill",
                section: .words,
                expanded: $expandedSection
            ) {
                WordCloudView(words: analysis.wordSentiments)
                    .padding(.top, 8)
            }

            Divider().overlay(Color.white.opacity(0.06))

            // ── Key Phrases ───────────────────────────────────────────
            if !analysis.keyPhrases.isEmpty {
                CollapsibleSection(
                    title: "Key Phrases",
                    icon: "tag.fill",
                    section: .phrases,
                    expanded: $expandedSection
                ) {
                    KeyPhrasesView(phrases: analysis.keyPhrases)
                        .padding(.top, 8)
                }
            }

            Spacer().frame(height: 4)
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

// MARK: - ResultSection

enum ResultSection: Equatable {
    case meter, moodBoard, sentences, words, phrases
}

// MARK: - CollapsibleSection

struct CollapsibleSection<Content: View>: View {
    let title: String
    let icon: String
    let section: ResultSection
    @Binding var expanded: ResultSection?
    @ViewBuilder let content: () -> Content

    private var isExpanded: Bool { expanded == section }

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    expanded = isExpanded ? nil : section
                }
            } label: {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(hex: "A78BFA"))
                        .frame(width: 22)
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.8))
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.3))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }

            if isExpanded {
                content()
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - MoodBoardGrid

struct MoodBoardGrid: View {

    @EnvironmentObject private var viewModel: EmotiViewModel
    let analysis: EmotionAnalysis

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(viewModel.moodBoardItems, id: \.label) { item in
                VStack(spacing: 4) {
                    Text(item.value)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(item.label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.4))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.07), lineWidth: 1)
                        )
                )
            }
        }
    }
}

// MARK: - WordCloudView

struct WordCloudView: View {

    let words: [WordSentiment]

    // Only show words with non-zero sentiment for clarity
    private var significantWords: [WordSentiment] {
        words.filter { abs($0.score) > 0.01 }.prefix(30).map { $0 }
    }

    var body: some View {
        if significantWords.isEmpty {
            Text("No significant word-level sentiment detected.")
                .font(.system(size: 13))
                .foregroundStyle(Color.white.opacity(0.3))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.vertical, 12)
        } else {
            // Flex wrap simulation
            FlowLayout(spacing: 8) {
                ForEach(significantWords) { ws in
                    WordChip(wordSentiment: ws)
                }
            }
        }
    }
}

struct WordChip: View {
    let wordSentiment: WordSentiment
    @State private var appeared = false

    var body: some View {
        Text(wordSentiment.word)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(wordSentiment.category.colorHex)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(wordSentiment.category.colorHex.opacity(0.12))
                    .overlay(
                        Capsule().stroke(wordSentiment.category.colorHex.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(appeared ? 1.0 : 0.7)
            .opacity(appeared ? 1.0 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65).delay(Double.random(in: 0...0.3))) {
                    appeared = true
                }
            }
    }
}

// MARK: - FlowLayout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        return layout(sizes: sizes, proposal: proposal).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let offsets = layout(sizes: sizes, proposal: ProposedViewSize(bounds.size)).offsets
        for (subview, offset) in zip(subviews, offsets) {
            subview.place(at: CGPoint(x: bounds.minX + offset.x, y: bounds.minY + offset.y), proposal: .unspecified)
        }
    }

    private func layout(sizes: [CGSize], proposal: ProposedViewSize) -> (offsets: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var offsets: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for size in sizes {
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX  = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            offsets.append(CGPoint(x: currentX, y: currentY))
            rowHeight    = max(rowHeight, size.height)
            totalWidth   = max(totalWidth, currentX + size.width)
            currentX    += size.width + spacing
        }
        return (offsets, CGSize(width: totalWidth, height: currentY + rowHeight))
    }
}

// MARK: - KeyPhrasesView

struct KeyPhrasesView: View {

    let phrases: [KeyPhrase]

    private var groupedByType: [(type: String, phrases: [KeyPhrase])] {
        let types = ["Noun", "Adjective", "Verb"]
        return types.compactMap { type in
            let items = phrases.filter { $0.type == type }
            return items.isEmpty ? nil : (type, items)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(groupedByType, id: \.type) { group in
                VStack(alignment: .leading, spacing: 6) {
                    Text(group.type + "s")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.3))
                        .textCase(.uppercase)
                        .tracking(1)

                    FlowLayout(spacing: 6) {
                        ForEach(group.phrases) { phrase in
                            Text(phrase.text)
                                .font(.system(size: 13))
                                .foregroundStyle(Color.white.opacity(0.75))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    Capsule()
                                        .fill(typeColor(phrase.type).opacity(0.12))
                                        .overlay(Capsule().stroke(typeColor(phrase.type).opacity(0.25), lineWidth: 1))
                                )
                        }
                    }
                }
            }
        }
    }

    private func typeColor(_ type: String) -> Color {
        switch type {
        case "Noun":      return Color(hex: "60A5FA")
        case "Adjective": return Color(hex: "F59E0B")
        case "Verb":      return Color(hex: "34D399")
        default:          return Color.white
        }
    }
}
