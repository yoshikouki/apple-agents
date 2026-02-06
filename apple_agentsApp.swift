import SwiftUI

@main
struct apple_agentsApp: App {
    @State private var viewModel = MultiAgentChatViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
