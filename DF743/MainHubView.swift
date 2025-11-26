import SwiftUI

struct MainHubView: View {
    @EnvironmentObject var gameData: GameDataManager
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack {
            Color("AppPrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Main content
                TabView(selection: $selectedTab) {
                    ArenasView()
                        .tag(0)
                    
                    StatisticsView()
                        .tag(1)
                    
                    SettingsView()
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Custom bottom navigation
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}

// MARK: - Arenas View (Home)
struct ArenasView: View {
    @EnvironmentObject var gameData: GameDataManager
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Top stats section
                VStack(spacing: 16) {
                    Text("Your Arena Stats")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack(spacing: 12) {
                        // Neon Shards
                        StatCard(
                            icon: "sparkles",
                            title: "Neon Shards",
                            value: "\(gameData.totalNeonShards)",
                            subtitle: gameData.currentTier
                        )
                        .id("shards-\(gameData.totalNeonShards)")
                        
                        // Sessions today
                        StatCard(
                            icon: "flame.fill",
                            title: "Today",
                            value: "\(gameData.todaySessions)",
                            subtitle: "Sessions"
                        )
                        .id("sessions-\(gameData.todaySessions)")
                    }
                    
                    // Best streak
                    StatCard(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Best Streak Across All Games",
                        value: "\(gameData.getOverallBestStreak())",
                        subtitle: "Perfect hits",
                        isWide: true
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                // Mini-games section
                VStack(spacing: 16) {
                    Text("Challenge Arenas")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    ForEach(MiniGameType.allCases, id: \.self) { gameType in
                        NavigationLink(destination: destinationView(for: gameType)) {
                            MiniGameCard(gameType: gameType)
                                .id("\(gameType.rawValue)-\(gameData.getBestScore(for: gameType))")
                        }
                        .buttonStyle(CardButtonStyle())
                    }
                }
                .padding(.bottom, 30)
            }
        }
    }
    
    @ViewBuilder
    private func destinationView(for gameType: MiniGameType) -> some View {
        switch gameType {
        case .colorPulsePath:
            ColorPulsePathView()
                .environmentObject(gameData)
        case .neonReflexTaps:
            NeonReflexTapsView()
                .environmentObject(gameData)
        case .streakLinesArena:
            StreakLinesArenaView()
                .environmentObject(gameData)
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    var isWide: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent").opacity(0.3), Color("AppSecondaryAccent").opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color("AppPrimaryAccent"))
            }
            
            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("AppTextSecondary"))
                    .lineLimit(1)
                
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color("AppTextSecondary"))
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: isWide ? .infinity : nil)
        .background(Color("AppCardBackground"))
        .cornerRadius(16)
        .shadow(color: Color("AppPrimaryAccent").opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Mini Game Card
struct MiniGameCard: View {
    @EnvironmentObject var gameData: GameDataManager
    let gameType: MiniGameType
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent").opacity(0.2), Color("AppSecondaryAccent").opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: gameType.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(gameType.rawValue)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("AppTextPrimary"))
                    .lineLimit(1)
                
                Text(gameType.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color("AppTextSecondary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(Color("AppPrimaryAccent"))
                        Text("Best: \(gameData.getBestScore(for: gameType))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("AppTextSecondary"))
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 10))
                            .foregroundColor(Color("AppSecondaryAccent"))
                        Text("Last: \(gameData.getLastScore(for: gameType))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("AppTextSecondary"))
                    }
                }
            }
            
            Spacer()
            
            // Play button
            Image(systemName: "play.fill")
                .font(.system(size: 20))
                .foregroundColor(Color("AppTextPrimary"))
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
        }
        .padding(16)
        .background(Color("AppCardBackground"))
        .cornerRadius(20)
        .shadow(color: Color("AppSecondaryAccent").opacity(0.2), radius: 15, x: 0, y: 8)
        .padding(.horizontal, 20)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(icon: "square.grid.2x2.fill", title: "Arenas", isSelected: selectedTab == 0) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = 0
                }
            }
            
            TabBarButton(icon: "chart.bar.fill", title: "Statistics", isSelected: selectedTab == 1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = 1
                }
            }
            
            TabBarButton(icon: "gearshape.fill", title: "Settings", isSelected: selectedTab == 2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = 2
                }
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 30)
        .background(
            Color("AppCardBackground")
                .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: -5)
        )
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(isSelected ? Color("AppPrimaryAccent") : Color("AppTextSecondary"))
                
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(isSelected ? Color("AppPrimaryAccent") : Color("AppTextSecondary"))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Card Button Style
struct CardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

