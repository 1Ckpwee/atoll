import Foundation

struct AgentSession: Identifiable, Codable, Equatable {
    let id: String                    // Claude Code session ID
    var status: Status
    var projectPath: String           // working directory
    var toolName: String?             // current/last tool
    var lastMessage: String?          // last notification or tool description
    var itermSessionId: String?       // ITERM_SESSION_ID for jumping
    var pid: Int?                     // Claude Code process PID
    var updatedAt: Date

    // Rich display fields (optional for backward compat)
    var model: String?                // e.g. "Opus 4.6"
    var contextPercent: Double?       // 0.0–1.0 context usage
    var userMessage: String?          // last user input
    var taskDescription: String?      // current task/prompt description
    var terminal: String?             // terminal app (Ghostty, iTerm2, etc.)

    var projectName: String {
        (projectPath as NSString).lastPathComponent
    }

    var isWaiting: Bool {
        status == .waiting || status == .permissionNeeded
    }

    enum Status: String, Codable {
        case running            // actively working
        case waiting            // waiting for user input
        case permissionNeeded   // needs tool approval
        case completed          // finished
        case error              // errored out
    }
}

struct HookEvent: Codable {
    let sessionId: String
    let eventType: String           // pre_tool_use, post_tool_use, notification, stop
    let toolName: String?
    let message: String?
    let projectPath: String?
    let itermSessionId: String?
    let pid: Int?
    let timestamp: String
    let model: String?
    let contextPercent: Double?
    let userMessage: String?
    let taskDescription: String?
    let terminal: String?

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case eventType = "event_type"
        case toolName = "tool_name"
        case message
        case projectPath = "project_path"
        case itermSessionId = "iterm_session_id"
        case pid
        case timestamp
        case model
        case contextPercent = "context_percent"
        case userMessage = "user_message"
        case taskDescription = "task_description"
        case terminal
    }
}

// MARK: - Date Helpers

extension Date {
    var timeAgoShort: String {
        let seconds = -self.timeIntervalSinceNow
        if seconds < 60 { return "<1m" }
        let minutes = Int(seconds / 60)
        if minutes < 60 { return "\(minutes)m" }
        let hours = Int(minutes / 60)
        if hours < 24 { return "\(hours)h" }
        let days = Int(hours / 24)
        return "\(days)d"
    }
}
