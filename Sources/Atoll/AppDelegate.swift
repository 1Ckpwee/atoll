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
            button.image = makePixelIcon()
            button.image?.isTemplate = true
        }

        let menu = NSMenu()
        let header = NSMenuItem(title: ">_ ATOLL", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        let testItem = NSMenuItem(title: "[T] Test Notification", action: #selector(sendTestNotification), keyEquivalent: "t")
        testItem.target = self
        menu.addItem(testItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "[Q] Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem?.menu = menu
    }

    private func makePixelIcon() -> NSImage {
        let size: CGFloat = 18
        let img = NSImage(size: NSSize(width: size, height: size))
        img.lockFocus()

        let pixels: [(Int, Int)] = [
            (1,0),(2,0),
            (0,1),(3,1),
            (0,2),(1,2),(2,2),(3,2),
            (0,3),(3,3),
            (0,4),(3,4),
        ]
        let px: CGFloat = size / 5.0
        let color = NSColor.white

        for (col, row) in pixels {
            let rect = NSRect(
                x: CGFloat(col) * px + px * 0.5,
                y: size - CGFloat(row + 1) * px - px * 0.1,
                width: px,
                height: px
            )
            color.setFill()
            rect.fill()
        }

        img.unlockFocus()
        return img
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
            updatedAt: Date(),
            model: "Opus 4.6 (1M context)",
            contextPercent: 0.12,
            userMessage: "请检查一下最新的数据...",
            taskDescription: "检查最新的数据并修复问题",
            terminal: "ghostty"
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
