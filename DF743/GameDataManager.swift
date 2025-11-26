import Foundation
import SwiftUI
import Combine

// MARK: - Mini-Game Types
enum MiniGameType: String, CaseIterable, Codable {
    case colorPulsePath = "Color Pulse Path"
    case neonReflexTaps = "Neon Reflex Taps"
    case streakLinesArena = "Streak Lines Arena"
    
    var description: String {
        switch self {
        case .colorPulsePath:
            return "Remember and tap the glowing sequence in perfect order"
        case .neonReflexTaps:
            return "React fast and tap only the correct neon shapes"
        case .streakLinesArena:
            return "Time your taps perfectly to maintain your streak"
        }
    }
    
    var icon: String {
        switch self {
        case .colorPulsePath:
            return "square.grid.3x3.fill"
        case .neonReflexTaps:
            return "target"
        case .streakLinesArena:
            return "chart.line.uptrend.xyaxis"
        }
    }
}

// MARK: - Game Stats
struct GameStats: Codable {
    var bestScore: Int
    var lastScore: Int
    var longestStreak: Int
    var totalSessions: Int
    
    init() {
        self.bestScore = 0
        self.lastScore = 0
        self.longestStreak = 0
        self.totalSessions = 0
    }
}

// MARK: - Game Data Manager
class GameDataManager: ObservableObject {
    static let shared = GameDataManager()
    
    @Published var totalNeonShards: Int {
        didSet {
            UserDefaults.standard.set(totalNeonShards, forKey: "totalNeonShards")
        }
    }
    
    @Published var totalSessions: Int {
        didSet {
            UserDefaults.standard.set(totalSessions, forKey: "totalSessions")
        }
    }
    
    @Published var todaySessions: Int {
        didSet {
            UserDefaults.standard.set(todaySessions, forKey: "todaySessions")
            UserDefaults.standard.set(Date(), forKey: "lastSessionDate")
        }
    }
    
    @Published var gameStats: [MiniGameType: GameStats] = [:] {
        didSet {
            saveGameStats()
        }
    }
    
    private init() {
        self.totalNeonShards = UserDefaults.standard.integer(forKey: "totalNeonShards")
        self.totalSessions = UserDefaults.standard.integer(forKey: "totalSessions")
        self.todaySessions = UserDefaults.standard.integer(forKey: "todaySessions")
        
        // Check if we need to reset today's sessions
        if let lastDate = UserDefaults.standard.object(forKey: "lastSessionDate") as? Date {
            if !Calendar.current.isDateInToday(lastDate) {
                self.todaySessions = 0
            }
        }
        
        loadGameStats()
    }
    
    // MARK: - Session Management
    func recordGameSession(gameType: MiniGameType, score: Int, streak: Int) {
        print("🎮 recordGameSession called: \(gameType.rawValue), score: \(score), streak: \(streak)")
        
        // Ensure updates happen on main thread
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.totalSessions += 1
            self.todaySessions += 1
            
            // Calculate neon shards based on score
            let shardsEarned = self.calculateShardsEarned(score: score, streak: streak)
            self.totalNeonShards += shardsEarned
            
            print("💎 Shards earned: \(shardsEarned), Total now: \(self.totalNeonShards)")
            
            // Update game stats
            var stats = self.gameStats[gameType] ?? GameStats()
            stats.totalSessions += 1
            stats.lastScore = score
            
            if score > stats.bestScore {
                stats.bestScore = score
                print("🏆 New best score: \(score)")
            }
            
            if streak > stats.longestStreak {
                stats.longestStreak = streak
                print("🔥 New best streak: \(streak)")
            }
            
            self.gameStats[gameType] = stats
            print("✅ Stats updated and saved")
        }
    }
    
    private func calculateShardsEarned(score: Int, streak: Int) -> Int {
        let baseShards = score / 10
        let streakBonus = streak * 2
        return max(1, baseShards + streakBonus)
    }
    
    // MARK: - Statistics
    func getBestScore(for gameType: MiniGameType) -> Int {
        return gameStats[gameType]?.bestScore ?? 0
    }
    
    func getLastScore(for gameType: MiniGameType) -> Int {
        return gameStats[gameType]?.lastScore ?? 0
    }
    
    func getLongestStreak(for gameType: MiniGameType) -> Int {
        return gameStats[gameType]?.longestStreak ?? 0
    }
    
    func getOverallBestStreak() -> Int {
        return gameStats.values.map { $0.longestStreak }.max() ?? 0
    }
    
    func getMostPlayedGame() -> MiniGameType? {
        return gameStats.max(by: { $0.value.totalSessions < $1.value.totalSessions })?.key
    }
    
    func getAverageStreak(for gameType: MiniGameType) -> Int {
        guard let stats = gameStats[gameType], stats.totalSessions > 0 else { return 0 }
        return stats.longestStreak / max(1, stats.totalSessions)
    }
    
    // MARK: - Progress Tier
    var currentTier: String {
        if totalNeonShards < 100 {
            return "Tier I"
        } else if totalNeonShards < 500 {
            return "Tier II"
        } else if totalNeonShards < 1000 {
            return "Tier III"
        } else if totalNeonShards < 2500 {
            return "Tier IV"
        } else {
            return "Tier V"
        }
    }
    
    // MARK: - Reset
    func resetAllProgress() {
        totalNeonShards = 0
        totalSessions = 0
        todaySessions = 0
        gameStats.removeAll()
        
        UserDefaults.standard.removeObject(forKey: "totalNeonShards")
        UserDefaults.standard.removeObject(forKey: "totalSessions")
        UserDefaults.standard.removeObject(forKey: "todaySessions")
        UserDefaults.standard.removeObject(forKey: "lastSessionDate")
        
        for gameType in MiniGameType.allCases {
            UserDefaults.standard.removeObject(forKey: "gameStats_\(gameType.rawValue)")
        }
    }
    
    // MARK: - Persistence
    private func saveGameStats() {
        for (gameType, stats) in gameStats {
            if let encoded = try? JSONEncoder().encode(stats) {
                UserDefaults.standard.set(encoded, forKey: "gameStats_\(gameType.rawValue)")
            }
        }
    }
    
    private func loadGameStats() {
        for gameType in MiniGameType.allCases {
            if let data = UserDefaults.standard.data(forKey: "gameStats_\(gameType.rawValue)"),
               let stats = try? JSONDecoder().decode(GameStats.self, from: data) {
                gameStats[gameType] = stats
            }
        }
    }
}

