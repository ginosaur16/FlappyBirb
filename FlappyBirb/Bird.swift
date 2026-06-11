import SwiftUI

struct Bird {
    var positionY: CGFloat = 0
    var velocityY: CGFloat = 0

    var tiltAngle: CGFloat {
        let rawAngle = velocityY * 3.0
        return min(max(rawAngle, -24), 70)
    }

// File Role Summary:
// - Defines the bird entity state.
// - Encapsulates flap impulse and per-frame movement physics.
// - Provides tilt angle used by the UI for visual feedback.

    mutating func applyFlapImpulse() {
        velocityY = max(GameConfig.terminalRiseSpeed, velocityY * 0.20 + GameConfig.flapVelocity)
    }

    mutating func stepPhysics() {
        velocityY += GameConfig.gravity
        velocityY = min(max(velocityY, GameConfig.terminalRiseSpeed), GameConfig.terminalFallSpeed)
        positionY += velocityY
    }
}
