import SwiftUI

struct ColorPulsePathView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var gameData: GameDataManager
    
    @State private var gameState: GameState = .menu
    @State private var difficulty: Difficulty = .medium
    @State private var score = 0
    @State private var currentRound = 1
    @State private var sequence: [Int] = []
    @State private var playerSequence: [Int] = []
    @State private var showingSequence = false
    @State private var highlightedTile: Int? = nil
    @State private var shakingTile: Int? = nil
    @State private var currentStreak = 0
    @State private var bestStreak = 0
    @State private var correctTaps = 0
    @State private var wrongTaps = 0
    @State private var isGameActive = false
    
    enum GameState {
        case menu, playing, showingResult
    }
    
    enum Difficulty: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        
        var gridSize: Int {
            switch self {
            case .easy: return 3
            case .medium: return 4
            case .hard: return 5
            }
        }
        
        var sequenceLength: Int {
            switch self {
            case .easy: return 3
            case .medium: return 4
            case .hard: return 5
            }
        }
        
        var displaySpeed: Double {
            switch self {
            case .easy: return 0.8
            case .medium: return 0.6
            case .hard: return 0.4
            }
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
                    Button(action: { dismiss() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(Color("AppTextPrimary"))
                    }
                    
                    Spacer()
                    
                    Text("Arena 1")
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
            // Stop game immediately and clear all state
            isGameActive = false
            gameState = .menu
            
            // Clear all animations and highlights
            highlightedTile = nil
            shakingTile = nil
            showingSequence = false
            
            // Clear sequences
            sequence = []
            playerSequence = []
        }
    }
    
    // MARK: - Menu View
    private var menuView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Title
                Text("Color Pulse Path")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                
                // Description
                Text("Watch the sequence of glowing tiles, then tap them in the correct order")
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
        VStack(spacing: 20) {
            // HUD
            HStack(spacing: 20) {
                HUDItem(icon: "star.fill", label: "Score", value: "\(score)")
                HUDItem(icon: "flame.fill", label: "Streak", value: "\(currentStreak)")
                HUDItem(icon: "number.circle.fill", label: "Round", value: "\(currentRound)")
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Game grid
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: difficulty.gridSize)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(0..<(difficulty.gridSize * difficulty.gridSize), id: \.self) { index in
                    TileButton(
                        index: index,
                        isHighlighted: highlightedTile == index,
                        isShaking: shakingTile == index,
                        disabled: showingSequence
                    ) {
                        handleTileTap(index)
                    }
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            // Status text
            Text(showingSequence ? "Watch carefully..." : "Tap the sequence!")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color("AppTextSecondary"))
                .padding(.bottom, 40)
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
                    ResultStatRow(label: "Rounds Completed", value: "\(currentRound - 1)", icon: "number.circle.fill")
                    ResultStatRow(label: "Correct Taps", value: "\(correctTaps)", icon: "checkmark.circle.fill")
                    ResultStatRow(label: "Wrong Taps", value: "\(wrongTaps)", icon: "xmark.circle.fill")
                    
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
        currentRound = 1
        currentStreak = 0
        bestStreak = 0
        correctTaps = 0
        wrongTaps = 0
        isGameActive = true
        gameState = .playing
        startNewRound()
    }
    
    private func startNewRound() {
        sequence = []
        playerSequence = []
        
        // Generate random sequence
        let totalTiles = difficulty.gridSize * difficulty.gridSize
        for _ in 0..<min(difficulty.sequenceLength + (currentRound - 1), totalTiles) {
            sequence.append(Int.random(in: 0..<totalTiles))
        }
        
        // Show sequence
        showSequence()
    }
    
    private func showSequence() {
        showingSequence = true
        
        var delay = 0.5
        for tile in sequence {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [self] in
                guard isGameActive, gameState == .playing else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    highlightedTile = tile
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + difficulty.displaySpeed) { [self] in
                    guard isGameActive, gameState == .playing else { return }
                    withAnimation(.easeInOut(duration: 0.2)) {
                        highlightedTile = nil
                    }
                }
            }
            delay += difficulty.displaySpeed + 0.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.3) { [self] in
            guard isGameActive, gameState == .playing else { return }
            showingSequence = false
        }
    }
    
    private func handleTileTap(_ index: Int) {
        guard !showingSequence, isGameActive, gameState == .playing else { return }
        
        playerSequence.append(index)
        
        // Check if correct
        if playerSequence.count <= sequence.count && playerSequence.last == sequence[playerSequence.count - 1] {
            // Correct tap
            correctTaps += 1
            currentStreak += 1
            if currentStreak > bestStreak {
                bestStreak = currentStreak
            }
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                highlightedTile = index
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [self] in
                guard isGameActive, gameState == .playing else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    highlightedTile = nil
                }
            }
            
            // Check if sequence complete
            if playerSequence.count == sequence.count {
                score += 100 * currentRound
                currentRound += 1
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
                    guard isGameActive, gameState == .playing else { return }
                    startNewRound()
                }
            }
        } else {
            // Wrong tap
            wrongTaps += 1
            currentStreak = 0
            
            withAnimation(.default) {
                shakingTile = index
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
                guard isGameActive, gameState == .playing else { return }
                shakingTile = nil
                endGame()
            }
        }
    }
    
    private func endGame() {
        print("🏁 ColorPulsePath endGame called: score=\(score), bestStreak=\(bestStreak)")
        isGameActive = false
        
        // Record session on main thread
        DispatchQueue.main.async {
            print("📝 About to record session...")
            self.gameData.recordGameSession(gameType: .colorPulsePath, score: self.score, streak: self.bestStreak)
            print("📝 Session recorded, changing state to showingResult")
        }
        
        gameState = .showingResult
    }
    
    private func playAgain() {
        gameState = .menu
    }
}

