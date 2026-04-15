import SwiftUI

@main
struct EmotiSenseApp: App {

    @StateObject private var viewModel = EmotiViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}
