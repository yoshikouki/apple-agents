import SwiftUI

struct MessageBubbleView: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                if let identity = message.agentIdentity {
                    Text(identity.name)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(identity.color)
                }

                Text(message.content)
                    .textSelection(.enabled)
                    .padding(12)
                    .background(bubbleBackground)
                    .foregroundStyle(bubbleForeground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: 500, alignment: message.isUser ? .trailing : .leading)

            if !message.isUser {
                Spacer()
            }
        }
    }

    private var bubbleBackground: Color {
        switch message.sender {
        case .user:
            .accentColor
        case .agent(let identity):
            identity.color.opacity(0.15)
        }
    }

    private var bubbleForeground: Color {
        switch message.sender {
        case .user:
            .white
        case .agent:
            .primary
        }
    }
}
