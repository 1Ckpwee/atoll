import AppKit
import AVFoundation

final class SoundManager {
    static let shared = SoundManager()

    private var lastPlayedAt: Date = .distantPast
    private let cooldown: TimeInterval = 2.0  // don't spam sounds

    private init() {}

    func playAttention() {
        guard canPlay() else { return }
        // Use system sounds - Glass is attention-grabbing but not annoying
        NSSound(named: "Glass")?.play()
    }

    func playComplete() {
        guard canPlay() else { return }
        NSSound(named: "Hero")?.play()
    }

    func playError() {
        guard canPlay() else { return }
        NSSound(named: "Basso")?.play()
    }

    private func canPlay() -> Bool {
        let now = Date()
        guard now.timeIntervalSince(lastPlayedAt) >= cooldown else { return false }
        lastPlayedAt = now
        return true
    }
}
