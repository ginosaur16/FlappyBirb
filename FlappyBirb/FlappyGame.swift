import SwiftUI
import Combine

final class FlappyGame: ObservableObject {
    @Published private(set) var bird = Bird()
    @Published private(set) var obstacles: [Obstacle] = []
    @Published private(set) var score = 0
    @Published private(set) var bestScore = 0
    @Published private(set) var isGameOver = false
    @Published private(set) var hasStarted = false
    @Published private(set) var currentGapHeight = GameConfig.baseGapHeight

    private let soundPlayer = GameSoundPlayer()

    func setupIfNeeded(in size: CGSize) {
        guard bird.positionY == 0 else { return }

// File Role Summary:
// - Acts as the main gameplay engine and state container.
// - Updates physics, obstacle movement, scoring, collision, and restart flow.
// - Applies dynamic difficulty and triggers sound effects on key events.
        reset(in: size)
    }

    func handleTap(in size: CGSize) {
        soundPlayer.playJump()

        if isGameOver {
            reset(in: size)
            hasStarted = true
            return
        }

        hasStarted = true
        bird.applyFlapImpulse()
    }

    func update(in size: CGSize) {
        guard hasStarted, !isGameOver else { return }

        bird.stepPhysics()
        moveObstacles(in: size)
        updateScore(screenWidth: size.width)
        detectCollision(in: size)
    }

    private func reset(in size: CGSize) {
        bird = Bird(positionY: size.height * 0.45, velocityY: 0)
        currentGapHeight = GameConfig.baseGapHeight
        obstacles = createInitialObstacles(in: size)
        score = 0
        isGameOver = false
        hasStarted = false
    }

    private func createInitialObstacles(in size: CGSize) -> [Obstacle] {
        var initial: [Obstacle] = []
        let startX = size.width + 120

        for index in 0..<3 {
            initial.append(
                Obstacle(
                    x: startX + CGFloat(index) * GameConfig.obstacleSpacing,
                    topHeight: randomTopHeight(for: size),
                    hasScored: false
                )
            )
        }

        return initial
    }

    private func randomTopHeight(for size: CGSize) -> CGFloat {
        let minTop: CGFloat = 80
        let maxTop = max(minTop + 1, size.height - currentGapHeight - 80)
        return CGFloat.random(in: minTop...maxTop)
    }

    private func moveObstacles(in size: CGSize) {
        for index in obstacles.indices {
            obstacles[index].x -= GameConfig.obstacleSpeed
        }

        if let firstX = obstacles.first?.x, firstX < -GameConfig.obstacleWidth {
            obstacles.removeFirst()
            let newX = (obstacles.last?.x ?? size.width) + GameConfig.obstacleSpacing
            obstacles.append(
                Obstacle(
                    x: newX,
                    topHeight: randomTopHeight(for: size),
                    hasScored: false
                )
            )
        }
    }

    private func updateScore(screenWidth: CGFloat) {
        let birdFrontX = screenWidth * GameConfig.birdXRatio - GameConfig.birdSize.width / 2

        for index in obstacles.indices {
            if !obstacles[index].hasScored && obstacles[index].x + GameConfig.obstacleWidth / 2 < birdFrontX {
                obstacles[index].hasScored = true
                score += 1
                bestScore = max(bestScore, score)
                updateGapHeightForDifficulty()
                soundPlayer.playScore()
            }
        }
    }

    private func updateGapHeightForDifficulty() {
        let difficultyLevel = score / GameConfig.pointsPerDifficultyStep
        let reducedGap = GameConfig.baseGapHeight - (CGFloat(difficultyLevel) * GameConfig.gapShrinkPerStep)
        currentGapHeight = max(GameConfig.minimumGapHeight, reducedGap)
    }

    private func detectCollision(in size: CGSize) {
        let birdX = size.width * GameConfig.birdXRatio
        let birdRect = CGRect(
            x: birdX - GameConfig.birdSize.width / 2,
            y: bird.positionY - GameConfig.birdSize.height / 2,
            width: GameConfig.birdSize.width,
            height: GameConfig.birdSize.height
        )

        if birdRect.minY <= 0 || birdRect.maxY >= size.height {
            endGame(playHitSound: false)
            return
        }

        for obstacle in obstacles {
            let obstacleX = obstacle.x - GameConfig.obstacleWidth / 2
            let topRect = CGRect(
                x: obstacleX,
                y: 0,
                width: GameConfig.obstacleWidth,
                height: obstacle.topHeight
            )

            let bottomRect = CGRect(
                x: obstacleX,
                y: obstacle.topHeight + currentGapHeight,
                width: GameConfig.obstacleWidth,
                height: size.height - (obstacle.topHeight + currentGapHeight)
            )

            if birdRect.intersects(topRect) || birdRect.intersects(bottomRect) {
                endGame(playHitSound: true)
                return
            }
        }
    }

    private func endGame(playHitSound: Bool) {
        isGameOver = true
        bestScore = max(bestScore, score)
        if playHitSound {
            soundPlayer.playHit()
        }
    }
}
