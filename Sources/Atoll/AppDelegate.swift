import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var notchWindow: NotchWindow?
    private var sessionManager: SessionManager?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let manager = SessionManager()
        self.sessionManager = manager

        // Create the notch overlay window
        let window = NotchWindow(sessionManager: manager)
        window.show()
        self.notchWindow = window

        // Also add a minimal status bar item for quit access
        setupStatusItem()

        print("[Atoll] Running — watching ~/.atoll/sessions/")
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "sparkle", accessibilityDescription: "Atoll")
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Atoll", action: nil, keyEquivalent: "")
        menu.addItem(.separator())

        let testItem = NSMenuItem(title: "Send Test Notification", action: #selector(sendTestNotification), keyEquivalent: "t")
        testItem.target = self
        menu.addItem(testItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }

    @objc private func sendTestNotification() {
        // Write a test session file to demo the UI
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let sessionsDir = "\(home)/.atoll/sessions"
        try? FileManager.default.createDirectory(atPath: sessionsDir, withIntermediateDirectories: true)

        let testSession = AgentSession(
            id: "test-\(UUID().uuidString.prefix(8))",
            status: .waiting,
            projectPath: "/Users/demo/my-project",
            toolName: "Bash",
            lastMessage: "Run: npm install (test notification)",
            itermSessionId: nil,
            pid: nil,
            updatedAt: Date()
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted

        if let data = try? encoder.encode(testSession) {
            let path = "\(sessionsDir)/\(testSession.id).json"
            try? data.write(to: URL(fileURLWithPath: path))
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
