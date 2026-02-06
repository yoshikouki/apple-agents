import Foundation
import FoundationModels

@Observable
final class AgentService {
    let identity: AgentIdentity
    private var session: LanguageModelSession

    var isAvailable: Bool {
        SystemLanguageModel.default.isAvailable
    }

    init(identity: AgentIdentity, instructions: String) {
        self.identity = identity
        self.session = LanguageModelSession(instructions: instructions)
    }

    func sendStreaming(_ text: String) -> LanguageModelSession.ResponseStream<String> {
        session.streamResponse(to: text)
    }

    func send(_ text: String) async throws -> String {
        let response = try await session.respond(to: text)
        return response.content
    }

    func resetSession(instructions: String) {
        self.session = LanguageModelSession(instructions: instructions)
    }
}
