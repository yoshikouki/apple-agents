import SwiftUI

struct ContentView: View {
    @Bindable var viewModel: MultiAgentChatViewModel

    var body: some View {
        MultiAgentChatView(viewModel: viewModel)
    }
}
