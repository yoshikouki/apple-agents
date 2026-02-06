import Foundation
import SwiftUI

struct AgentIdentity: Sendable, Equatable {
    let id: String
    let name: String
    let color: Color

    static let socrates = AgentIdentity(
        id: "socrates",
        name: "ソクラテス",
        color: .teal
    )

    static let aristotle = AgentIdentity(
        id: "aristotle",
        name: "アリストテレス",
        color: .purple
    )
}

struct Message: Identifiable, Sendable {
    let id: UUID
    var content: String
    let sender: Sender
    let timestamp: Date

    enum Sender: Sendable {
        case user
        case agent(AgentIdentity)
    }

    init(id: UUID = UUID(), content: String, sender: Sender, timestamp: Date = Date()) {
        self.id = id
        self.content = content
        self.sender = sender
        self.timestamp = timestamp
    }

    var isUser: Bool {
        if case .user = sender { return true }
        return false
    }

    var agentIdentity: AgentIdentity? {
        if case .agent(let identity) = sender { return identity }
        return nil
    }
}
