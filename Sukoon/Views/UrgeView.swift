import SwiftUI

/// The panic button screen: 2 minutes of guided breathing with dhikr,
/// for the moment the urge to listen hits.
struct UrgeView: View {
    let onFinish: () -> Void

    @EnvironmentObject private var progressStore: ProgressStore

    private let totalSeconds = 120
    private let cycle = 14 // 4s in, 4s hold, 6s out

    private let adhkar = [
        "SubhanAllah",
        "Alhamdulillah",
        "La ilaha illa Allah",
        "Allahu Akbar",
        "Astaghfirullah",
        "La hawla wa la quwwata illa billah",
        "SubhanAllahi wa bihamdihi",
        "Hasbunallahu wa ni'mal wakil",
    ]

    @State private var elapsed = 0
    @State private var breathScale: CGFloat = 0.6
    @State private var done = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var phase: String {
        let t = elapsed % cycle
        if t < 4 { return loc("Breathe in…", "Inspire…") }
        if t < 8 { return loc("Hold…", "Retiens…") }
        return loc("Breathe out slowly…", "Expire lentement…")
    }

    private var currentDhikr: String {
        adhkar[(elapsed / cycle) % adhkar.count]
    }

    var body: some View {
        VStack(spacing: 24) {
            Text(loc("\u{201C}Verily, in the remembrance of Allah do hearts find rest.\u{201D}", "« C'est par l'évocation d'Allah que les cœurs s'apaisent. »"))
                .font(.callout)
                .fontDesign(.serif)
                .italic()
                .foregroundStyle(Theme.pale.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 40)
            Text(loc("Quran 13:28", "Coran 13:28"))
                .font(.caption2)
                .foregroundStyle(Theme.pale.opacity(0.5))

            Spacer()

            if done {
                completed
            } else {
                breathing
            }

            Spacer()

            Button(done ? loc("Alhamdulillah — I'm at peace", "Alhamdulillah — je suis apaisé") : loc("I'm okay now", "Ça va mieux")) {
                onFinish()
            }
            .font(.headline)
            .foregroundStyle(done ? Theme.night : Theme.pale.opacity(0.7))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(done ? AnyShapeStyle(Theme.lime) : AnyShapeStyle(Theme.darkCard))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .darkCardShadow()
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AnimatedGradientBackground(style: .dark))
        .onReceive(timer) { _ in
            guard !done else { return }
            elapsed += 1
            updateBreath()
            if elapsed >= totalSeconds {
                done = true
                Haptics.success()
                progressStore.recordUrgeResisted()
            }
        }
        .onAppear { updateBreath() }
    }

    private var breathing: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .stroke(Theme.lime.opacity(0.25), lineWidth: 2)
                    .frame(width: 240, height: 240)
                Circle()
                    .fill(Theme.lime.opacity(0.18))
                    .frame(width: 240, height: 240)
                    .scaleEffect(breathScale)
                Circle()
                    .fill(Theme.lime.opacity(0.35))
                    .frame(width: 150, height: 150)
                    .scaleEffect(breathScale)
                Text(currentDhikr)
                    .font(.title3.bold())
                    .fontDesign(.serif)
                    .foregroundStyle(Theme.pale)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Text(phase)
                .font(.headline)
                .foregroundStyle(Theme.pale.opacity(0.85))

            Text(loc("The craving passes. \(max(0, totalSeconds - elapsed))s", "L'envie passe. \(max(0, totalSeconds - elapsed)) s"))
                .font(.caption)
                .foregroundStyle(Theme.pale.opacity(0.5))
                .monospacedDigit()
        }
    }

    private var completed: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.lime)
                .symbolEffect(.bounce, value: done)
            Text(loc("You made it through.", "Tu as tenu bon."))
                .font(.title.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.pale)
            Text(loc("Allah saw you resist — and He never lets a sacrifice go unrewarded. +5 XP", "Allah t'a vu résister — et Il ne laisse aucun sacrifice sans récompense. +5 XP"))
                .font(.callout)
                .foregroundStyle(Theme.pale.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    private func updateBreath() {
        let t = elapsed % cycle
        if t == 0 {
            withAnimation(.easeInOut(duration: 4)) { breathScale = 1.0 }
        } else if t == 8 {
            withAnimation(.easeInOut(duration: 6)) { breathScale = 0.6 }
        }
    }
}
