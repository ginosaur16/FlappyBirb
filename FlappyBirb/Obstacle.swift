import SwiftUI

struct Obstacle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var topHeight: CGFloat
    var hasScored: Bool
}

// File Role Summary:
// - Defines one obstacle pair model.
// - Stores horizontal position, top segment height, and score tracking flag.
// - Supports SwiftUI list rendering through Identifiable.
