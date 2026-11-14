import SwiftUI
import StoreKit

struct PaywallView: View {
    /// True when shown as the hard gate after the trial; false during onboarding.
    var isBlockingGate: Bool
    var onContinue: (() -> Void)?

    @EnvironmentObject private var subscriptions: SubscriptionManager
    @State private var selectedPlan: SubscriptionManager.Plan = .yearly

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.deep)
                    .padding(.top, 24)

                Text("Sukoon Premium")
                    .font(.title.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.deep)

                VStack(alignment: .leading, spacing: 10) {
                    FeatureRow(icon: "lock.fill", text: loc("Blocks Spotify, Apple Music, Amazon Music & more", "Bloque Spotify, Apple Music, Amazon Music et plus"))
                    FeatureRow(icon: "questionmark.circle.fill", text: loc("Unlock only by answering 10 Islam questions", "Débloque uniquement en répondant à 10 questions sur l\u{2019}Islam"))
                    FeatureRow(icon: "chart.line.uptrend.xyaxis", text: loc("Level up as your listening shrinks to zero", "Monte de niveau pendant que ton écoute descend à zéro"))
                    FeatureRow(icon: "bell.fill", text: loc("Daily progress reminders & practical advice", "Rappels quotidiens et conseils pratiques"))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .cardShadow()

                if subscriptions.monthly != nil || subscriptions.yearly != nil {
                    planCards
                    trialFootnote
                    purchaseButton
                } else if subscriptions.isLoading {
                    ProgressView()
                        .padding(.vertical, 30)
                } else {
                    Text(loc("Couldn't load the subscription. Check your connection.", "Impossible de charger l'abonnement. Vérifie ta connexion."))
                        .font(.footnote)
                        .foregroundStyle(Theme.deep.opacity(0.7))
                    Button(loc("Retry", "Réessayer")) { Task { await subscriptions.load() } }
                        .foregroundStyle(Theme.deep)
                }

                if let error = subscriptions.purchaseError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Button(loc("Restore purchases", "Restaurer les achats")) {
                    Task {
                        await subscriptions.restore()
                        if subscriptions.isSubscribed { onContinue?() }
                    }
                }
                .font(.footnote)
                .foregroundStyle(Theme.deep.opacity(0.8))

                HStack(spacing: 16) {
                    Link(loc("Privacy Policy", "Politique de confidentialité"), destination: Legal.privacyPolicy)
                    Text("·")
                    Link(loc("Terms of Use", "Conditions d\u{2019}utilisation"), destination: Legal.termsOfUse)
                }
                .font(.caption2)
                .foregroundStyle(Theme.deep.opacity(0.6))

                #if DEBUG
                Button(loc("Continue in test mode (dev build only)", "Continuer en mode test (version dev)")) {
                    subscriptions.unlockForTesting()
                    onContinue?()
                }
                .font(.caption)
                .foregroundStyle(Theme.deep.opacity(0.55))
                .padding(.top, 4)
                #endif
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(AnimatedGradientBackground())
    }

    // MARK: - Plan cards

    private var planCards: some View {
        HStack(spacing: 12) {
            PlanCard(
                title: loc("Annual", "Annuel"),
                badge: subscriptions.yearlySavingsPercent.map { loc("\($0)% OFF", "-\($0) %") },
                price: subscriptions.yearly?.displayPrice ?? "—",
                period: loc("/yr", "/an"),
                detail: subscriptions.yearlyPerMonthText.map { loc("= \($0)/mo", "= \($0)/mois") } ?? "",
                strikethrough: subscriptions.yearlyOriginalText.map { loc("Original \($0)/yr", "Au lieu de \($0)/an") },
                isSelected: selectedPlan == .yearly
            ) { selectedPlan = .yearly }

            PlanCard(
                title: loc("Monthly", "Mensuel"),
                badge: nil,
                price: subscriptions.monthly?.displayPrice ?? "—",
                period: loc("/mo", "/mois"),
                detail: loc("Billed monthly", "Facturé chaque mois"),
                strikethrough: nil,
                isSelected: selectedPlan == .monthly
            ) { selectedPlan = .monthly }
        }
    }

    private var trialFootnote: some View {
        Text(loc("1 week free, then \(selectedPriceText). Cancel anytime.", "1 semaine gratuite, puis \(selectedPriceText). Annulable à tout moment."))
            .font(.footnote)
            .foregroundStyle(Theme.deep.opacity(0.7))
    }

    private var selectedPriceText: String {
        guard let product = subscriptions.product(for: selectedPlan) else { return "—" }
        return "\(product.displayPrice)/\(selectedPlan == .yearly ? loc("year", "an") : loc("month", "mois"))"
    }

    private var purchaseButton: some View {
        Button(loc("Start free trial", "Commencer l\u{2019}essai gratuit")) {
            Task {
                await subscriptions.purchase(selectedPlan)
                if subscriptions.isSubscribed { onContinue?() }
            }
        }
        .buttonStyle(IntakePrimaryButtonStyle())
    }
}

// MARK: - Components

private struct PlanCard: View {
    let title: String
    let badge: String?
    let price: String
    let period: String
    let detail: String
    let strikethrough: String?
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.deep)
                    if let badge {
                        Text(badge)
                            .font(.caption2.bold())
                            .foregroundStyle(Theme.deep)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Theme.lime)
                            .clipShape(Capsule())
                    }
                }

                Label(loc("Support family sharing", "Partage familial inclus"), systemImage: "figure.2.and.child.holdinghands")
                    .font(.caption2)
                    .foregroundStyle(Theme.deep.opacity(0.6))
                    .lineLimit(1)

                Spacer(minLength: 8)

                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(price)
                        .font(.title3.bold())
                        .foregroundStyle(Theme.deep)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(period)
                        .font(.caption)
                        .foregroundStyle(Theme.deep.opacity(0.6))
                }

                Text(detail)
                    .font(.caption)
                    .foregroundStyle(Theme.deep.opacity(0.65))

                if let strikethrough {
                    Text(strikethrough)
                        .font(.caption2)
                        .strikethrough()
                        .foregroundStyle(Theme.deep.opacity(0.5))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Theme.deep : .clear, lineWidth: 2.5)
            }
            .cardShadow()
        }
        .buttonStyle(PressableButtonStyle())
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.deep)
                .frame(width: 24)
            Text(text)
                .font(.callout)
                .foregroundStyle(Theme.deep)
        }
    }
}