// MARK: - Tile Button
struct TileButton: View {
    let index: Int
    let isHighlighted: Bool
    let isShaking: Bool
    let disabled: Bool
    let action: () -> Void
    
    @State private var shakeOffset: CGFloat = 0
    
    var body: some View {
        Button(action: action) {
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    isHighlighted ?
                    LinearGradient(
                        colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [Color("AppCardBackground"), Color("AppCardBackground")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isHighlighted ? Color.clear : Color("AppTextSecondary").opacity(0.2),
                            lineWidth: 2
                        )
                )
                .aspectRatio(1, contentMode: .fit)
                .scaleEffect(isHighlighted ? 1.1 : 1.0)
                .shadow(
                    color: isHighlighted ? Color("AppPrimaryAccent").opacity(0.5) : Color.clear,
                    radius: 20,
                    x: 0,
                    y: 0
                )
                .offset(x: shakeOffset)
                .onChange(of: isShaking) { newValue in
                    if newValue {
                        performShake()
                    }
                }
        }
        .disabled(disabled)
    }
    
    private func performShake() {
        let animation = Animation.linear(duration: 0.05).repeatCount(4, autoreverses: true)
        withAnimation(animation) {
            shakeOffset = 5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            shakeOffset = 0
        }
    }
}

// MARK: - HUD Item
struct HUDItem: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(Color("AppPrimaryAccent"))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
            }
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color("AppCardBackground"))
        .cornerRadius(12)
    }
}

// MARK: - Result Stat Row
struct ResultStatRow: View {
    let label: String
    let value: String
    let icon: String
    var isHighlighted: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(isHighlighted ? Color("AppPrimaryAccent") : Color("AppSecondaryAccent"))
                .frame(width: 30)
            
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color("AppTextSecondary"))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(isHighlighted ? Color("AppPrimaryAccent") : Color("AppTextPrimary"))
        }
        .padding(16)
        .background(Color("AppCardBackground"))
        .cornerRadius(12)
    }
}

