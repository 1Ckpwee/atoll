import Foundation
import Combine

final class SessionManager: ObservableObject {
    @Published var sessions: [AgentSession] = []

    var hasWaitingSessions: Bool {
        sessions.contains { $0.isWaiting }
    }

    var waitingCount: Int {
        sessions.filter { $0.isWaiting }.count
    }

    var activeSessions: [AgentSession] {
        sessions.filter { $0.status != .completed }
    }

    private let sessionsDir: String
    private var fileWatcher: FileWatcher?
    private var cleanupTimer: Timer?
    private let decoder = JSONDecoder()

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        self.sessionsDir = "\(home)/.atoll/sessions"

        try? FileManager.default.createDirectory(
            atPath: sessionsDir,
            withIntermediateDirectories: true
        )

        decoder.dateDecodingStrategy = .iso8601

        fileWatcher = FileWatcher(directoryPath: sessionsDir) { [weak self] in
            self?.reload()
        }

        // Periodically clean up dead sessions (every 5 seconds)
        cleanupTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            self?.cleanupDeadSessions()
        }

        reload()
    }

    deinit {
        cleanupTimer?.invalidate()
    }

    func reload() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(atPath: sessionsDir) else { return }

        var loaded: [AgentSession] = []
        for file in files where file.hasSuffix(".json") {
            let path = "\(sessionsDir)/\(file)"
            guard let data = fm.contents(atPath: path) else { continue }
            guard let session = try? decoder.decode(AgentSession.self, from: data) else { continue }
            loaded.append(session)
        }

        // Sort: waiting first, then by update time (newest first)
        loaded.sort { a, b in
            if a.isWaiting != b.isWaiting { return a.isWaiting }
            return a.updatedAt > b.updatedAt
        }

        let oldWaitingIds = Set(sessions.filter { $0.isWaiting }.map { $0.id })
        let newWaitingIds = Set(loaded.filter { $0.isWaiting }.map { $0.id })
        let freshWaiting = newWaitingIds.subtracting(oldWaitingIds)

        sessions = loaded

        // Play sound for newly waiting sessions
        if !freshWaiting.isEmpty {
            SoundManager.shared.playAttention()
        }
    }

    func jumpToSession(_ session: AgentSession) {
        if let itermId = session.itermSessionId, !itermId.isEmpty {
            iTerm2Bridge.jumpToSession(itermSessionId: itermId)
        } else {
            iTerm2Bridge.jumpToProject(path: session.projectPath)
        }
    }

    func dismissSession(_ session: AgentSession) {
        let path = "\(sessionsDir)/\(session.id).json"
        try? FileManager.default.removeItem(atPath: path)
        reload()
    }

    private func cleanupDeadSessions() {
        var changed = false
        for session in sessions {
            guard let pid = session.pid else { continue }
            if !isProcessRunning(pid: pid) {
                let path = "\(sessionsDir)/\(session.id).json"
                try? FileManager.default.removeItem(atPath: path)
                changed = true
            }
        }
        if changed { reload() }
    }

    private func isProcessRunning(pid: Int) -> Bool {
        kill(Int32(pid), 0) == 0
    }
}
