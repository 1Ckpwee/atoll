import SwiftUI

struct NotchContentView: View {
    @ObservedObject var sessionManager: SessionManager
    let hasNotch: Bool
    let notchWidth: CGFloat
    let notchHeight: CGFloat

    @State private var isExpanded = false
    @State private var isHovering = false

    private var pillWidth: CGFloat {
        if sessionManager.activeSessions.isEmpty {
            return notchWidth + 24
        }
        return notchWidth + 40
    }

    private var pillHeight: CGFloat {
        notchHeight + 4
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(height: 0)

            ZStack(alignment: .top) {
                if isExpanded {
                    expandedView
                        .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
                } else {
                    pillView
                        .transition(.opacity)
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onHover { hovering in
            isHovering = hovering
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                if hovering && !sessionManager.activeSessions.isEmpty {
                    isExpanded = true
                } else if !hovering {
                    isExpanded = false
                }
            }
        }
    }

    // MARK: - Pill View (Collapsed)

    private var pillView: some View {
        HStack(spacing: 6) {
            if sessionManager.activeSessions.isEmpty {
                // Subtle idle state
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 6, height: 6)
            } else {
                ForEach(sessionManager.activeSessions.prefix(5)) { session in
                    sessionDot(for: session)
                }

                if sessionManager.hasWaitingSessions {
                    Text("\(sessionManager.waitingCount)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minWidth: pillWidth, minHeight: pillHeight)
        .background(
            Capsule()
                .fill(Color.black)
                .overlay(
                    Capsule()
                        .strokeBorder(
                            sessionManager.hasWaitingSessions
                                ? Color.orange.opacity(pulseOpacity)
                                : Color.white.opacity(0.08),
                            lineWidth: 1.5
                        )
                )
        )
        .modifier(PulseModifier(isActive: sessionManager.hasWaitingSessions))
    }

    private func sessionDot(for session: AgentSession) -> some View {
        Circle()
            .fill(statusColor(for: session.status))
            .frame(width: 8, height: 8)
            .overlay(
                Circle()
                    .fill(statusColor(for: session.status).opacity(0.5))
                    .frame(width: 14, height: 14)
                    .opacity(session.isWaiting ? 1 : 0)
                    .modifier(PulseModifier(isActive: session.isWaiting))
            )
    }

    // MARK: - Expanded View

    private var expandedView: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Agents")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(sessionManager.activeSessions.count) active")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.horizontal, 16)
            .padding(.top, notchHeight + 8)
            .padding(.bottom, 8)

            Divider()
                .background(Color.white.opacity(0.1))

            // Session list
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(sessionManager.activeSessions) { session in
                        SessionCardView(session: session) {
                            sessionManager.jumpToSession(session)
                            withAnimation(.spring(response: 0.3)) {
                                isExpanded = false
                            }
                        } onDismiss: {
                            withAnimation(.spring(response: 0.3)) {
                                sessionManager.dismissSession(session)
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            }
            .frame(maxHeight: 300)
        }
        .frame(width: 360)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.5), radius: 20, y: 10)
        )
    }

    // MARK: - Helpers

    @State private var pulseOpacity: Double = 0.3

    private func statusColor(for status: AgentSession.Status) -> Color {
        switch status {
        case .running:          return .green
        case .waiting:          return .orange
        case .permissionNeeded: return .yellow
        case .completed:        return .gray
        case .error:            return .red
        }
    }
}

// MARK: - Session Card

struct SessionCardView: View {
    let session: AgentSession
    let onTap: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                // Status indicator
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)

                // Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.projectName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        if let tool = session.toolName {
                            Text(tool)
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.6))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(.white.opacity(0.08))
                                )
                        }

                        if let message = session.lastMessage {
                            Text(message)
                                .font(.system(size: 10))
                                .foregroundStyle(.white.opacity(0.4))
                                .lineLimit(1)
                        }
                    }
                }

                Spacer()

                // Status badge
                if session.isWaiting {
                    Text("WAITING")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule().fill(.orange)
                        )
                }

                // Jump arrow
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(.white.opacity(isHovering ? 0.08 : 0.03))
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
        .contextMenu {
            Button("Dismiss") { onDismiss() }
        }
    }

    @State private var isHovering = false

    private var statusColor: Color {
        switch session.status {
        case .running:          return .green
        case .waiting:          return .orange
        case .permissionNeeded: return .yellow
        case .completed:        return .gray
        case .error:            return .red
        }
    }
}

// MARK: - Pulse Animation Modifier

struct PulseModifier: ViewModifier {
    let isActive: Bool
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isActive && isPulsing ? 1.05 : 1.0)
            .opacity(isActive && isPulsing ? 0.8 : 1.0)
            .onChange(of: isActive) { _, active in
                if active {
                    withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                } else {
                    withAnimation(.easeOut(duration: 0.3)) {
                        isPulsing = false
                    }
                }
            }
            .onAppear {
                if isActive {
                    withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                }
            }
    }
}
