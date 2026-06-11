import SwiftUI

enum GameConfig {
    static let birdSize = CGSize(width: 40, height: 30)
    static let birdXRatio: CGFloat = 0.28

    static let gravity: CGFloat = 0.30
    static let flapVelocity: CGFloat = -6.6
    static let terminalRiseSpeed: CGFloat = -7.0
    static let terminalFallSpeed: CGFloat = 8.5

    static let obstacleWidth: CGFloat = 62
    static let baseGapHeight: CGFloat = 180
    static let minimumGapHeight: CGFloat = 110
    static let gapShrinkPerStep: CGFloat = 12
    static let pointsPerDifficultyStep = 10
    static let obstacleSpacing: CGFloat = 220
    static let obstacleSpeed: CGFloat = 2.4
    static let obstacleOverspan: CGFloat = 80
}

// File Role Summary:
// - Centralizes gameplay tuning constants.
// - Defines physics values, obstacle sizing, spacing, and difficulty scaling.
// - Keeps balancing changes in one place for easier iteration.
