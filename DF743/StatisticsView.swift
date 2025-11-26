import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var gameData: GameDataManager
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Statistics & Insights")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Track your progress across all arenas")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                // Overall stats
                VStack(spacing: 16) {
                    Text("Overall Progress")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        // Total Neon Shards
                        OverallStatCard(
                            icon: "sparkles",
                            title: "Total Neon Shards",
                            value: "\(gameData.totalNeonShards)",
                            subtitle: "Current tier: \(gameData.currentTier)",
                            gradient: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")]
                        )
                        
                        HStack(spacing: 12) {
                            // Total sessions
                            CompactStatCard(
                                icon: "gamecontroller.fill",
                                title: "Total Sessions",
                                value: "\(gameData.totalSessions)"
                            )
                            
                            // Today's sessions
                            CompactStatCard(
                                icon: "flame.fill",
                                title: "Today's Sessions",
                                value: "\(gameData.todaySessions)"
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Best overall streak
                        OverallStatCard(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Best Streak Overall",
                            value: "\(gameData.getOverallBestStreak())",
                            subtitle: "Across all games",
                            gradient: [Color("AppSecondaryAccent"), Color("AppPrimaryAccent")]
                        )
                    }
                }
                
                // Per-game stats
                VStack(spacing: 16) {
                    Text("Arena Statistics")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    ForEach(MiniGameType.allCases, id: \.self) { gameType in
                        GameStatCard(gameType: gameType)
                    }
                }
                
                // Insights
                if let mostPlayedGame = gameData.getMostPlayedGame() {
                    VStack(spacing: 16) {
                        Text("Insights")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                        
                        InsightCard(
                            icon: "star.fill",
                            title: "Most Played Today",
                            description: mostPlayedGame.rawValue,
                            accentColor: Color("AppPrimaryAccent")
                        )
                    }
                }
                
                Spacer(minLength: 30)
            }
            .padding(.bottom, 30)
        }
    }
}

// MARK: - Overall Stat Card
struct OverallStatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    let gradient: [Color]
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: gradient.map { $0.opacity(0.3) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundStyle(
                        LinearGradient(
                            colors: gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
                
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                    .minimumScaleFactor(0.7)
                
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Color("AppTextSecondary"))
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color("AppCardBackground"))
        .cornerRadius(20)
        .shadow(color: gradient[0].opacity(0.2), radius: 15, x: 0, y: 8)
        .padding(.horizontal, 20)
    }
}

// MARK: - Compact Stat Card
struct CompactStatCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(Color("AppPrimaryAccent"))
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                    .minimumScaleFactor(0.7)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color("AppCardBackground"))
        .cornerRadius(16)
    }
}

// MARK: - Game Stat Card
struct GameStatCard: View {
    @EnvironmentObject var gameData: GameDataManager
    let gameType: MiniGameType
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                Image(systemName: gameType.icon)
                    .font(.system(size: 24))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(gameType.rawValue)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                    
                    Text(gameType.description)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(Color("AppTextSecondary"))
                        .lineLimit(1)
                }
                
                Spacer()
            }
            
            // Stats grid
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    MiniStatItem(
                        label: "Best Score",
                        value: "\(gameData.getBestScore(for: gameType))",
                        icon: "star.fill"
                    )
                    
                    MiniStatItem(
                        label: "Last Score",
                        value: "\(gameData.getLastScore(for: gameType))",
                        icon: "arrow.clockwise"
                    )
                }
                
                HStack(spacing: 8) {
                    MiniStatItem(
                        label: "Best Streak",
                        value: "\(gameData.getLongestStreak(for: gameType))",
                        icon: "flame.fill"
                    )
                    
                    MiniStatItem(
                        label: "Total Sessions",
                        value: "\(gameData.gameStats[gameType]?.totalSessions ?? 0)",
                        icon: "number.circle.fill"
                    )
                }
            }
        }
        .padding(20)
        .background(Color("AppCardBackground"))
        .cornerRadius(20)
        .padding(.horizontal, 20)
    }
}

// MARK: - Mini Stat Item
struct MiniStatItem: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(Color("AppSecondaryAccent"))
                
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
            }
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color("AppPrimaryBackground").opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Insight Card
struct InsightCard: View {
    let icon: String
    let title: String
    let description: String
    let accentColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(accentColor)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
                
                Text(description)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color("AppCardBackground"))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
}

