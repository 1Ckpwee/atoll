import AppKit
import SwiftUI

final class NotchWindow {
    private var panel: NSPanel?
    private let sessionManager: SessionManager

    // Notch dimensions (logical points, MacBook Pro 14"/16")
    private let notchWidth: CGFloat = 200
    private let notchHeight: CGFloat = 32
    private let pillPadding: CGFloat = 12
    private let expandedWidth: CGFloat = 380
    private let expandedHeight: CGFloat = 420

    init(sessionManager: SessionManager) {
        self.sessionManager = sessionManager
    }

    func show() {
        guard let screen = NSScreen.main else { return }

        let hasNotch = screen.safeAreaInsets.top > 0
        let screenFrame = screen.frame

        // Window covers the notch area + expanded space below
        let windowWidth = expandedWidth
        let windowHeight = expandedHeight
        let x = screenFrame.midX - windowWidth / 2
        let y = screenFrame.maxY - windowHeight

        let panel = NSPanel(
            contentRect: NSRect(x: x, y: y, width: windowWidth, height: windowHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        panel.level = .statusBar + 1
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovableByWindowBackground = false
        panel.hidesOnDeactivate = false

        let contentView = NotchContentView(
            sessionManager: sessionManager,
            hasNotch: hasNotch,
            notchWidth: notchWidth,
            notchHeight: notchHeight
        )

        let hostingView = NSHostingView(rootView: contentView)
        hostingView.frame = panel.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]

        // Make hosting view background transparent
        panel.contentView = hostingView

        panel.orderFrontRegardless()
        self.panel = panel
    }

    func close() {
        panel?.close()
        panel = nil
    }
}
