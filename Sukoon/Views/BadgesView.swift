import SwiftUI

struct BadgesView: View {
    @EnvironmentObject private var progressStore: ProgressStore

    private var earned: [String: Date] { progressStore.stats.earnedBadges ?? [:] }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text(loc("YOUR BADGES", "TES BADGES"))
                    .font(.caption)
                    .tracking(2.5)
                    .foregroundStyle(Theme.deep.opacity(0.6))
                    .padding(.top, 8)

                Text(loc("\(earned.count) of \(Badges.all.count) unlocked", "\(earned.count) sur \(Badges.all.count) débloqués"))
                    .font(.title2.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.deep)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                    ForEach(Badges.all) { badge in
                        BadgeTile(badge: badge, isEarned: earned[badge.id] != nil)
                    }
                }
            }
            .padding()
        }
        .background(AnimatedGradientBackground())
    }
}

private struct BadgeTile: View {
    let badge: Badge
    let isEarned: Bool

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isEarned ? Theme.lime : Theme.deep.opacity(0.08))
                    .frame(width: 58, height: 58)
                Image(systemName: isEarned ? badge.icon : "lock.fill")
                    .font(.title3)
                    .foregroundStyle(isEarned ? Theme.deep : Theme.deep.opacity(0.35))
            }
            Text(badge.name)
                .font(.caption.bold())
                .foregroundStyle(Theme.deep.opacity(isEarned ? 1 : 0.5))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(badge.detail)
                .font(.caption2)
                .foregroundStyle(Theme.deep.opacity(isEarned ? 0.65 : 0.4))
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity)
        .background(Theme.card.opacity(isEarned ? 1 : 0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .cardShadow()
    }
}

// MARK: - Celebration overlay

/// Full-screen moment for level-ups and badge unlocks: dark backdrop,
/// particle burst, and the achievement springing in.
struct CelebrationOverlay: View {
    let celebration: Celebration
    let onDismiss: () -> Void

    @EnvironmentObject private var progressStore: ProgressStore
    @State private var pop = false

    var body: some View {
        ZStack {
            Theme.night.opacity(0.92)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()

                ZStack {
                    BurstView()
                    centerpiece
                        .scaleEffect(pop ? 1 : 0.2)
                        .rotationEffect(.degrees(pop ? 0 : -25))
                }

                titleBlock
                    .opacity(pop ? 1 : 0)
                    .offset(y: pop ? 0 : 20)

                Spacer()

                Button(loc("Alhamdulillah — continue", "Alhamdulillah — continuer")) {
                    onDismiss()
                }
                .font(.headline)
                .foregroundStyle(Theme.night)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Theme.lime)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .darkCardShadow()
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
                .opacity(pop ? 1 : 0)
            }
        }
        .onAppear {
            pop = false
            Haptics.success()
            withAnimation(.spring(duration: 0.7, bounce: 0.5).delay(0.1)) {
                pop = true
            }
        }
    }

    @ViewBuilder
    private var centerpiece: some View {
        switch celebration {
        case .levelUp(let level):
            ZStack {
                Circle()
                    .stroke(Theme.lime, lineWidth: 6)
                    .frame(width: 150, height: 150)
                Text("\(level)")
                    .font(.system(size: 72, weight: .bold, design: .serif))
                    .foregroundStyle(Theme.lime)
            }
        case .badge(let badgeID):
            ZStack {
                Circle()
                    .fill(Theme.lime)
                    .frame(width: 130, height: 130)
                Image(systemName: Badges.byID(badgeID)?.icon ?? "rosette")
                    .font(.system(size: 54))
                    .foregroundStyle(Theme.night)
            }
        }
    }

    @ViewBuilder
    private var titleBlock: some View {
        switch celebration {
        case .levelUp(let level):
            VStack(spacing: 8) {
                Text(loc("LEVEL UP", "NIVEAU SUPÉRIEUR"))
                    .font(.caption)
                    .tracking(3)
                    .foregroundStyle(Theme.pale.opacity(0.6))
                Text(UserProgress.title(for: level))
                    .font(.largeTitle.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.pale)
                Text(allowanceMessage(for: level))
                    .font(.callout)
                    .foregroundStyle(Theme.pale.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        case .badge(let badgeID):
            let badge = Badges.byID(badgeID)
            VStack(spacing: 8) {
                Text(loc("BADGE UNLOCKED", "BADGE DÉBLOQUÉ"))
                    .font(.caption)
                    .tracking(3)
                    .foregroundStyle(Theme.pale.opacity(0.6))
                Text(badge?.name ?? "Achievement")
                    .font(.largeTitle.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.pale)
                Text(badge?.detail ?? "")
                    .font(.callout)
                    .foregroundStyle(Theme.pale.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }

    private func allowanceMessage(for level: Int) -> String {
        let minutes = UserProgress.allowance(for: level, profile: progressStore.profile)
        return minutes == 0
            ? loc("You made it — no more music. May Allah keep your heart at peace.", "Tu y es arrivé — plus de musique. Qu'Allah garde ton cœur en paix.")
            : loc("Your daily allowance shrinks to \(minutes.asHoursMinutes). One step closer to freedom.", "Ton temps quotidien descend à \(minutes.asHoursMinutes). Un pas de plus vers la liberté.")
    }
}

/// A one-shot radial particle burst in the palette colors.
struct BurstView: View {
    @State private var burst = false

    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { index in
                Circle()
                    .fill(index % 3 == 0 ? Theme.pale : Theme.lime)
                    .frame(width: index % 2 == 0 ? 10 : 6)
                    .offset(y: burst ? -150 : -60)
                    .opacity(burst ? 0 : 1)
                    .rotationEffect(.degrees(Double(index) / 16 * 360))
            }
            Circle()
                .stroke(Theme.lime.opacity(burst ? 0 : 0.6), lineWidth: burst ? 2 : 10)
                .frame(width: burst ? 260 : 120)
        }
        .onAppear {
            burst = false
            withAnimation(.easeOut(duration: 1.0).delay(0.15)) {
                burst = true
            }
        }
    }
}
