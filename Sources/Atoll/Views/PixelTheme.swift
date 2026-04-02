import SwiftUI

// MARK: - Pixel Art Color Palette

enum Pixel {
    static let grid: CGFloat = 4

    // CRT-inspired palette
    static let bg        = Color(hex: 0x0D0D0D)
    static let bgPanel   = Color(hex: 0x1A1A2E)
    static let bgCard    = Color(hex: 0x16213E)

    static let green     = Color(hex: 0x00FF41)
    static let orange    = Color(hex: 0xFFA500)
    static let yellow    = Color(hex: 0xFFFF00)
    static let red       = Color(hex: 0xFF0040)
    static let cyan      = Color(hex: 0x00FFFF)
    static let magenta   = Color(hex: 0xFF00FF)
    static let dimWhite  = Color(hex: 0x8892B0)
    static let brightWhite = Color(hex: 0xCCD6F6)

    static let border    = Color(hex: 0x2A2A4A)
    static let borderHi  = Color(hex: 0x4A4A8A)

    static func statusColor(_ status: AgentSession.Status) -> Color {
        switch status {
        case .running:          return green
        case .waiting:          return orange
        case .permissionNeeded: return yellow
        case .completed:        return dimWhite
        case .error:            return red
        }
    }

    static func statusLabel(_ status: AgentSession.Status) -> String {
        switch status {
        case .running:          return "RUN"
        case .waiting:          return "WAIT"
        case .permissionNeeded: return "PERM"
        case .completed:        return "DONE"
        case .error:            return "ERR!"
        }
    }

    // Universal creature sprite — used for all sessions, colored by status
    static let creatureSprite: [[Int]] = [
        [0,0,1,1,0,0],
        [0,1,1,1,1,0],
        [1,1,0,0,1,1],
        [1,1,1,1,1,1],
        [0,1,0,0,1,0],
        [1,0,1,1,0,1],
    ]

    static func statusSprite(_ status: AgentSession.Status) -> [[Int]] {
        // All states use the creature; color differentiates status
        return creatureSprite
    }
}

// MARK: - Color Hex Initializer

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Pixel Font Modifier

struct PixelFont: ViewModifier {
    let size: CGFloat

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: .bold, design: .monospaced))
    }
}

extension View {
    func pixelFont(_ size: CGFloat = 10) -> some View {
        modifier(PixelFont(size: size))
    }
}
