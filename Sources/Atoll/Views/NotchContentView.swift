import SwiftUI

// MARK: - Main Content View

struct NotchContentView: View {
    @ObservedObject var sessionManager: SessionManager
    let hasNotch: Bool
    let notchWidth: CGFloat
    let notchHeight: CGFloat

    @State private var isExpanded = false
    @State private var isHoveringPill = false
    @State private var frameCount: Int = 0

    private let pillInset: CGFloat = 6

    private var pillHeight: CGFloat {
        hasNotch ? notchHeight - pillInset * 2 : 22
    }

    private var activeSessions: [AgentSession] {
        sessionManager.activeSessions
    }

    private var primarySession: AgentSession? {
        activeSessions.first
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            // Pill — always at top
            pillView
                .padding(.top, hasNotch ? pillInset : 1)
                .zIndex(1)
                .onTapGesture {
                    guard !activeSessions.isEmpty else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                        isExpanded.toggle()
                    }
                }
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isHoveringPill = hovering
                    }
                }

            // Bubble panel
            if isExpanded {
                expandedBubble
                    .transition(
                        .scale(scale: 0.3, anchor: .top)
                        .combined(with: .opacity)
                    )
                    .zIndex(0)
            }

            Spacer()
                .allowsHitTesting(false)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(.spring(response: 0.4, dampingFraction: 0.78), value: isExpanded)
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                frameCount += 1
            }
        }
    }

    // MARK: - Pill View (Collapsed)

    private var pillView: some View {
        HStack(spacing: 6) {
            if activeSessions.isEmpty {
                BlinkingCursor()
                Text("IDLE")
                    .pixelFont(8)
                    .foregroundStyle(Pixel.dimWhite.opacity(0.4))
            } else {
                // Creature sprites for each session (colored by status)
                ForEach(Array(activeSessions.prefix(5).enumerated()), id: \.element.id) { _, session in
                    PixelSprite(
                        Pixel.creatureSprite,
                        color: Pixel.statusColor(session.status),
                        pixelSize: 2
                    )
                    .pixelBlink(when: session.isWaiting)
                }

                // Status bar
                Rectangle()
                    .fill(sessionManager.hasWaitingSessions ? Pixel.orange : Pixel.green)
                    .frame(width: 3, height: max(pillHeight - 8, 6))
                    .pixelBlink(when: sessionManager.hasWaitingSessions)

                Spacer()

                // Instance count
                Text("\(activeSessions.count)")
                    .pixelFont(10)
                    .foregroundStyle(Pixel.brightWhite)
            }
        }
        .padding(.horizontal, 10)
        .frame(minWidth: activeSessions.isEmpty ? 120 : 160, maxHeight: pillHeight)
        .background(
            RoundedRectangle(cornerRadius: hasNotch ? 0 : 6)
                .fill(Pixel.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: hasNotch ? 0 : 6)
                        .strokeBorder(
                            isHoveringPill
                                ? Pixel.borderHi
                                : (sessionManager.hasWaitingSessions ? Pixel.orange.opacity(0.5) : Pixel.border),
                            lineWidth: 1
                        )
                )
        )
        .overlay(ScanlineOverlay(lineSpacing: 2, opacity: 0.04))
        .contentShape(Rectangle())
        .pixelBlink(when: sessionManager.hasWaitingSessions)
    }

    // MARK: - Expanded Bubble

    private var expandedBubble: some View {
        VStack(spacing: 0) {
            // Header
            bubbleHeader
            PixelDivider(Pixel.borderHi)
                .padding(.horizontal, 10)

            // Session list
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 4) {
                    ForEach(activeSessions) { session in
                        SessionCard(session: session) {
                            // Jump to iTerm2 directly
                            sessionManager.jumpToSession(session)
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                isExpanded = false
                            }
                        } onDismiss: {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                sessionManager.dismissSession(session)
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 360)

            // Footer
            bubbleFooter
        }
        .frame(width: 400)
        .background(Pixel.bgPanel)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Pixel.borderHi.opacity(0.7), lineWidth: 1)
        )
        .overlay(ScanlineOverlay(lineSpacing: 3, opacity: 0.03))
        .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
        .padding(.top, 4)
    }

    private var bubbleHeader: some View {
        HStack(spacing: 6) {
            if let session = primarySession {
                Circle()
                    .fill(Pixel.statusColor(session.status))
                    .frame(width: 6, height: 6)

                Text("Claude")
                    .pixelFont(10)
                    .foregroundStyle(Pixel.brightWhite)

                if let model = session.model {
                    Text(model)
                        .pixelFont(8)
                        .foregroundStyle(Pixel.dimWhite)
                }

                if let pct = session.contextPercent {
                    ContextMiniBar(percent: pct)

                    Text("\(Int(pct * 100))%")
                        .pixelFont(8)
                        .foregroundStyle(pct > 0.7 ? Pixel.red : Pixel.dimWhite)
                }
            } else {
                Text(">_ AGENTS")
                    .pixelFont(10)
                    .foregroundStyle(Pixel.green)
            }

            Spacer()

            Text("\(activeSessions.count)")
                .pixelFont(11)
                .foregroundStyle(Pixel.brightWhite)

            Image(systemName: "gearshape")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Pixel.dimWhite.opacity(0.4))
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var bubbleFooter: some View {
        HStack(spacing: 4) {
            Text("SYS OK")
                .pixelFont(8)
                .foregroundStyle(Pixel.green.opacity(0.5))
            Spacer()
            Text("F:\(frameCount)")
                .pixelFont(8)
                .foregroundStyle(Pixel.dimWhite.opacity(0.25))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
    }
}

// MARK: - Session Card

struct SessionCard: View {
    let session: AgentSession
    let onTap: () -> Void
    let onDismiss: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                // Row 1: Status dot + project · task
                HStack(spacing: 6) {
                    PixelSprite(
                        Pixel.creatureSprite,
                        color: Pixel.statusColor(session.status),
                        pixelSize: 2.5
                    )
                    .pixelBlink(when: session.isWaiting)

                    Rectangle()
                        .fill(Pixel.statusColor(session.status))
                        .frame(width: 3, height: 12)
                        .pixelBlink(when: session.isWaiting)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 0) {
                            Text(session.projectName)
                                .pixelFont(10)
                                .foregroundStyle(Pixel.brightWhite)

                            if let task = session.taskDescription ?? session.lastMessage {
                                Text(" · ")
                                    .pixelFont(10)
                                    .foregroundStyle(Pixel.dimWhite.opacity(0.3))
                                Text(task)
                                    .pixelFont(9)
                                    .foregroundStyle(Pixel.dimWhite.opacity(0.6))
                                    .lineLimit(1)
                            }
                        }

                        // Tags row
                        HStack(spacing: 4) {
                            TagPill(text: "Claude")
                            if let term = session.terminal, !term.isEmpty {
                                TagPill(text: formatTerminal(term))
                            }
                            TagPill(text: session.updatedAt.timeAgoShort,
                                    color: Pixel.dimWhite.opacity(0.5))

                            Spacer()
                        }
                    }
                }

                // Row 2: Message preview
                if let userMsg = session.userMessage ?? session.lastMessage {
                    Text("You: \(userMsg)")
                        .pixelFont(9)
                        .foregroundStyle(Pixel.brightWhite.opacity(0.65))
                        .lineLimit(1)
                        .padding(.leading, 26)
                }

                // Row 3: Response / tool preview
                if session.toolName != nil || session.lastMessage != nil {
                    let preview = session.lastMessage ?? session.toolName ?? ""
                    if !preview.isEmpty {
                        Text("  \(preview)")
                            .pixelFont(8)
                            .foregroundStyle(Pixel.dimWhite.opacity(0.4))
                            .lineLimit(2)
                            .padding(.leading, 26)
                    }
                }

                // Running progress
                if session.status == .running {
                    PixelProgressBar(
                        progress: runningProgress,
                        color: Pixel.green,
                        height: 2
                    )
                    .padding(.leading, 26)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isHovering ? Pixel.bgCard.opacity(0.7) : Pixel.bgCard.opacity(0.25))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        isHovering ? Pixel.borderHi : Pixel.border.opacity(0.2),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.08)) {
                isHovering = hovering
            }
        }
        .contextMenu {
            Button("Dismiss") { onDismiss() }
        }
    }

    private var runningProgress: Double {
        let elapsed = Date().timeIntervalSince(session.updatedAt)
        let cycle = elapsed.truncatingRemainder(dividingBy: 3.0)
        return cycle / 3.0
    }

    private func formatTerminal(_ name: String) -> String {
        switch name.lowercased() {
        case "iterm.app", "iterm2": return "iTerm2"
        case "ghostty": return "Ghostty"
        case "apple_terminal": return "Terminal"
        case "wezterm-gui": return "WezTerm"
        default: return name
        }
    }
}
