import SwiftUI
import FamilyControls

struct OnboardingView: View {
    @EnvironmentObject private var blocking: BlockingManager
    @EnvironmentObject private var progressStore: ProgressStore
    @EnvironmentObject private var subscriptions: SubscriptionManager

    @State private var step = 0
    @State private var showPicker = false

    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    var body: some View {
        Group {
            switch step {
            case 0: welcome
            case 1:
                IntakeView { profile in
                    progressStore.profile = profile
                    step = 2
                }
            case 2: authorization
            case 3: pickApps
            case 4: notifications
            default: PaywallView(isBlockingGate: false, onContinue: finish)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity)
        .id(step)
        .animation(.easeInOut(duration: 0.4), value: step)
        .background(AnimatedGradientBackground())
        .familyActivityPicker(isPresented: $showPicker, selection: $blocking.selection)
    }

    private var welcome: some View {
        OnboardingPage(
            icon: "moon.stars.fill",
            title: loc("Salam, welcome to Sukoon", "Salam, bienvenue sur Sukoon"),
            text: loc("A gentle companion to help you leave music behind, step by step — replacing it with what brings your heart peace. Your daily allowance shrinks as you grow, until you're music-free, in shaa Allah.", "Un compagnon bienveillant pour délaisser la musique, pas à pas — en la remplaçant par ce qui apaise ton cœur. Ton temps quotidien diminue à mesure que tu progresses, jusqu'à être libéré de la musique, in shaa Allah.")
        ) {
            Button(loc("Begin the journey", "Commencer le voyage")) { step = 1 }
                .buttonStyle(IntakePrimaryButtonStyle())
        }
    }

    private var authorization: some View {
        OnboardingPage(
            icon: "lock.shield.fill",
            title: loc("Allow Screen Time access", "Autoriser Temps d'écran"),
            text: loc("Sukoon uses Apple's Screen Time to block your music apps. This stays fully on your device — nothing is shared with anyone.", "Sukoon utilise Temps d'écran d'Apple pour bloquer tes applis de musique. Tout reste sur ton appareil — rien n'est partagé avec personne.")
        ) {
            VStack(spacing: 12) {
                Button(blocking.isAuthorized ? loc("Authorized ✓", "Autorisé ✓") : loc("Grant access", "Autoriser l'accès")) {
                    Task {
                        await blocking.requestAuthorization()
                        if blocking.isAuthorized { step = 3 }
                    }
                }
                .buttonStyle(IntakePrimaryButtonStyle())

                if blocking.authorizationFailed {
                    Button(loc("Continue without blocking (test mode)", "Continuer sans blocage (mode test)")) {
                        step = 3
                    }
                    .font(.footnote)
                    .foregroundStyle(Theme.deep.opacity(0.7))
                    Text(loc("Screen Time isn't available on this build. The app works fully except real app blocking.", "Temps d'écran n'est pas disponible sur cette version. Tout fonctionne sauf le blocage réel des applis."))
                        .font(.caption2)
                        .foregroundStyle(Theme.deep.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
            }
        }
    }

    private var pickApps: some View {
        OnboardingPage(
            icon: "music.note.list",
            title: loc("Choose your music apps", "Choisis tes applis de musique"),
            text: loc("Select Spotify, Apple Music, Amazon Music, YouTube Music — or the whole Music category — and Sukoon will keep them blocked until you earn access.", "Sélectionne Spotify, Apple Music, Amazon Music, YouTube Music — ou toute la catégorie Musique — et Sukoon les gardera bloquées jusqu'à ce que tu mérites l'accès.")
        ) {
            VStack(spacing: 12) {
                Button(blocking.hasSelection ? loc("Change selection", "Modifier la sélection") : loc("Select apps to block", "Sélectionner les applis à bloquer")) {
                    showPicker = true
                }
                .buttonStyle(IntakePrimaryButtonStyle())

                if blocking.hasSelection || isSimulator || blocking.authorizationFailed {
                    Button(loc("Continue", "Continuer")) { step = 4 }
                        .font(.headline)
                        .foregroundStyle(Theme.deep)
                }
            }
        }
    }

    private var notifications: some View {
        OnboardingPage(
            icon: "bell.badge.fill",
            title: loc("Daily encouragement", "Encouragement quotidien"),
            text: loc("Get one reminder each evening with your progress and practical advice to stay strong.", "Reçois chaque soir un rappel avec ta progression et un conseil pratique pour tenir bon.")
        ) {
            Button(loc("Enable reminders", "Activer les rappels")) {
                Task {
                    await NotificationManager.requestPermission()
                    step = 5
                }
            }
            .buttonStyle(IntakePrimaryButtonStyle())
        }
    }

    private func finish() {
        progressStore.completeOnboarding()
        blocking.block()
        NotificationManager.scheduleDailyReminders(
            progress: progressStore.progress,
            streak: progressStore.cleanStreak,
            profile: progressStore.profile
        )
    }
}

struct OnboardingPage<Actions: View>: View {
    let icon: String
    let title: String
    let text: String
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(Theme.deep)
            Text(title)
                .font(.title.bold())
                .foregroundStyle(Theme.deep)
                .multilineTextAlignment(.center)
            Text(text)
                .font(.body)
                .foregroundStyle(Theme.deep.opacity(0.75))
                .multilineTextAlignment(.center)
            Spacer()
            actions
            Spacer().frame(height: 60)
        }
        .padding(.horizontal, 32)
    }
}
