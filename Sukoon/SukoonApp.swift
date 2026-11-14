import SwiftUI

@main
struct SukoonApp: App {
    @StateObject private var blocking = BlockingManager()
    @StateObject private var progressStore = ProgressStore()
    @StateObject private var subscriptions = SubscriptionManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(blocking)
                .environmentObject(progressStore)
                .environmentObject(subscriptions)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        blocking.refresh()
                        progressStore.refreshDailyAdvice()
                        NotificationManager.scheduleDailyReminders(
                            progress: progressStore.progress,
                            streak: progressStore.cleanStreak,
                            profile: progressStore.profile
                        )
                        Task { await subscriptions.refreshStatus() }
                    }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @EnvironmentObject private var subscriptions: SubscriptionManager

    var body: some View {
        if !progressStore.progress.hasCompletedOnboarding {
            OnboardingView()
        } else if !subscriptions.hasAccess && !subscriptions.isLoading {
            PaywallView(isBlockingGate: true)
        } else {
            MainTabView()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var progressStore: ProgressStore

    var body: some View {
        ZStack {
            TabView {
                HomeView()
                    .tabItem { Label("Home", systemImage: "house.fill") }
                StatsView()
                    .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
                BadgesView()
                    .tabItem { Label("Badges", systemImage: "rosette") }
                SettingsView()
                    .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            }
            .tint(Theme.deep)

            if let celebration = progressStore.celebrations.first {
                CelebrationOverlay(celebration: celebration) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        _ = progressStore.celebrations.removeFirst()
                    }
                }
                .id(celebration.id)
                .transition(.opacity)
                .zIndex(10)
            } else if progressStore.showDailyAdvice {
                DailyAdviceOverlay(
                    tip: progressStore.todaysTip,
                    streak: progressStore.cleanStreak
                ) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        progressStore.dismissDailyAdvice()
                    }
                }
                .transition(.opacity)
                .zIndex(9)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: progressStore.celebrations)
        .animation(.easeInOut(duration: 0.3), value: progressStore.showDailyAdvice)
    }
}
