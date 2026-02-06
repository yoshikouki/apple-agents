import Foundation

final class SessionLogger: Sendable {
    private let sessionsDirectory: URL
    private let fileHandle: FileHandleBox

    private final class FileHandleBox: @unchecked Sendable {
        private var handle: FileHandle?
        private let lock = NSLock()

        func open(_ url: URL) throws {
            lock.lock()
            defer { lock.unlock() }
            FileManager.default.createFile(atPath: url.path, contents: nil)
            handle = try FileHandle(forWritingTo: url)
            handle?.seekToEndOfFile()
        }

        func write(_ data: Data) {
            lock.lock()
            defer { lock.unlock() }
            handle?.write(data)
        }

        func close() {
            lock.lock()
            defer { lock.unlock() }
            try? handle?.close()
            handle = nil
        }
    }

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser
        self.sessionsDirectory = home.appendingPathComponent(".apple-agents/sessions")
        self.fileHandle = FileHandleBox()
    }

    func startSession(topic: String, agents: [AgentIdentity]) throws {
        try ensureDirectoryExists()

        let now = Date()
        let fileName = Self.formatFileName(from: now)
        let fileURL = sessionsDirectory.appendingPathComponent(fileName)

        try fileHandle.open(fileURL)

        let entry = SessionEntry(
            type: "session",
            topic: topic,
            startedAt: now,
            agents: agents.map(\.id)
        )
        appendLine(entry)
    }

    func logAgentMessage(agentId: String, agentName: String, content: String) {
        let entry = MessageEntry(
            type: "message",
            sender: "agent",
            agentId: agentId,
            agentName: agentName,
            content: content,
            timestamp: Date()
        )
        appendLine(entry)
    }

    func logUserMessage(content: String) {
        let entry = MessageEntry(
            type: "message",
            sender: "user",
            agentId: nil,
            agentName: nil,
            content: content,
            timestamp: Date()
        )
        appendLine(entry)
    }

    func endSession() {
        fileHandle.close()
    }

    // MARK: - Private

    private func ensureDirectoryExists() throws {
        try FileManager.default.createDirectory(
            at: sessionsDirectory,
            withIntermediateDirectories: true
        )
    }

    private func appendLine<T: Encodable>(_ entry: T) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(entry),
              var line = String(data: data, encoding: .utf8) else { return }
        line.append("\n")
        fileHandle.write(Data(line.utf8))
    }

    private static func formatFileName(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH-mm-ss"
        formatter.timeZone = TimeZone.current
        return formatter.string(from: date) + ".jsonl"
    }
}

// MARK: - JSONL Entries

struct SessionEntry: Codable {
    let type: String
    let topic: String
    let startedAt: Date
    let agents: [String]
}

struct MessageEntry: Codable {
    let type: String
    let sender: String
    let agentId: String?
    let agentName: String?
    let content: String
    let timestamp: Date
}
