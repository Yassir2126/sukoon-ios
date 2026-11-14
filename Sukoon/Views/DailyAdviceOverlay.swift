import SwiftUI

/// First open of the day: today's advice springs in over the app,
/// so it actually gets read before anything else.
struct DailyAdviceOverlay: View {
    let tip: String
    let streak: Int
    let onDismiss: () -> Void

    @State private var pop = false
    @State private var glow = false

    var body: some View {
        ZStack {
            Theme.night.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(Theme.lime.opacity(glow ? 0.45 : 0.2))
                        .frame(width: 96, height: 96)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: glow)
                    Circle()
                        .fill(Theme.lime)
                        .frame(width: 68, height: 68)
                    Image(systemName: "lightbulb.fill")
                        .font(.title)
                        .foregroundStyle(Theme.night)
                        .symbolEffect(.bounce, value: pop)
                }
                .padding(.top, 28)

                Text(loc("TODAY'S ADVICE", "CONSEIL DU JOUR"))
                    .font(.caption)
                    .tracking(3)
                    .foregroundStyle(Theme.deep.opacity(0.6))

                Text("\u{201C}\(tip)\u{201D}")
                    .font(.title3)
                    .fontDesign(.serif)
                    .italic()
                    .foregroundStyle(Theme.deep)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                if streak > 0 {
                    HStack(spacing: 6) {
                        FlickeringFlame()
                        Text(loc("\(streak) clean day\(streak > 1 ? "s" : "") — keep it burning", "\(streak) jour\(streak > 1 ? "s" : "") sans musique — garde la flamme"))
                            .font(.footnote.weight(.medium))
                    }
                    .foregroundStyle(Theme.deep.opacity(0.8))
                }

                Button(loc("Bismillah — let's go", "Bismillah — c'est parti")) {
                    onDismiss()
                }
                .font(.headline)
                .foregroundStyle(Theme.pale)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Theme.deep)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .frame(maxWidth: 340)
            .background(Theme.pale)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .cardShadow()
            .padding(.horizontal, 28)
            .scaleEffect(pop ? 1 : 0.6)
            .opacity(pop ? 1 : 0)
        }
        .onAppear {
            pop = false
            Haptics.tap()
            withAnimation(.spring(duration: 0.55, bounce: 0.45).delay(0.15)) {
                pop = true
            }
            glow = true
        }
    }
}
