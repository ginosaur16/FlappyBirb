import Foundation
import AVFoundation
import UIKit

final class GameSoundPlayer {
    private var players: [AVAudioPlayer] = []

    func playScore() {
        playDataAsset(named: "coin")
    }

// File Role Summary:
// - Handles short game sound effects playback.
// - Plays score sound (coin) and collision sound (hurt) from asset datasets.
// - Manages audio player lifecycle so sounds can overlap safely.

    func playHit() {
        playDataAsset(named: "hurt")
    }

    func playJump() {
        playDataAsset(named: "jump")
    }

    private func playDataAsset(named name: String) {
        guard let dataAsset = NSDataAsset(name: name) else { return }

        do {
            let player = try AVAudioPlayer(data: dataAsset.data)
            player.prepareToPlay()
            player.play()
            players.append(player)
            cleanupFinishedPlayers()
        } catch {
            // Ignore playback errors to avoid interrupting gameplay.
        }
    }

    private func cleanupFinishedPlayers() {
        players.removeAll(where: { !$0.isPlaying })
    }
}
