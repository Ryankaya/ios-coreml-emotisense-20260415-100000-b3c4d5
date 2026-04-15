import SwiftUI

struct ContentView: View {

    @EnvironmentObject private var viewModel: EmotiViewModel

    var body: some View {
        ZStack(alignment: .bottom) {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "0D0D1A"), Color(hex: "12122A")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Tab content
            TabView(selection: $viewModel.selectedTab) {
                AnalyzeTabView()
                    .tag(AppTab.analyze)

                HistoryView()
                    .tag(AppTab.history)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom tab bar
            CustomTabBar()
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @EnvironmentObject private var viewModel: EmotiViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        viewModel.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 22, weight: .medium))
                        Text(tab.rawValue)
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(viewModel.selectedTab == tab
                        ? Color(hex: "A78BFA")
                        : Color.white.opacity(0.4))
                    .scaleEffect(viewModel.selectedTab == tab ? 1.1 : 1.0)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.4), radius: 20, y: -4)
        )
        .padding(.horizontal, 32)
        .padding(.bottom, 8)
    }
}

// MARK: - Analyze Tab

struct AnalyzeTabView: View {
    @EnvironmentObject private var viewModel: EmotiViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 6) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("EmotiSense")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color(hex: "A78BFA"), Color(hex: "60A5FA")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            Text("Powered by Core ML")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.4))
                        }
                        Spacer()
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 28))
                            .foregroundStyle(Color(hex: "A78BFA").opacity(0.8))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // Input card
                InputView()
                    .padding(.horizontal, 16)

                // Results (animated)
                if viewModel.showResults, let analysis = viewModel.currentAnalysis {
                    ResultsView(analysis: analysis)
                        .padding(.horizontal, 16)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                // Bottom spacer for tab bar
                Spacer().frame(height: 100)
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: String) {
        let hex    = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8)  & 0xFF) / 255
        let b = Double( value        & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
