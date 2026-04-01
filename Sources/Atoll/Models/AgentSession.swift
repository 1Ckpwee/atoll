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

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case eventType = "event_type"
        case toolName = "tool_name"
        case message
        case projectPath = "project_path"
        case itermSessionId = "iterm_session_id"
        case pid
        case timestamp
    }
}
