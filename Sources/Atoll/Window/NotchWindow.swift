import AppKit
import SwiftUI

final class NotchWindow {
    private var panel: NSPanel?
    private let sessionManager: SessionManager

    init(sessionManager: SessionManager) {
        self.sessionManager = sessionManager
    }

    func show() {
        guard let screen = NSScreen.main else { return }

        let safeTop = screen.safeAreaInsets.top
        let hasNotch = safeTop > 0
        let screenFrame = screen.frame

        let notchHeight: CGFloat
        let notchWidth: CGFloat

        if hasNotch {
            notchHeight = safeTop
            let visibleFrame = screen.visibleFrame
            let leftGap = visibleFrame.minX - screenFrame.minX
            let rightGap = screenFrame.maxX - visibleFrame.maxX
            let menuBarUsed = leftGap + rightGap
            notchWidth = max(screenFrame.width - menuBarUsed - 40, 180)
        } else {
            notchHeight = 24
            notchWidth = 180
        }

        // Window large enough for all three states (collapsed, expanded list, detail)
        let windowWidth: CGFloat = 480
        let windowHeight: CGFloat = min(screenFrame.height * 0.75, 820)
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

        panel.contentView = hostingView

        panel.orderFrontRegardless()
        self.panel = panel
    }

    func close() {
        panel?.close()
        panel = nil
    }
}
