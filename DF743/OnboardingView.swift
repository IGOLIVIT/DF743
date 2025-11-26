import SwiftUI

struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @State private var currentPage = 0
    @State private var animationPhase: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Animated background
            AnimatedNeonBackground(phase: animationPhase)
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < 2 {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showOnboarding = false
                            }
                        }) {
                            Text("Skip")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color("AppTextSecondary"))
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                        }
                    }
                }
                .padding(.top, 50)
                
                // Content
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    
                    OnboardingPage2()
                        .tag(1)
                    
                    OnboardingPage3(showOnboarding: $showOnboarding)
                        .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: true)) {
                animationPhase = 1
            }
        }
    }
}

// MARK: - Animated Background
struct AnimatedNeonBackground: View {
    let phase: CGFloat
    
    var body: some View {
        ZStack {
            Color("AppPrimaryBackground")
                .ignoresSafeArea()
            
            // Floating neon shapes
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("AppPrimaryAccent").opacity(0.3),
                            Color("AppPrimaryAccent").opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .offset(x: -100 + phase * 50, y: -200 + phase * 30)
                .blur(radius: 40)
            
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("AppSecondaryAccent").opacity(0.3),
                            Color("AppSecondaryAccent").opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 180
                    )
                )
                .frame(width: 350, height: 350)
                .offset(x: 150 - phase * 40, y: 250 - phase * 50)
                .blur(radius: 40)
        }
    }
}

// MARK: - Page 1
struct OnboardingPage1: View {
    @State private var glowOpacity: Double = 0.3
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color("AppSecondaryAccent").opacity(0.2))
                    .frame(width: 180, height: 180)
                
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 180, height: 180)
                    .opacity(glowOpacity)
                
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    glowOpacity = 1.0
                }
            }
            
            // Title
            Text("Enter a neon arena of quick challenges")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Description
            Text("Experience fast-paced focus and reaction challenges united by stunning neon visuals")
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Page 2
struct OnboardingPage2: View {
    @State private var barHeights: [CGFloat] = [0.3, 0.6, 0.4, 0.8, 0.5]
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Animated bars
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(0..<5, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: 40, height: 120 * barHeights[index])
                }
            }
            .frame(height: 140)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    barHeights = [0.8, 0.4, 0.9, 0.5, 0.7]
                }
            }
            
            // Title
            Text("Track your progress")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Description
            Text("Every session counts. View your best scores, longest streaks, and earn Neon Shards as you improve")
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Page 3
struct OnboardingPage3: View {
    @Binding var showOnboarding: Bool
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color("AppSecondaryAccent").opacity(0.2))
                    .frame(width: 180, height: 180)
                
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color("AppPrimaryAccent"), lineWidth: 3)
                    .frame(width: 180, height: 180)
                    .scaleEffect(pulseScale)
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color("AppPrimaryAccent"), Color("AppSecondaryAccent")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    pulseScale = 1.1
                }
            }
            
            // Title
            Text("Get started")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            // Description
            Text("Everything is local and simple. Jump into any arena, challenge yourself, and watch your skills grow")
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
            
            // Start button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showOnboarding = false
                }
            }) {
                Text("Start")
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
            .padding(.bottom, 60)
        }
    }
}

