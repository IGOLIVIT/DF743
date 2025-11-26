import SwiftUI

struct NeonReflexTapsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var gameData: GameDataManager
    
    @State private var gameState: GameState = .menu
    @State private var difficulty: Difficulty = .medium
    @State private var score = 0
    @State private var timeRemaining = 30.0
    @State private var shapes: [GameShape] = []
    @State private var currentWave = 1
    @State private var correctTaps = 0
    @State private var wrongTaps = 0
    @State private var currentStreak = 0
    @State private var bestStreak = 0
    @State private var timer: Timer?
    @State private var spawnTimer: Timer?
    
    enum GameState {
        case menu, playing, showingResult
    }
    
    enum Difficulty: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        
        var gameDuration: Double {
            switch self {
            case .easy: return 45.0
            case .medium: return 30.0
            case .hard: return 20.0
            }
        }
        
        var spawnInterval: Double {
            switch self {
            case .easy: return 1.2
            case .medium: return 0.9
            case .hard: return 0.6
            }
        }
        
        var shapeDuration: Double {
            switch self {
            case .easy: return 2.5
            case .medium: return 2.0
            case .hard: return 1.5
            }
        }
    }
    
    struct GameShape: Identifiable {
        let id = UUID()
        let position: CGPoint
        let isTarget: Bool
        let shapeType: ShapeType
        var isExploding = false
        
        enum ShapeType: CaseIterable {
            case circle, square, triangle, diamond
        }
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color("AppPrimaryBackground"), Color("AppCardBackground")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: {
                        stopGame()
                        dismiss()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(Color("AppTextPrimary"))
                    }
                    
                    Spacer()
                    
                    Text("Arena 2")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("AppTextSecondary"))
                }
                .padding(.horizontal, 20)
                .padding(.top, 50)
                .padding(.bottom, 20)
                
                // Content
                if gameState == .menu {
                    menuView
                } else if gameState == .playing {
                    playingView
                } else {
                    resultView
                }
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            stopGame()
            // Clear state to prevent crashes
            gameState = .menu
        }
    }
    
    // MARK: - Menu View
    private var menuView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Title
                Text("Neon Reflex Taps")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                
                // Description
                Text("Tap only the glowing shapes with the neon accent color. Avoid the decoys!")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                // Difficulty selector
                VStack(spacing: 12) {
                    Text("Select Difficulty")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("AppTextPrimary"))
                    
                    HStack(spacing: 12) {
                        ForEach(Difficulty.allCases, id: \.self) { diff in
                            Button(action: { difficulty = diff }) {
                                Text(diff.rawValue)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(difficulty == diff ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        difficulty == diff ?
                                        LinearGradient(
                                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ) :
                                        LinearGradient(
                                            colors: [Color("AppCardBackground"), Color("AppCardBackground")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(difficulty == diff ? Color.clear : Color("AppTextSecondary").opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // Preview
                HStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .shadow(color: Color("AppPrimaryAccent").opacity(0.5), radius: 10)
                        
                        Text("TAP")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color("AppPrimaryAccent"))
                    }
                    
                    VStack(spacing: 8) {
                        Circle()
                            .fill(Color("AppTextSecondary").opacity(0.3))
                            .frame(width: 60, height: 60)
                        
                        Text("AVOID")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color("AppTextSecondary"))
                    }
                }
                .padding(.top, 20)
                
                // Start button
                Button(action: startGame) {
                    Text("Start Game")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                }
                .padding(.horizontal, 40)
                .padding(.top, 30)
            }
            .padding(.top, 40)
        }
    }
    
    // MARK: - Playing View
    private var playingView: some View {
        GeometryReader { geometry in
            ZStack {
                VStack(spacing: 0) {
                    // HUD
                    HStack(spacing: 12) {
                        HUDItem(icon: "star.fill", label: "Score", value: "\(score)")
                        HUDItem(icon: "flame.fill", label: "Streak", value: "\(currentStreak)")
                        HUDItem(icon: "clock.fill", label: "Time", value: String(format: "%.0f", timeRemaining))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    
                    // Game area
                    ZStack {
                        ForEach(shapes) { shape in
                            ShapeView(shape: shape)
                                .position(shape.position)
                                .onTapGesture {
                                    handleShapeTap(shape)
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
    }
    
    // MARK: - Result View
    private var resultView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Title
                Text("Round Complete")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                    .padding(.top, 40)
                
                // Stats
                VStack(spacing: 16) {
                    ResultStatRow(label: "Final Score", value: "\(score)", icon: "star.fill")
                    ResultStatRow(label: "Best Streak", value: "\(bestStreak)", icon: "flame.fill")
                    ResultStatRow(label: "Waves Survived", value: "\(currentWave)", icon: "waveform")
                    ResultStatRow(label: "Correct Taps", value: "\(correctTaps)", icon: "checkmark.circle.fill")
                    ResultStatRow(label: "Wrong Taps", value: "\(wrongTaps)", icon: "xmark.circle.fill")
                    
                    if correctTaps + wrongTaps > 0 {
                        let accuracy = Int((Double(correctTaps) / Double(correctTaps + wrongTaps)) * 100)
                        ResultStatRow(label: "Accuracy", value: "\(accuracy)%", icon: "target")
                    }
                    
                    if score > 0 {
                        let shardsEarned = max(1, (score / 10) + (bestStreak * 2))
                        ResultStatRow(
                            label: "Neon Shards Earned",
                            value: "+\(shardsEarned)",
                            icon: "sparkles",
                            isHighlighted: true
                        )
                    }
                }
                .padding(.horizontal, 30)
                
                // Buttons
                VStack(spacing: 12) {
                    Button(action: playAgain) {
                        Text("Play Again")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                    }
                    
                    Button(action: { dismiss() }) {
                        Text("Back to Arenas")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("AppCardBackground"))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color("AppTextSecondary").opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
    }
    
    // MARK: - Game Logic
    private func startGame() {
        score = 0
        currentWave = 1
        correctTaps = 0
        wrongTaps = 0
        currentStreak = 0
        bestStreak = 0
        timeRemaining = difficulty.gameDuration
        shapes = []
        
        gameState = .playing
        
        // Start timers
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [self] _ in
            timeRemaining -= 0.1
            if timeRemaining <= 0 {
                endGame()
            }
        }
        
        spawnTimer = Timer.scheduledTimer(withTimeInterval: difficulty.spawnInterval, repeats: true) { [self] _ in
            spawnShape()
        }
    }
    
    private func stopGame() {
        timer?.invalidate()
        spawnTimer?.invalidate()
        timer = nil
        spawnTimer = nil
        
        // Clear all shapes to free memory
        shapes.removeAll()
    }
    
    private func spawnShape() {
        guard gameState == .playing else { return }
        
        // Limit maximum shapes on screen
        guard shapes.count < 12 else { return }
        
        // Random position (avoiding edges)
        let x = CGFloat.random(in: 60...UIScreen.main.bounds.width - 60)
        let y = CGFloat.random(in: 200...UIScreen.main.bounds.height - 200)
        
        // 60% chance to be a target
        let isTarget = Double.random(in: 0...1) < 0.6
        
        let shape = GameShape(
            position: CGPoint(x: x, y: y),
            isTarget: isTarget,
            shapeType: GameShape.ShapeType.allCases.randomElement()!
        )
        
        shapes.append(shape)
        
        // Remove shape after duration
        let shapeId = shape.id
        DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.shapeDuration) { [self] in
            guard gameState == .playing else { return }
            shapes.removeAll { $0.id == shapeId }
        }
        
        currentWave += 1
    }
    
    private func handleShapeTap(_ shape: GameShape) {
        guard gameState == .playing else { return }
        
        // Remove shape
        shapes.removeAll { $0.id == shape.id }
        
        if shape.isTarget {
            // Correct tap
            correctTaps += 1
            currentStreak += 1
            if currentStreak > bestStreak {
                bestStreak = currentStreak
            }
            score += 10 + (currentStreak * 2)
        } else {
            // Wrong tap
            wrongTaps += 1
            currentStreak = 0
            score = max(0, score - 5)
        }
    }
    
    private func endGame() {
        print("🏁 NeonReflexTaps endGame called: score=\(score), bestStreak=\(bestStreak)")
        stopGame()
        
        // Record session on main thread
        DispatchQueue.main.async {
            print("📝 About to record session...")
            self.gameData.recordGameSession(gameType: .neonReflexTaps, score: self.score, streak: self.bestStreak)
            print("📝 Session recorded, changing state to showingResult")
        }
        
        gameState = .showingResult
    }
    
    private func playAgain() {
        gameState = .menu
    }
}

// MARK: - Shape View
struct ShapeView: View {
    let shape: NeonReflexTapsView.GameShape
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        Group {
            switch shape.shapeType {
            case .circle:
                Circle()
                    .fill(shapeGradient)
                    .frame(width: 70, height: 70)
            case .square:
                RoundedRectangle(cornerRadius: 12)
                    .fill(shapeGradient)
                    .frame(width: 70, height: 70)
            case .triangle:
                Triangle()
                    .fill(shapeGradient)
                    .frame(width: 70, height: 70)
            case .diamond:
                Diamond()
                    .fill(shapeGradient)
                    .frame(width: 70, height: 70)
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .shadow(
            color: shape.isTarget ? Color("AppPrimaryAccent").opacity(0.6) : Color.clear,
            radius: 15
        )
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
    
    private var shapeGradient: LinearGradient {
        if shape.isTarget {
            return LinearGradient(
                colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [Color("AppTextSecondary").opacity(0.3), Color("AppTextSecondary").opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Custom Shapes
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

