import SwiftUI

@Observable
@MainActor
final class MultiAgentChatViewModel {
    var topicText: String = ""
    var inputText: String = ""

    private let orchestrator = ConversationOrchestrator()

    var messages: [Message] {
        orchestrator.messages
    }

    var isRunning: Bool {
        orchestrator.isRunning
    }

    var currentAgent: AgentIdentity? {
        orchestrator.currentAgent
    }

    var errorMessage: String? {
        get { orchestrator.errorMessage }
        set { orchestrator.errorMessage = newValue }
    }

    var isAvailable: Bool {
        orchestrator.isAvailable
    }

    func startConversation() {
        let topic = topicText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !topic.isEmpty else { return }
        orchestrator.startConversation(topic: topic)
    }

    func stopConversation() {
        orchestrator.stopConversation()
    }

    func sendUserMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        inputText = ""
        orchestrator.sendUserMessage(text)
    }

    func clearConversation() {
        orchestrator.clearConversation()
        topicText = ""
    }
}
