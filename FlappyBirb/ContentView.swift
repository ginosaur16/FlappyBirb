import SwiftUI

struct ContentView: View {
    @StateObject private var game = FlappyGame()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [.cyan.opacity(0.8), .blue.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                obstacleLayer(in: geo.size)

                birdView
                    .position(x: geo.size.width * GameConfig.birdXRatio, y: game.bird.positionY)

                scoreLayer
                    .padding(.top, 20)
                    .frame(maxHeight: .infinity, alignment: .top)

                if !game.hasStarted {
                    overlayCard(title: "Flappy Birb", subtitle: "Tap to start and keep flying through the gaps")
                } else if game.isGameOver {
                    overlayCard(title: "Game Over", subtitle: "Tap to restart")
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                game.handleTap(in: geo.size)
            }
            .onAppear {
                game.setupIfNeeded(in: geo.size)
            }
            .task(id: geo.size) {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(16))
                    game.update(in: geo.size)
                }
            }
        }
    }

    private var birdView: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(.yellow)
            .frame(width: GameConfig.birdSize.width, height: GameConfig.birdSize.height)
            .overlay(
                Circle()
                    .fill(.black)
                    .frame(width: 5, height: 5)
                    .offset(x: 10, y: -3)
            )
            .rotationEffect(.degrees(Double(game.bird.tiltAngle)))
            .animation(.easeOut(duration: 0.1), value: game.bird.velocityY)
    }

    private var scoreLayer: some View {
        VStack {
            Text("Score: \(game.score)")
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text("Best: \(game.bestScore)")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private func obstacleLayer(in size: CGSize) -> some View {
        ForEach(game.obstacles) { obstacle in
            let visualOverspan = GameConfig.obstacleOverspan
            VStack(spacing: 0) {
                Rectangle()
                    .fill(.green)
                    .frame(width: GameConfig.obstacleWidth, height: obstacle.topHeight + visualOverspan)
                Spacer(minLength: game.currentGapHeight)
                Rectangle()
                    .fill(.green)
                    .frame(width: GameConfig.obstacleWidth, height: max(0, size.height - obstacle.topHeight - game.currentGapHeight + visualOverspan))
            }
            .frame(height: size.height + (visualOverspan * 2))
            .position(x: obstacle.x, y: size.height / 2)
        }
    }

    private func overlayCard(title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.95))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    ContentView()
}
// File Role Summary:
// - Presents the main game screen UI.
// - Renders background, bird, score labels, and obstacle visuals.
// - Handles tap input and forwards it to the game engine.
// - Runs the frame loop that ticks gameplay updates.

