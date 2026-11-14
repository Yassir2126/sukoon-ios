import SwiftUI
import FamilyControls

struct SettingsView: View {
    @EnvironmentObject private var blocking: BlockingManager
    @EnvironmentObject private var progressStore: ProgressStore
    @EnvironmentObject private var subscriptions: SubscriptionManager

    @State private var showPicker = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(loc("SETTINGS", "RÉGLAGES"))
                    .font(.caption)
                    .tracking(2.5)
                    .foregroundStyle(Theme.deep.opacity(0.6))
                    .padding(.top, 8)

                Text(loc("Your account", "Ton compte"))
                    .font(.title2.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.deep)

                accountCard
                blockingCard
                subscriptionCard
                legalCard
                deleteCard
            }
            .padding()
        }
        .background(AnimatedGradientBackground())
        .familyActivityPicker(isPresented: $showPicker, selection: $blocking.selection)
        .onChange(of: showPicker) { _, isShowing in
            // Re-apply shields with the new selection once the picker closes.
            if !isShowing && !blocking.isSessionActive {
                blocking.block()
            }
        }
        .confirmationDialog(
            loc("Delete your account?", "Supprimer ton compte ?"),
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(loc("Delete everything", "Tout supprimer"), role: .destructive) {
                blocking.reset()
                progressStore.deleteAllData()
            }
            Button(loc("Cancel", "Annuler"), role: .cancel) {}
        } message: {
            Text(loc("Your progress, stats, and app blocks will be permanently erased from this device. This cannot be undone.", "Ta progression, tes stats et les blocages seront définitivement effacés de cet appareil. C'est irréversible."))
        }
    }

    // MARK: - Cards

    private var accountCard: some View {
        SettingsCard(title: loc("ACCOUNT", "COMPTE")) {
            SettingsRow(label: loc("Name", "Prénom"), value: progressStore.profile.name.isEmpty ? "—" : progressStore.profile.name)
            if let start = progressStore.stats.startDate {
                SettingsDivider()
                SettingsRow(label: loc("Started", "Débuté le"), value: start.formatted(date: .abbreviated, time: .omitted))
            }
            SettingsDivider()
            SettingsRow(label: loc("Level", "Niveau"), value: "\(progressStore.progress.level) — \(progressStore.progress.levelTitle)")
            SettingsDivider()
            SettingsRow(label: loc("Pace", "Rythme"), value: progressStore.profile.pace.label)
            SettingsDivider()
            SettingsRow(label: loc("Usual listening", "Écoute habituelle"), value: progressStore.profile.usualDailyMinutes.asHoursMinutes + loc("/day", "/jour"))
        }
    }

    private var blockingCard: some View {
        SettingsCard(title: loc("BLOCKING", "BLOCAGE")) {
            SettingsButton(label: loc("Change blocked apps", "Modifier les applis bloquées"), icon: "music.note.list") {
                showPicker = true
            }
            SettingsDivider()
            SettingsButton(label: loc("Re-apply block now", "Réappliquer le blocage"), icon: "lock.fill") {
                blocking.block()
            }
        }
    }

    private var subscriptionCard: some View {
        SettingsCard(
            title: loc("SUBSCRIPTION", "ABONNEMENT"),
            footer: loc("Sukoon Premium: 1 week free, then $10.99/month or $104.99/year. Managed by the App Store.", "Sukoon Premium : 1 semaine gratuite, puis 10,99 $/mois ou 104,99 $/an. Géré par l'App Store.")
        ) {
            SettingsRow(label: loc("Status", "Statut"), value: subscriptions.isSubscribed ? loc("Active", "Actif") : loc("Inactive", "Inactif"))
            SettingsDivider()
            SettingsButton(label: loc("Manage subscription", "Gérer l'abonnement"), icon: "creditcard") {
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    UIApplication.shared.open(url)
                }
            }
            SettingsDivider()
            SettingsButton(label: loc("Restore purchases", "Restaurer les achats"), icon: "arrow.clockwise") {
                Task { await subscriptions.restore() }
            }
        }
    }

    private var legalCard: some View {
        SettingsCard(title: loc("LEGAL", "MENTIONS LÉGALES")) {
            SettingsButton(label: loc("Privacy Policy", "Politique de confidentialité"), icon: "hand.raised.fill") {
                UIApplication.shared.open(Legal.privacyPolicy)
            }
            SettingsDivider()
            SettingsButton(label: loc("Terms of Use", "Conditions d'utilisation"), icon: "doc.text") {
                UIApplication.shared.open(Legal.termsOfUse)
            }
        }
    }

    private var deleteCard: some View {
        SettingsCard(
            title: nil,
            footer: loc("Removes your profile, progress, stats, and app blocks from this device. Your subscription is separate — cancel it in Manage subscription, or it will keep renewing.", "Supprime ton profil, ta progression, tes stats et les blocages de cet appareil. Ton abonnement est séparé — annule-le dans Gérer l'abonnement, sinon il continuera d'être facturé.")
        ) {
            Button {
                showDeleteConfirmation = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "trash.fill")
                        .frame(width: 24)
                    Text(loc("Delete account & all data", "Supprimer le compte et les données"))
                        .font(.body.weight(.medium))
                    Spacer()
                }
                .foregroundStyle(.red)
                .padding(.vertical, 4)
            }
        }
    }
}

// MARK: - Components

private struct SettingsCard<Content: View>: View {
    var title: String?
    var footer: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.caption2)
                    .tracking(2)
                    .foregroundStyle(Theme.deep.opacity(0.55))
                    .padding(.horizontal, 4)
            }
            VStack(spacing: 10) {
                content
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .cardShadow()

            if let footer {
                Text(footer)
                    .font(.caption2)
                    .foregroundStyle(Theme.deep.opacity(0.55))
                    .padding(.horizontal, 4)
            }
        }
    }
}

private struct SettingsRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(Theme.deep)
            Spacer()
            Text(value)
                .foregroundStyle(Theme.deep.opacity(0.6))
                .multilineTextAlignment(.trailing)
        }
        .font(.body)
    }
}

private struct SettingsButton: View {
    let label: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(Theme.deep)
                    .frame(width: 24)
                Text(label)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.deep)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Theme.deep.opacity(0.4))
            }
            .padding(.vertical, 4)
        }
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.deep.opacity(0.1))
            .frame(height: 0.5)
    }
}
