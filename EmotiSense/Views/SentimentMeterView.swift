import SwiftUI

// MARK: - SentimentMeterView
// Animated arc gauge showing overall sentiment score from -1 … +1

struct SentimentMeterView: View {

    let analysis: EmotionAnalysis
    @State private var animatedPosition: Double = 0.5

    /// Maps overallScore (-1…+1) to a 0…1 gauge fill.
    private var normalizedScore: Double {
        (analysis.overallScore + 1.0) / 2.0
    }

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                // Track arc
                Arc(startAngle: .degrees(150), endAngle: .degrees(30), clockwise: true)
                    .stroke(Color.white.opacity(0.1), style: StrokeStyle(lineWidth: 14, lineCap: .round))

                // Filled arc (progress)
                Arc(
                    startAngle: .degrees(150),
                    endAngle: .degrees(150 + animatedPosition * 240),
                    clockwise: false
                )
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.95, green: 0.25, blue: 0.30),
                            Color(red: 0.95, green: 0.55, blue: 0.35),
                            Color(red: 0.70, green: 0.70, blue: 0.80),
                            Color(red: 0.40, green: 0.85, blue: 0.60),
                            Color(red: 0.18, green: 0.90, blue: 0.58)
                        ]),
                        center: .center,
                        startAngle: .degrees(150),
                        endAngle: .degrees(390)
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )

                // Center label
                VStack(spacing: 4) {
                    Text(analysis.category.emoji)
                        .font(.system(size: 36))
                    Text(analysis.category.rawValue)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(analysis.category.colorHex)
                    Text(analysis.scoreDisplay)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.5))
                }
                .offset(y: 8)
            }
            .frame(width: 200, height: 140)
            .onAppear {
                withAnimation(.spring(response: 1.0, dampingFraction: 0.6).delay(0.2)) {
                    animatedPosition = normalizedScore
                }
            }
            .onChange(of: analysis.id) { _ in
                animatedPosition = 0.5
                withAnimation(.spring(response: 1.0, dampingFraction: 0.6).delay(0.1)) {
                    animatedPosition = normalizedScore
                }
            }

            // Tick labels
            HStack {
                Text("Negative")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(red: 0.95, green: 0.25, blue: 0.30).opacity(0.7))
                Spacer()
                Text("Neutral")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.white.opacity(0.3))
                Spacer()
                Text("Positive")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(red: 0.18, green: 0.90, blue: 0.58).opacity(0.7))
            }
            .padding(.horizontal, 12)
        }
    }
}

// MARK: - Arc Shape

struct Arc: Shape {
    var startAngle: Angle
    var endAngle: Angle
    var clockwise: Bool

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(startAngle.degrees, endAngle.degrees) }
        set {
            startAngle = .degrees(newValue.first)
            endAngle   = .degrees(newValue.second)
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: rect.width / 2,
            startAngle: startAngle,
            endAngle:   endAngle,
            clockwise:  clockwise
        )
        return path
    }
}

// MARK: - SentenceBarsView

struct SentenceBarsView: View {

    let scores: [Double]
    @State private var animated = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Sentence Breakdown")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.5))
                .textCase(.uppercase)
                .tracking(1)

            ForEach(Array(scores.enumerated()), id: \.offset) { index, score in
                HStack(spacing: 10) {
                    Text("S\(index + 1)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color.white.opacity(0.3))
                        .frame(width: 22, alignment: .leading)

                    // Centered bar
                    GeometryReader { geo in
                        let midX = geo.size.width / 2
                        let fill  = animated ? abs(score) * midX : 0
                        let color = SentimentCategory(score: score).colorHex

                        ZStack(alignment: score >= 0 ? .leading : .trailing) {
                            // Track
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.06))

                            // Fill starting from centre
                            RoundedRectangle(cornerRadius: 4)
                                .fill(color.opacity(0.8))
                                .frame(width: fill)
                                .offset(x: score >= 0 ? midX : midX - fill)
                        }

                        // Centre line
                        Rectangle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 1)
                            .offset(x: midX)
                    }
                    .frame(height: 8)

                    Text(score >= 0 ? "+\(String(format: "%.2f", score))" : String(format: "%.2f", score))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(SentimentCategory(score: score).colorHex)
                        .frame(width: 46, alignment: .trailing)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.3)) {
                animated = true
            }
        }
    }
}
