import SwiftUI

struct MultiAgentChatView: View {
    @Bindable var viewModel: MultiAgentChatViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                messageList
                Divider()
                if let error = viewModel.errorMessage {
                    errorBanner(error)
                }
                controlArea
                Divider()
                inputArea
            }
            .navigationTitle("哲学対話")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    availabilityIndicator
                }
                ToolbarItem(placement: .automatic) {
                    Button("クリア") {
                        viewModel.clearConversation()
                    }
                }
            }
            .frame(minWidth: 480, minHeight: 400)
        }
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.messages) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.count) {
                if let lastMessage = viewModel.messages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var controlArea: some View {
        HStack(spacing: 8) {
            if viewModel.isRunning {
                if let agent = viewModel.currentAgent {
                    HStack(spacing: 6) {
                        ProgressView()
                            .controlSize(.small)
                        Text("\(agent.name) が考え中...")
                            .font(.caption)
                            .foregroundStyle(agent.color)
                    }
                }
                Spacer()
                Button("停止") {
                    viewModel.stopConversation()
                }
                .buttonStyle(.bordered)
            } else {
                TextField("対話のテーマを入力...", text: $viewModel.topicText)
                    .textFieldStyle(.plain)
                    .padding(8)
                    .background(Color(.textBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .onSubmit {
                        viewModel.startConversation()
                    }

                Button("開始") {
                    viewModel.startConversation()
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.topicText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(12)
    }

    private var inputArea: some View {
        HStack(spacing: 8) {
            TextField("会話に参加する...", text: $viewModel.inputText)
                .textFieldStyle(.plain)
                .padding(8)
                .background(Color(.textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .onSubmit {
                    viewModel.sendUserMessage()
                }

            Button {
                viewModel.sendUserMessage()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(12)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                viewModel.errorMessage = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.yellow.opacity(0.1))
    }

    private var availabilityIndicator: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(viewModel.isAvailable ? .green : .red)
                .frame(width: 8, height: 8)
            Text(viewModel.isAvailable ? "利用可能" : "利用不可")
                .font(.caption)
        }
    }
}
