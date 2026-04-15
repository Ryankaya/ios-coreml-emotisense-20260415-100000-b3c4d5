import SwiftUI

struct HistoryView: View {

    @EnvironmentObject private var viewModel: EmotiViewModel
    @State private var showClearConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("History")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("\(viewModel.history.count) analyses")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.white.opacity(0.4))
                }
                Spacer()

                if !viewModel.history.isEmpty {
                    Button {
                        showClearConfirm = true
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color(hex: "F87171").opacity(0.8))
                            .padding(10)
                            .background(
                                Circle().fill(Color(hex: "F87171").opacity(0.12))
                            )
                    }
                    .confirmationDialog(
                        "Clear all history?",
                        isPresented: $showClearConfirm,
                        titleVisibility: .visible
                    ) {
                        Button("Clear All", role: .destructive) {
                            withAnimation { viewModel.clearHistory() }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)

            if viewModel.history.isEmpty {
                EmptyHistoryView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.history) { item in
                            HistoryCard(analysis: item)
                                .onTapGesture {
                                    viewModel.reloadFromHistory(item)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        withAnimation { viewModel.deleteHistoryItem(item) }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
    }
}

// MARK: - HistoryCard

struct HistoryCard: View {

    let analysis: EmotionAnalysis

    var body: some View {
        HStack(spacing: 14) {
            // Emoji
            Text(analysis.category.emoji)
                .font(.system(size: 30))
                .frame(width: 52, height: 52)
                .background(
                    Circle().fill(analysis.category.colorHex.opacity(0.12))
                )

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(analysis.inputText)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.white.opacity(0.8))
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Label(analysis.category.rawValue, systemImage: "waveform")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(analysis.category.colorHex)

                    Text("•")
                        .foregroundStyle(Color.white.opacity(0.2))

                    Text(analysis.languageName)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.white.opacity(0.4))

                    Spacer()

                    Text(analysis.timestamp, style: .relative)
                        .font(.system(size: 10))
                        .foregroundStyle(Color.white.opacity(0.3))
                }
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.2))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
    }
}

// MARK: - Empty State

struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 52))
                .foregroundStyle(Color.white.opacity(0.15))
            Text("No analyses yet")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.4))
            Text("Run your first analysis in the Analyze tab\nand results will appear here.")
                .font(.system(size: 14))
                .foregroundStyle(Color.white.opacity(0.25))
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.bottom, 100)
    }
}
