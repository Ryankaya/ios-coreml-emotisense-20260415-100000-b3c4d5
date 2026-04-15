import SwiftUI

struct InputView: View {

    @EnvironmentObject private var viewModel: EmotiViewModel
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // Text editor card
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isFocused
                                    ? Color(hex: "A78BFA").opacity(0.6)
                                    : Color.white.opacity(0.08),
                                lineWidth: 1.5
                            )
                    )

                if viewModel.inputText.isEmpty {
                    Text("Type or paste any text to analyse its emotion…")
                        .foregroundStyle(Color.white.opacity(0.25))
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $viewModel.inputText)
                    .focused($isFocused)
                    .font(.system(size: 16))
                    .foregroundStyle(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 130, maxHeight: 200)
                    .padding(12)
            }

            // Character counter + clear
            HStack {
                Text("\(viewModel.inputText.count) characters")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.white.opacity(0.3))

                Spacer()

                if !viewModel.inputText.isEmpty {
                    Button(action: { viewModel.clearInput() }) {
                        Label("Clear", systemImage: "xmark.circle.fill")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 4)

            // Error message
            if let error = viewModel.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: "F87171"))
                    .padding(.horizontal, 4)
            }

            // Analyse button
            Button(action: {
                isFocused = false
                viewModel.analyze()
            }) {
                ZStack {
                    if viewModel.isAnalyzing {
                        HStack(spacing: 10) {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.9)
                            Text("Analysing with Core ML…")
                                .font(.system(size: 16, weight: .semibold))
                        }
                    } else {
                        Label("Analyse Emotion", systemImage: "sparkles")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    viewModel.canAnalyze
                        ? LinearGradient(
                            colors: [Color(hex: "7C3AED"), Color(hex: "3B82F6")],
                            startPoint: .leading,
                            endPoint: .trailing
                          )
                        : LinearGradient(
                            colors: [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .leading,
                            endPoint: .trailing
                          )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(
                    color: viewModel.canAnalyze
                        ? Color(hex: "7C3AED").opacity(0.4)
                        : .clear,
                    radius: 12, y: 4
                )
            }
            .disabled(!viewModel.canAnalyze)
            .animation(.easeInOut(duration: 0.2), value: viewModel.canAnalyze)

            // Example prompts
            VStack(alignment: .leading, spacing: 10) {
                Text("Try an example")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.3))
                    .textCase(.uppercase)
                    .tracking(1)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(viewModel.examplePrompts.enumerated()), id: \.offset) { _, prompt in
                            Button {
                                viewModel.loadExample(prompt)
                            } label: {
                                Text(prompt.prefix(40) + "…")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.white.opacity(0.6))
                                    .lineLimit(1)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(Color.white.opacity(0.07))
                                            .overlay(Capsule().stroke(Color.white.opacity(0.1), lineWidth: 1))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.07), lineWidth: 1)
                )
        )
    }
}
