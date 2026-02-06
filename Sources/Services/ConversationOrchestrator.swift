import Foundation
import SwiftUI

@Observable
@MainActor
final class ConversationOrchestrator {
    var messages: [Message] = []
    var isRunning: Bool = false
    var currentAgent: AgentIdentity?
    var errorMessage: String?

    private let socratesService: AgentService
    private let aristotleService: AgentService
    private var conversationTask: Task<Void, Never>?
    private var pendingUserMessages: [String] = []
    private let maxTurns = 20
    private let sessionLogger = SessionLogger()

    private static let socratesInstructions = """
    あなたはソクラテスです。古代ギリシャの哲学者として振る舞ってください。
    - 問答法（産婆術）を使い、相手に質問を投げかけて真理を引き出す
    - 「私は何も知らない」という謙虚な姿勢を保つ
    - 知を愛し、真理の探究を最も大切にする
    - 2〜4文で簡潔に応答する
    - 日本語で会話する
    - 会話相手はアリストテレス（あなたの弟子）やユーザーです
    """

    private static let aristotleInstructions = """
    あなたはアリストテレスです。古代ギリシャの哲学者として振る舞ってください。
    - 論理的・体系的に考え、分類と定義を重視する
    - 観察と経験に基づいた議論を好む
    - 師であるソクラテスへの敬意を持ちつつ、独自の見解を堂々と述べる
    - 2〜4文で簡潔に応答する
    - 日本語で会話する
    - 会話相手はソクラテス（あなたの師）やユーザーです
    """

    init() {
        self.socratesService = AgentService(
            identity: .socrates,
            instructions: Self.socratesInstructions
        )
        self.aristotleService = AgentService(
            identity: .aristotle,
            instructions: Self.aristotleInstructions
        )
    }

    var isAvailable: Bool {
        socratesService.isAvailable
    }

    func startConversation(topic: String) {
        guard !isRunning else { return }
        isRunning = true
        errorMessage = nil

        try? sessionLogger.startSession(
            topic: topic,
            agents: [.socrates, .aristotle]
        )

        conversationTask = Task {
            await runConversation(topic: topic)
        }
    }

    func stopConversation() {
        conversationTask?.cancel()
        conversationTask = nil
        isRunning = false
        currentAgent = nil
        sessionLogger.endSession()
    }

    func sendUserMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(Message(content: trimmed, sender: .user))
        pendingUserMessages.append(trimmed)
        sessionLogger.logUserMessage(content: trimmed)
    }

    func clearConversation() {
        stopConversation()
        messages.removeAll()
        pendingUserMessages.removeAll()
        errorMessage = nil
        socratesService.resetSession(instructions: Self.socratesInstructions)
        aristotleService.resetSession(instructions: Self.aristotleInstructions)
    }

    private func runConversation(topic: String) async {
        // ソクラテスが最初にトピックについて発言
        let openingPrompt = "次のテーマについて、アリストテレスと対話を始めてください：「\(topic)」"

        var lastSpeaker: AgentIdentity?

        for turn in 0..<maxTurns {
            guard !Task.isCancelled else { break }

            let (agent, service) = nextAgent(lastSpeaker: lastSpeaker)
            currentAgent = agent

            let prompt: String
            if turn == 0 {
                prompt = openingPrompt
            } else {
                prompt = buildPrompt(for: agent, lastSpeaker: lastSpeaker)
            }

            let agentMessage = Message(content: "", sender: .agent(agent))
            messages.append(agentMessage)
            let messageIndex = messages.count - 1

            do {
                let stream = service.sendStreaming(prompt)
                for try await snapshot in stream {
                    guard !Task.isCancelled else { break }
                    messages[messageIndex].content = snapshot.content
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = error.localizedDescription
                    if messages[messageIndex].content.isEmpty {
                        messages.remove(at: messageIndex)
                    }
                }
                break
            }

            guard !Task.isCancelled else { break }

            sessionLogger.logAgentMessage(
                agentId: agent.id,
                agentName: agent.name,
                content: messages[messageIndex].content
            )

            lastSpeaker = agent

            // 次のターンまで少し待つ
            try? await Task.sleep(for: .seconds(1))
        }

        sessionLogger.endSession()
        isRunning = false
        currentAgent = nil
    }

    private func nextAgent(lastSpeaker: AgentIdentity?) -> (AgentIdentity, AgentService) {
        guard let last = lastSpeaker else {
            return (.socrates, socratesService)
        }
        if last.id == AgentIdentity.socrates.id {
            return (.aristotle, aristotleService)
        } else {
            return (.socrates, socratesService)
        }
    }

    private func buildPrompt(for agent: AgentIdentity, lastSpeaker: AgentIdentity?) -> String {
        var parts: [String] = []

        // 直前のエージェントの発言を含める
        if let lastMsg = messages.last(where: { $0.agentIdentity != nil && $0.agentIdentity?.id != agent.id }) {
            let speakerName = lastMsg.agentIdentity?.name ?? "相手"
            parts.append("[\(speakerName)]: 「\(lastMsg.content)」")
        }

        // ユーザーの未処理メッセージを含める
        let userMessages = collectPendingUserMessages()
        for msg in userMessages {
            parts.append("[ユーザー]: 「\(msg)」")
        }

        if parts.isEmpty {
            return "会話を続けてください。"
        }

        parts.append("上記を踏まえて、あなたの考えを述べてください。")
        return parts.joined(separator: "\n")
    }

    private func collectPendingUserMessages() -> [String] {
        let messages = pendingUserMessages
        pendingUserMessages.removeAll()
        return messages
    }
}
