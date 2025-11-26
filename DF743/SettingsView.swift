import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameData: GameDataManager
    @State private var showResetConfirmation = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Manage your arena data")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                
                // Quick stats summary
                VStack(spacing: 16) {
                    Text("Your Progress Summary")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        SettingsStatRow(
                            icon: "sparkles",
                            label: "Total Neon Shards",
                            value: "\(gameData.totalNeonShards)"
                        )
                        
                        SettingsStatRow(
                            icon: "gamecontroller.fill",
                            label: "Total Sessions",
                            value: "\(gameData.totalSessions)"
                        )
                        
                        SettingsStatRow(
                            icon: "flame.fill",
                            label: "Best Overall Streak",
                            value: "\(gameData.getOverallBestStreak())"
                        )
                        
                        SettingsStatRow(
                            icon: "crown.fill",
                            label: "Current Tier",
                            value: gameData.currentTier
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                // Reset section
                VStack(spacing: 16) {
                    Text("Data Management")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 16) {
                        // Info card
                        HStack(spacing: 12) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color("AppSecondaryAccent"))
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("All data is stored locally")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color("AppTextPrimary"))
                                
                                Text("Your progress is saved on this device only")
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(Color("AppTextSecondary"))
                            }
                            
                            Spacer()
                        }
                        .padding(16)
                        .background(Color("AppCardBackground"))
                        .cornerRadius(16)
                        
                        // Reset button
                        Button(action: {
                            showResetConfirmation = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.counterclockwise.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color.red.opacity(0.8))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Reset All Progress")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color("AppTextPrimary"))
                                    
                                    Text("Clear all stats and Neon Shards")
                                        .font(.system(size: 13, weight: .regular))
                                        .foregroundColor(Color("AppTextSecondary"))
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color("AppTextSecondary"))
                            }
                            .padding(16)
                            .background(Color("AppCardBackground"))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.red.opacity(0.3), lineWidth: 2)
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 30)
            }
            .padding(.bottom, 30)
        }
        .alert("Reset All Progress?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameData.resetAllProgress()
            }
        } message: {
            Text("This will clear all your stats, Neon Shards, and progress. This action cannot be undone.")
        }
    }
}

// MARK: - Settings Stat Row
struct SettingsStatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color("AppPrimaryAccent"))
                .frame(width: 32)
            
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color("AppTextSecondary"))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
        }
        .padding(16)
        .background(Color("AppCardBackground"))
        .cornerRadius(12)
    }
}

