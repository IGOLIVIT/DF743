import SwiftUI

struct StreakLinesArenaView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var gameData: GameDataManager
    
    @State private var gameState: GameState = .menu
    @State private var difficulty: Difficulty = .medium
    @State private var score = 0
    @State private var lanes: [Lane] = []
    @State private var currentStreak = 0
    @State private var bestStreak = 0
    @State private var perfectHits = 0
    @State private var missedHits = 0
    @State private var timer: Timer?
    @State private var elapsedTime = 0.0
    @State private var spawnCounter = 0.0
    @State private var lastHitLane: Int? = nil
    @State private var lastHitQuality: Marker.HitQuality? = nil
    @State private var tapFeedbackScale: CGFloat = 0
    @State private var isGameActive = false
    
    enum GameState {
        case menu, playing, showingResult
    }
    
    enum Difficulty: String, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        
        var laneCount: Int {
            switch self {
            case .easy: return 3
            case .medium: return 4
            case .hard: return 5
            }
        }
        
        var fallSpeed: Double {
            switch self {
            case .easy: return 3.0
            case .medium: return 2.5
            case .hard: return 2.0
            }
        }
        
        var spawnInterval: Double {
            switch self {
            case .easy: return 1.0
            case .medium: return 0.8
            case .hard: return 0.6
            }
        }
        
        var gameDuration: Double {
            return 60.0
        }
    }
    
    struct Lane: Identifiable {
        let id: Int
        var markers: [Marker]
    }
    
    struct Marker: Identifiable {
        let id = UUID()
        var yPosition: CGFloat
        var isHit = false
        var hitQuality: HitQuality?
        
        enum HitQuality {
            case perfect, good, miss
        }
    }
    
    @State private var perfectZoneY: CGFloat = 450
    let perfectZoneHeight: CGFloat = 80
    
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
                    
                    Text("Arena 3")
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
            // Clear animation state
            lastHitLane = nil
            lastHitQuality = nil
            tapFeedbackScale = 0
        }
    }
    
    // MARK: - Menu View
    private var menuView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Title
                Text("Streak Lines Arena")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                
                // Description
                Text("Tap falling markers inside the perfect zone to build your streak")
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
                
                // Preview with visual example
                VStack(spacing: 12) {
                    Text("Markers fall from top to bottom")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("AppTextSecondary"))
                    
                    ZStack(alignment: .top) {
                        // Lane background
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color("AppCardBackground"))
                            .frame(width: 80, height: 200)
                        
                        // Zone at bottom
                        VStack {
                            Spacer()
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color("AppPrimaryAccent").opacity(0.2))
                                    .frame(height: 60)
                                
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 2
                                    )
                                    .frame(height: 60)
                                
                                Rectangle()
                                    .fill(Color("AppPrimaryAccent").opacity(0.5))
                                    .frame(height: 2)
                                
                                Text("TAP HERE")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(Color("AppPrimaryAccent"))
                            }
                            .padding(.bottom, 20)
                        }
                        .frame(width: 80, height: 200)
                        
                        // Falling marker example
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 30, height: 30)
                            .shadow(color: Color("AppPrimaryAccent").opacity(0.6), radius: 10)
                            .offset(y: 80)
                        
                        // Arrow pointing down
                        Image(systemName: "arrow.down")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("AppTextSecondary"))
                            .offset(y: 30)
                    }
                    .frame(height: 200)
                    
                    Text("Tap the lane when marker enters the glowing zone")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color("AppTextSecondary"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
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
            VStack(spacing: 0) {
                // HUD
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        HUDItem(icon: "star.fill", label: "Score", value: "\(score)")
                        HUDItem(icon: "flame.fill", label: "Streak", value: "\(currentStreak)")
                        HUDItem(icon: "clock.fill", label: "Time", value: String(format: "%.0f", max(0, 60 - elapsedTime)))
                    }
                    
                    Text("Tap lanes when markers enter the glowing zone")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color("AppTextSecondary"))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                
                // Game area
                ZStack(alignment: .top) {
                    // Lane backgrounds with tap detection
                    HStack(spacing: 0) {
                        ForEach(lanes) { lane in
                            ZStack(alignment: .top) {
                                // Lane background
                                Rectangle()
                                    .fill(Color("AppCardBackground").opacity(0.3))
                                
                                // Lane divider
                                Rectangle()
                                    .fill(Color("AppTextSecondary").opacity(0.2))
                                    .frame(width: 1)
                                
                                // Markers (non-interactive, just visual)
                                ForEach(lane.markers) { marker in
                                    MarkerView(marker: marker)
                                        .offset(y: marker.yPosition)
                                        .allowsHitTesting(false)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                handleLaneTap(laneId: lane.id)
                            }
                        }
                    }
                    
                    // Perfect zone indicator with extended detection area
                    HStack(spacing: 0) {
                        ForEach(Array(lanes.enumerated()), id: \.element.id) { index, _ in
                            ZStack {
                                // Extended detection zone (subtle)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color("AppSecondaryAccent").opacity(0.08))
                                    .frame(height: perfectZoneHeight + 80)
                                
                                // Main perfect zone
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(
                                        lastHitLane == index ?
                                        (lastHitQuality == .perfect ? Color("AppPrimaryAccent").opacity(0.5) :
                                         lastHitQuality == .good ? Color("AppSecondaryAccent").opacity(0.4) :
                                         Color.red.opacity(0.3)) :
                                        Color("AppPrimaryAccent").opacity(0.18)
                                    )
                                    .frame(height: perfectZoneHeight)
                                
                                // Border
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 3
                                    )
                                    .frame(height: perfectZoneHeight)
                                
                                // Center line for perfect hits
                                Rectangle()
                                    .fill(Color("AppPrimaryAccent").opacity(0.5))
                                    .frame(height: 3)
                                
                                // Perfect zone label
                                if index == lanes.count / 2 {
                                    Text("PERFECT")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(Color("AppPrimaryAccent"))
                                        .offset(y: -perfectZoneHeight / 2 - 15)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .offset(y: perfectZoneY)
                    .padding(.horizontal, 8)
                    .allowsHitTesting(false)
                    
                    // Visual tap feedback - expanding ring on hit
                    if tapFeedbackScale > 0, let hitLane = lastHitLane {
                        let laneWidth = geometry.size.width / CGFloat(lanes.count)
                        let laneX = laneWidth * CGFloat(hitLane) + laneWidth / 2
                        
                        Circle()
                            .stroke(
                                lastHitQuality == .perfect ? Color("AppPrimaryAccent") :
                                lastHitQuality == .good ? Color("AppSecondaryAccent") :
                                Color.red.opacity(0.6),
                                lineWidth: 4
                            )
                            .frame(width: 60, height: 60)
                            .scaleEffect(1.0 + tapFeedbackScale * 0.5)
                            .opacity(1.0 - tapFeedbackScale)
                            .position(x: laneX, y: perfectZoneY + perfectZoneHeight / 2)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .onAppear {
                // Set perfect zone based on actual game area
                let availableHeight = geometry.size.height
                perfectZoneY = availableHeight - 280
                
                // Ensure zone is not too high (minimum 250px from top for markers to fall)
                if perfectZoneY < 250 {
                    perfectZoneY = 250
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
                    ResultStatRow(label: "Perfect Hits", value: "\(perfectHits)", icon: "checkmark.circle.fill")
                    ResultStatRow(label: "Missed Hits", value: "\(missedHits)", icon: "xmark.circle.fill")
                    
                    if perfectHits + missedHits > 0 {
                        let accuracy = Int((Double(perfectHits) / Double(perfectHits + missedHits)) * 100)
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
        // Stop any existing game first
        stopGame()
        
        score = 0
        currentStreak = 0
        bestStreak = 0
        perfectHits = 0
        missedHits = 0
        elapsedTime = 0
        spawnCounter = 0
        lastHitLane = nil
        lastHitQuality = nil
        isGameActive = true
        
        // Initialize lanes
        lanes = (0..<difficulty.laneCount).map { Lane(id: $0, markers: []) }
        
        gameState = .playing
        
        // Start game timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [self] _ in
            guard isGameActive else { return }
            updateGame()
        }
        
        // Spawn initial markers with staggered delay
        for i in 0..<difficulty.laneCount {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.4 + 0.5) { [self] in
                guard isGameActive, gameState == .playing else { return }
                spawnMarker()
            }
        }
    }
    
    private func stopGame() {
        isGameActive = false
        timer?.invalidate()
        timer = nil
        
        // Clear all markers to free memory
        for i in 0..<lanes.count {
            lanes[i].markers.removeAll()
        }
    }
    
    private func spawnMarker() {
        guard isGameActive, lanes.count > 0 else { return }
        
        // Limit markers per lane to prevent memory overflow
        let randomLane = Int.random(in: 0..<lanes.count)
        guard lanes[randomLane].markers.count < 15 else { return }
        
        let marker = Marker(yPosition: -60)
        lanes[randomLane].markers.append(marker)
    }
    
    // Handle direct marker tap (when user taps on the marker itself)
    private func handleMarkerTap(laneId: Int, markerId: UUID) {
        guard laneId < lanes.count else { return }
        guard let index = lanes[laneId].markers.firstIndex(where: { $0.id == markerId && !$0.isHit }) else {
            return 
        }
        
        processMarkerHit(laneId: laneId, index: index)
    }
    
    // Handle lane tap (when user taps on lane background)
    private func handleLaneTap(laneId: Int) {
        guard laneId < lanes.count else { return }
        
        // Find first active marker in zone
        if let index = lanes[laneId].markers.firstIndex(where: { marker in
            if marker.isHit { return false }
            let markerCenter = marker.yPosition
            let zoneTop = perfectZoneY - 40
            let zoneBottom = perfectZoneY + perfectZoneHeight + 40
            return markerCenter >= zoneTop && markerCenter <= zoneBottom
        }) {
            processMarkerHit(laneId: laneId, index: index)
        }
    }
    
    // Unified hit processing
    private func processMarkerHit(laneId: Int, index: Int) {
        guard isGameActive else { return }
        guard laneId < lanes.count, index < lanes[laneId].markers.count else { return }
        guard !lanes[laneId].markers[index].isHit else { return }
        
        let markerCenter = lanes[laneId].markers[index].yPosition
        let zoneCenterY = perfectZoneY + (perfectZoneHeight / 2)
        let distance = abs(markerCenter - zoneCenterY)
        
        // Mark as hit FIRST
        lanes[laneId].markers[index].isHit = true
        
        // Tap feedback animation
        tapFeedbackScale = 1.0
        withAnimation(.easeOut(duration: 0.4)) {
            tapFeedbackScale = 0
        }
        
        // Calculate quality
        if distance < perfectZoneHeight / 3 {
            // Perfect hit
            lanes[laneId].markers[index].hitQuality = .perfect
            perfectHits += 1
            currentStreak += 1
            if currentStreak > bestStreak {
                bestStreak = currentStreak
            }
            score += 20 + (currentStreak * 3)
            lastHitLane = laneId
            lastHitQuality = .perfect
            
        } else if distance < perfectZoneHeight / 2 + 15 {
            // Good hit
            lanes[laneId].markers[index].hitQuality = .good
            perfectHits += 1
            currentStreak += 1
            if currentStreak > bestStreak {
                bestStreak = currentStreak
            }
            score += 10 + currentStreak
            lastHitLane = laneId
            lastHitQuality = .good
            
        } else {
            // Miss - outside zone center
            lanes[laneId].markers[index].hitQuality = .miss
            missedHits += 1
            currentStreak = 0
            lastHitLane = laneId
            lastHitQuality = .miss
        }
        
        // Clear feedback
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [self] in
            guard isGameActive, gameState == .playing else { return }
            if lastHitLane == laneId {
                lastHitLane = nil
                lastHitQuality = nil
            }
        }
    }
    
    private func endGame() {
        print("🏁 StreakLinesArena endGame called: score=\(score), bestStreak=\(bestStreak)")
        stopGame()
        
        // Record session on main thread
        DispatchQueue.main.async {
            print("📝 About to record session...")
            self.gameData.recordGameSession(gameType: .streakLinesArena, score: self.score, streak: self.bestStreak)
            print("📝 Session recorded, changing state to showingResult")
        }
        
        gameState = .showingResult
    }
    
    private func playAgain() {
        gameState = .menu
    }
    
    private func updateGame() {
        guard isGameActive, gameState == .playing else { return }
        
        elapsedTime += 0.016
        
        if elapsedTime >= difficulty.gameDuration {
            endGame()
            return
        }
        
        // Spawn new markers
        spawnCounter += 0.016
        if spawnCounter >= difficulty.spawnInterval {
            spawnCounter = 0
            spawnMarker()
        }
        
        // Update marker positions and check for misses
        guard lanes.count > 0 else { return }
        for i in 0..<lanes.count {
            var missCount = 0
            
            for j in 0..<lanes[i].markers.count {
                if !lanes[i].markers[j].isHit {
                    // Move marker down
                    lanes[i].markers[j].yPosition += CGFloat(220.0 * 0.016 / difficulty.fallSpeed)
                    
                    // Check if marker passed the zone without being hit (AUTO-MISS)
                    let markerCenter = lanes[i].markers[j].yPosition
                    if markerCenter > perfectZoneY + perfectZoneHeight + 120 {
                        // Mark as missed
                        lanes[i].markers[j].isHit = true
                        lanes[i].markers[j].hitQuality = .miss
                        
                        // Only count as miss if still visible (avoid double-counting)
                        if markerCenter < UIScreen.main.bounds.height - 100 {
                            missCount += 1
                        }
                    }
                }
            }
            
            // Apply miss count once per frame to avoid threading issues
            if missCount > 0 {
                missedHits += missCount
                currentStreak = 0
            }
            
            // Clean up markers - remove those that are off screen or completed
            lanes[i].markers.removeAll { marker in
                // Remove if far off bottom of screen
                if marker.yPosition > UIScreen.main.bounds.height + 100 {
                    return true
                }
                // Remove if hit and past the zone
                if marker.isHit && marker.yPosition > perfectZoneY + perfectZoneHeight + 150 {
                    return true
                }
                return false
            }
        }
    }
}

// MARK: - Marker View
struct MarkerView: View {
    let marker: StreakLinesArenaView.Marker
    @State private var hitScale: CGFloat = 1.0
    @State private var hitOpacity: Double = 1.0
    
    var body: some View {
        ZStack {
            if marker.isHit && marker.hitQuality != nil {
                // Hit effect with animation
                Circle()
                    .fill(hitColor)
                    .frame(width: 50, height: 50)
                    .scaleEffect(hitScale)
                    .opacity(hitOpacity)
                    .onChange(of: marker.isHit) { newValue in
                        if newValue {
                            withAnimation(.easeOut(duration: 0.4)) {
                                hitScale = 1.6
                                hitOpacity = 0.3
                            }
                        }
                    }
            } else {
                // Active marker - always visible and moving
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color("AppPrimaryAccent").opacity(0.4),
                                    Color("AppPrimaryAccent").opacity(0.0)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    // Main marker
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: Color("AppPrimaryAccent").opacity(0.7), radius: 12)
                    
                    // Inner ring
                    Circle()
                        .stroke(Color.white.opacity(0.6), lineWidth: 2)
                        .frame(width: 34, height: 34)
                }
            }
        }
    }
    
    private var hitColor: Color {
        switch marker.hitQuality {
        case .perfect:
            return Color("AppPrimaryAccent")
        case .good:
            return Color("AppSecondaryAccent")
        case .miss:
            return Color.red.opacity(0.6)
        case .none:
            return Color.clear
        }
    }
}

