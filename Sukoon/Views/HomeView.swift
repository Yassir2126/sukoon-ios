import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var blocking: BlockingManager
    @EnvironmentObject private var progressStore: ProgressStore

    @State private var showQuiz = false
    @State private var showUrge = false
    @State private var showLibrary = false
    @State private var showCalendar = false
    @State private var showAppPicker = false
    @State private var arrowNudge = false
    @State private var tickingUntil: Date?
    @State private var tickStart = Date()
    @State private var hourglassSpin: Double = 0
    @State private var sparkleTrigger = 0
    @State private var showSlipConfirm = false
    @State private var showSlipComfort = false

    private var progress: UserProgress { progressStore.progress }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                WeekStripCard(days: progressStore.stats.days) {
                    Haptics.tap()
                    showCalendar = true
                }
                progressCard
                infoSquares
                unlockSection
                actionSquares
                tipCard
                slipButton
            }
            .padding()
        }
        .background(AnimatedGradientBackground())
        .fullScreenCover(isPresented: $showUrge) {
            UrgeView { showUrge = false }
        }
        .sheet(isPresented: $showLibrary) {
            LibraryView()
        }
        .sheet(isPresented: $showCalendar) {
            CalendarSheetView()
        }
        .familyActivityPicker(isPresented: $showAppPicker, selection: $blocking.selection)
        .onChange(of: showAppPicker) { _, isShowing in
            // Re-apply shields with the new selection once the picker closes.
            if !isShowing && !blocking.isSessionActive {
                blocking.block()
            }
        }
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView { passed in
                showQuiz = false
                if passed {
                    let minutes = blocking.remainingMinutes(allowance: progressStore.dailyAllowedMinutes)
                    guard minutes > 0 else { return }
                    progressStore.recordSessionStart(minutes: minutes)
                    blocking.startListeningSession(allowedMinutes: minutes)
                }
            }
        }
        .confirmationDialog(
            loc("Log a slip?", "Signaler un écart ?"),
            isPresented: $showSlipConfirm,
            titleVisibility: .visible
        ) {
            Button(loc("Yes, I listened to music today", "Oui, j\u{2019}ai écouté de la musique aujourd\u{2019}hui"), role: .destructive) {
                progressStore.recordSlip()
                showSlipComfort = true
            }
            Button(loc("Cancel", "Annuler"), role: .cancel) {}
        } message: {
            Text(loc("This marks today on your calendar and resets your clean streak. Honesty is the first step back.", "Cela marque ta journée sur le calendrier et remet ta série à zéro. L\u{2019}honnêteté est le premier pas du retour."))
        }
        .alert(loc("May Allah accept your return 🌙", "Qu\u{2019}Allah accepte ton retour 🌙"), isPresented: $showSlipComfort) {
            Button("Alhamdulillah") {}
        } message: {
            Text(loc("A slip is not the end of the journey — the door of tawbah is always open. Your honesty today is worth more than a perfect-looking streak. Start again; Allah loves those who return.", "Un écart n\u{2019}est pas la fin du voyage — la porte du tawbah est toujours ouverte. Ton honnêteté vaut plus qu\u{2019}une série parfaite en apparence. Recommence ; Allah aime ceux qui reviennent."))
        }
        .onReceive(Timer.publish(every: 20, on: .main, in: .common).autoconnect()) { _ in
            // Test mode only: re-block when the wall-clock countdown hits zero.
            if blocking.isSessionActive, !blocking.isAuthorized,
               blocking.remainingMinutes(allowance: progressStore.dailyAllowedMinutes) == 0 {
                SharedStore.limitHitDate = Date()
                blocking.block()
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "leaf.fill")
                .font(.title3)
                .foregroundStyle(Theme.deep)
            Text("Salam, \(progress.hasCompletedOnboarding && !progressStore.profile.name.isEmpty ? progressStore.profile.name : loc("friend", "ami"))")
                .font(.title2.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.deep)
            Spacer()
        }
        .padding(.top, 4)
    }

    private var progressCard: some View {
        Button {
            Haptics.tap()
            sparkleTrigger += 1
        } label: {
            progressCardContent
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var progressCardContent: some View {
        VStack(spacing: 14) {
            Text(loc("YOUR PROGRESS", "TA PROGRESSION"))
                .font(.caption)
                .tracking(2.5)
                .foregroundStyle(Theme.deep.opacity(0.6))

            XPRing(
                level: progress.level,
                progress: progress.isMusicFree ? 1 : Double(progress.xp) / Double(progress.xpToNextLevel),
                isMusicFree: progress.isMusicFree,
                sparkleTrigger: sparkleTrigger
            )

            Text(progress.levelTitle)
                .font(.title2.bold())
                .fontDesign(.serif)
                .foregroundStyle(Theme.deep)

            HStack(spacing: 6) {
                FlickeringFlame()
                Text(loc("\(progressStore.cleanStreak) Day Clean Streak", "\(progressStore.cleanStreak) jours sans musique"))
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(Theme.deep)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Theme.lime.opacity(0.45))
            .clipShape(Capsule())

            if !progress.isMusicFree {
                Text(loc("\(progress.xp) / \(progress.xpToNextLevel) XP to next level", "\(progress.xp) / \(progress.xpToNextLevel) XP avant le prochain niveau"))
                    .font(.caption)
                    .foregroundStyle(Theme.deep.opacity(0.65))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }

    /// Two rounded-square tiles: lock status (tap to pick apps) + live countdown.
    private var infoSquares: some View {
        HStack(spacing: 12) {
            Button {
                Haptics.tap()
                showAppPicker = true
            } label: {
                SquareTile(
                    icon: blocking.isSessionActive ? "lock.open.fill" : "lock.fill",
                    iconOnDark: false
                ) {
                    Text(blocking.isSessionActive ? loc("Session", "Session") : loc("Blocked", "Bloqué"))
                        .font(.title3.bold())
                        .foregroundStyle(Theme.deep)
                    Text(loc("tap to choose apps", "touche pour choisir les applis"))
                        .font(.caption)
                        .foregroundStyle(Theme.deep.opacity(0.6))
                }
            }
            .buttonStyle(PressableButtonStyle())

            timeSquare
        }
    }

    /// The countdown tile: tap it and the hourglass flips while the digits
    /// tick down second-by-second for a few seconds.
    private var timeSquare: some View {
        Button {
            Haptics.tap()
            tickStart = Date()
            tickingUntil = Date().addingTimeInterval(6)
            withAnimation(.spring(duration: 0.7, bounce: 0.45)) {
                hourglassSpin += 180
            }
        } label: {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let ticking = (tickingUntil ?? .distantPast) > context.date
                let text = remainingText(at: context.date, ticking: ticking)

                VStack(alignment: .leading, spacing: 4) {
                    Image(systemName: hourglassSymbol(at: context.date, ticking: ticking))
                        .font(.body)
                        .foregroundStyle(Theme.deep)
                        .frame(width: 40, height: 40)
                        .background(Theme.lime.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .rotationEffect(.degrees(hourglassSpin))
                    Spacer(minLength: 8)
                    Text(text)
                        .font(.title3.bold())
                        .monospacedDigit()
                        .foregroundStyle(Theme.deep)
                        .contentTransition(.numericText(countsDown: true))
                        .animation(.snappy(duration: 0.3), value: text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(loc("left today", "restant aujourd\u{2019}hui"))
                        .font(.caption)
                        .foregroundStyle(Theme.deep.opacity(0.6))
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .aspectRatio(1.25, contentMode: .fit)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .cardShadow()
            }
        }
        .buttonStyle(PressableButtonStyle())
    }

    private func hourglassSymbol(at date: Date, ticking: Bool) -> String {
        guard ticking else { return "hourglass" }
        // Sand flows: alternate top/bottom every second while ticking.
        return Int(date.timeIntervalSinceReferenceDate) % 2 == 0
            ? "hourglass.tophalf.filled"
            : "hourglass.bottomhalf.filled"
    }

    private func remainingText(at date: Date, ticking: Bool) -> String {
        if progress.isMusicFree { return "0m" }

        var seconds = blocking.remainingSeconds(allowance: progressStore.dailyAllowedMinutes, at: date)
        if ticking && !blocking.isSessionActive {
            // No session consuming time: tick a short preview countdown instead,
            // then snap back to the true value when the animation ends.
            seconds = max(0, seconds - Int(date.timeIntervalSince(tickStart)))
        }

        guard ticking else { return (seconds / 60).asHoursMinutes }

        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        if h > 0 { return "\(h)h \(m)m \(String(format: "%02d", s))s" }
        if m > 0 { return "\(m)m \(String(format: "%02d", s))s" }
        return "\(s)s"
    }

    @ViewBuilder
    private var unlockSection: some View {
        if progress.isMusicFree {
            congratsCard
        } else if blocking.isSessionActive {
            Button {
                blocking.block()
                progressStore.recordEarlyReblock()
            } label: {
                HStack {
                    Image(systemName: "lock.fill")
                    Text(loc("END SESSION & RE-BLOCK NOW", "TERMINER ET REBLOQUER"))
                        .tracking(1.5)
                }
                .font(.subheadline.bold())
                .foregroundStyle(Theme.deep)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Theme.lime.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .cardShadow()
            }
            .buttonStyle(PressableButtonStyle())
        } else if blocking.hasHitLimitToday || blocking.remainingMinutes(allowance: progressStore.dailyAllowedMinutes) == 0 {
            HStack(spacing: 10) {
                Image(systemName: "hourglass.tophalf.filled")
                Text(loc("Today's allowance is used up. Try again tomorrow — you've got this.", "Le temps du jour est épuisé. Réessaie demain — tu peux le faire."))
                    .font(.callout)
            }
            .foregroundStyle(Theme.deep)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
        } else if progressStore.isQuizCoolingDown {
            HStack(spacing: 10) {
                Image(systemName: "clock.badge.xmark")
                Text(loc("Too many attempts. Review your knowledge and try again at \(progressStore.quizCooldownEndText).", "Trop de tentatives. Révise et réessaie à \(progressStore.quizCooldownEndText)."))
                    .font(.callout)
            }
            .foregroundStyle(Theme.deep)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .cardShadow()
        } else {
            Button {
                Haptics.tap()
                showQuiz = true
            } label: {
                HStack {
                    Text(loc("ANSWER 10 QUESTIONS TO UNLOCK", "RÉPONDS À 10 QUESTIONS POUR DÉBLOQUER"))
                        .tracking(1.5)
                    Image(systemName: "arrow.right")
                        .offset(x: arrowNudge ? 6 : 0)
                        .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: arrowNudge)
                        .onAppear { arrowNudge = true }
                }
                .font(.subheadline.bold())
                .foregroundStyle(Theme.lime)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)
                .background(Theme.deep)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .cardShadow()
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    /// Two rounded-square action tiles: the urge exercise and the library.
    private var actionSquares: some View {
        HStack(spacing: 12) {
            Button {
                Haptics.thump()
                showUrge = true
            } label: {
                SquareTile(icon: "wind", iconOnDark: true, background: Theme.night) {
                    Text(loc("Feeling the urge?", "Une envie de musique ?"))
                        .font(.headline)
                        .foregroundStyle(Theme.pale)
                    Text(loc("2 minutes of dhikr", "2 minutes de dhikr"))
                        .font(.caption)
                        .foregroundStyle(Theme.pale.opacity(0.7))
                }
            }
            .buttonStyle(PressableButtonStyle())

            Button {
                Haptics.tap()
                showLibrary = true
            } label: {
                SquareTile(icon: "headphones", iconOnDark: false) {
                    Text(loc("Replace the silence", "Remplace le silence"))
                        .font(.headline)
                        .foregroundStyle(Theme.deep)
                    Text(loc("Quran · nasheeds · more", "Coran · nasheeds · plus"))
                        .font(.caption)
                        .foregroundStyle(Theme.deep.opacity(0.6))
                }
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    /// Deliberately quiet: honesty should be easy, not shameful.
    private var slipButton: some View {
        Button {
            Haptics.tap()
            showSlipConfirm = true
        } label: {
            Text(loc("I listened outside the app — log it honestly", "J\u{2019}ai écouté en dehors de l\u{2019}app — je l\u{2019}avoue honnêtement"))
                .font(.footnote)
                .underline()
                .foregroundStyle(Theme.deep.opacity(0.55))
        }
        .padding(.top, 2)
    }

    private var congratsCard: some View {
        VStack(spacing: 8) {
            Text("🌙")
                .font(.largeTitle)
            Text(loc("You've reached the music-free level.", "Tu as atteint le niveau sans musique."))
                .font(.headline)
                .fontDesign(.serif)
                .foregroundStyle(Theme.deep)
            Text(loc("May Allah keep you steadfast. The apps stay blocked — and your heart stays at peace.", "Qu\u{2019}Allah te garde constant. Les applis restent bloquées — et ton cœur en paix."))
                .font(.caption)
                .foregroundStyle(Theme.deep.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }

    private var tipCard: some View {
        VStack(spacing: 12) {
            Text(loc("TODAY'S ADVICE", "CONSEIL DU JOUR"))
                .font(.caption)
                .tracking(2.5)
                .foregroundStyle(Theme.deep.opacity(0.6))
            Text("\u{201C}\(progressStore.todaysTip)\u{201D}")
                .font(.title3)
                .fontDesign(.serif)
                .italic()
                .foregroundStyle(Theme.deep)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }
}

/// Circular XP gauge: a 270° arc that fills with lime as XP grows,
/// with the level number in the center.
struct XPRing: View {
    let level: Int
    let progress: Double
    var isMusicFree = false
    var sparkleTrigger = 0

    @State private var animated: Double = 0

    private let arcFraction = 0.75
    private let lineWidth: CGFloat = 18

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: arcFraction)
                .stroke(Theme.deep.opacity(0.12), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))

            Circle()
                .trim(from: 0, to: arcFraction * min(max(animated, 0.02), 1))
                .stroke(Theme.lime, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))

            VStack(spacing: 2) {
                if isMusicFree {
                    Text("🌙")
                        .font(.system(size: 44))
                } else {
                    Text("\(level)")
                        .font(.system(size: 56, weight: .bold, design: .serif))
                        .foregroundStyle(Theme.deep)
                }
                Text(loc("LEVEL", "NIVEAU"))
                    .font(.caption2)
                    .tracking(3)
                    .foregroundStyle(Theme.deep.opacity(0.55))
            }
        }
        .frame(width: 180, height: 180)
        .overlay {
            SparkleBurst(trigger: sparkleTrigger, progress: progress, arcFraction: arcFraction)
        }
        .onAppear {
            animated = 0
            withAnimation(.easeOut(duration: 1.2).delay(0.15)) {
                animated = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: 0.8)) {
                animated = newValue
            }
        }
        .onChange(of: sparkleTrigger) { _, _ in
            // Re-sweep the arc while the sparkles pop.
            animated = 0
            withAnimation(.easeOut(duration: 1.0).delay(0.05)) {
                animated = progress
            }
        }
    }
}

/// A one-shot twinkle of little sparkles scattered along the filled XP arc.
private struct SparkleBurst: View {
    let trigger: Int
    let progress: Double
    let arcFraction: Double

    var body: some View {
        ZStack {
            if trigger > 0 {
                ForEach(makeSpecs(), id: \.id) { spec in
                    SparkleView(spec: spec)
                }
            }
        }
        .id(trigger)
        .allowsHitTesting(false)
    }

    private func makeSpecs() -> [SparkleSpec] {
        var rng = SeededRandom(seed: UInt64(trigger &+ 7))
        // The arc starts at 135° and sweeps clockwise over the filled fraction.
        let sweep = max(arcFraction * 360 * progress, 30)
        return (0..<12).map { index in
            let angle = 135 + rng.next(in: 0...sweep)
            return SparkleSpec(
                id: index,
                angleRadians: angle * .pi / 180,
                radius: rng.next(in: 66...96),
                size: rng.next(in: 7...15),
                delay: rng.next(in: 0...0.55),
                isPale: index % 3 == 0
            )
        }
    }
}

private struct SparkleSpec {
    let id: Int
    let angleRadians: Double
    let radius: Double
    let size: Double
    let delay: Double
    let isPale: Bool
}

private struct SparkleView: View {
    let spec: SparkleSpec

    @State private var visible = false
    @State private var gone = false

    var body: some View {
        Image(systemName: "sparkle")
            .font(.system(size: spec.size))
            .foregroundStyle(spec.isPale ? Theme.deep.opacity(0.55) : Theme.lime)
            .scaleEffect(gone ? 1.5 : (visible ? 1 : 0.1))
            .opacity(gone ? 0 : (visible ? 1 : 0))
            .offset(
                x: cos(spec.angleRadians) * (spec.radius + (gone ? 16 : 0)),
                y: sin(spec.angleRadians) * (spec.radius + (gone ? 16 : 0))
            )
            .onAppear {
                withAnimation(.spring(duration: 0.35, bounce: 0.5).delay(spec.delay)) {
                    visible = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + spec.delay + 0.5) {
                    withAnimation(.easeOut(duration: 0.55)) { gone = true }
                }
            }
    }
}

/// Tiny deterministic RNG so each tap scatters the sparkles differently.
private struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 6364136223846793005 &+ 1442695040888963407 }
    mutating func next(in range: ClosedRange<Double>) -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        let unit = Double(state >> 11) / Double(1 << 53)
        return range.lowerBound + unit * (range.upperBound - range.lowerBound)
    }
}

/// A rounded-square tile: lime icon chip top-left, content bottom-left.
struct SquareTile<Content: View>: View {
    let icon: String
    let iconOnDark: Bool
    var background: Color = Theme.card
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(iconOnDark ? Theme.night : Theme.deep)
                .frame(width: 40, height: 40)
                .background(Theme.lime.opacity(iconOnDark ? 1 : 0.6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            Spacer(minLength: 8)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aspectRatio(1.25, contentMode: .fit)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .cardShadow()
    }
}

/// A compact strip of the current week: weekday letters on top, days below.
/// Rolls over automatically each week; tap to open the full calendar.
struct WeekStripCard: View {
    let days: [String: DayRecord]
    let onTap: () -> Void

    private let calendar = Calendar.current

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                HStack {
                    Text(loc("THIS WEEK", "CETTE SEMAINE"))
                        .font(.caption)
                        .tracking(2.5)
                        .foregroundStyle(Theme.deep.opacity(0.6))
                    Spacer()
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundStyle(Theme.deep.opacity(0.5))
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(Theme.deep.opacity(0.4))
                }

                HStack(spacing: 0) {
                    ForEach(weekDates, id: \.self) { date in
                        dayColumn(for: date)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .cardShadow()
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var weekDates: [Date] {
        let today = calendar.startOfDay(for: Date())
        let offset = (calendar.component(.weekday, from: today) - calendar.firstWeekday + 7) % 7
        guard let start = calendar.date(byAdding: .day, value: -offset, to: today) else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    @ViewBuilder
    private func dayColumn(for date: Date) -> some View {
        let record = days[SharedStore.dayKey(date)]
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > Date()
        let listened = record?.listened == true
        let clean = record?.opened == true && !listened

        VStack(spacing: 8) {
            Text(weekdayLetter(for: date))
                .font(.caption2.weight(.medium))
                .foregroundStyle(Theme.deep.opacity(0.5))

            Text("\(calendar.component(.day, from: date))")
                .font(.subheadline.weight(isToday ? .bold : .medium))
                .foregroundStyle(listened ? Theme.lime : Theme.deep.opacity(isFuture ? 0.35 : 0.9))
                .frame(width: 36, height: 36)
                .background(listened ? Theme.deep : (clean ? Theme.lime.opacity(0.6) : .clear))
                .clipShape(Circle())
                .overlay {
                    if isToday {
                        Circle().stroke(Theme.deep, lineWidth: 2)
                    }
                }
        }
    }

    private func weekdayLetter(for date: Date) -> String {
        let symbols = calendar.veryShortWeekdaySymbols
        return symbols[calendar.component(.weekday, from: date) - 1]
    }
}

/// Full calendar sheet: streak summary + month-by-month history.
struct CalendarSheetView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    @State private var month = Date()

    private let calendar = Calendar.current

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    streakSummary

                    HStack {
                        Button {
                            Haptics.tap()
                            changeMonth(by: -1)
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundStyle(canGoBack ? Theme.deep : Theme.deep.opacity(0.25))
                                .frame(width: 44, height: 44)
                        }
                        .disabled(!canGoBack)

                        Spacer()

                        Button {
                            Haptics.tap()
                            changeMonth(by: 1)
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.headline)
                                .foregroundStyle(canGoForward ? Theme.deep : Theme.deep.opacity(0.25))
                                .frame(width: 44, height: 44)
                        }
                        .disabled(!canGoForward)
                    }
                    .overlay {
                        Text(month.formatted(.dateTime.month(.wide).year()))
                            .font(.title3.bold())
                            .fontDesign(.serif)
                            .foregroundStyle(Theme.deep)
                    }

                    MonthCalendarCard(days: progressStore.stats.days, month: month)
                }
                .padding()
            }
            .background(AnimatedGradientBackground())
            .navigationTitle(loc("Your journey", "Ton parcours"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Theme.deep)
                }
            }
        }
    }

    private var streakSummary: some View {
        HStack(spacing: 12) {
            summaryTile(value: "\(progressStore.cleanStreak)", label: loc("Current streak", "Série actuelle")) {
                FlickeringFlame(size: .body)
            }
            summaryTile(value: "\(progressStore.stats.bestCleanStreak())", label: loc("Best streak", "Meilleure série")) {
                Image(systemName: "trophy.fill").font(.body).foregroundStyle(Theme.deep)
            }
            summaryTile(value: "\(progressStore.stats.cleanDays)", label: loc("Clean days", "Jours sans musique")) {
                Image(systemName: "leaf.fill").font(.body).foregroundStyle(Theme.deep)
            }
        }
    }

    private func summaryTile(value: String, label: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(spacing: 6) {
            icon()
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(Theme.deep)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Theme.deep.opacity(0.6))
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .cardShadow()
    }

    private var canGoBack: Bool {
        guard let start = progressStore.stats.startDate,
              let previous = calendar.date(byAdding: .month, value: -1, to: month) else { return false }
        let startMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: start)) ?? start
        let previousMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: previous)) ?? previous
        return previousMonth >= startMonth
    }

    private var canGoForward: Bool {
        guard let next = calendar.date(byAdding: .month, value: 1, to: month) else { return false }
        return calendar.compare(next, to: Date(), toGranularity: .month) != .orderedDescending
    }

    private func changeMonth(by value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: month) {
            month = newMonth
        }
    }
}

/// A month of history: lime = clean day, deep teal = listened, ring = today.
struct MonthCalendarCard: View {
    let days: [String: DayRecord]
    var month: Date = Date()

    private let calendar = Calendar.current

    var body: some View {
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) ?? month
        let dayCount = calendar.range(of: .day, in: .month, for: firstOfMonth)?.count ?? 30
        let leading = (calendar.component(.weekday, from: firstOfMonth) - calendar.firstWeekday + 7) % 7

        VStack(spacing: 12) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 8) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Theme.deep.opacity(0.5))
                }
                ForEach(0..<leading, id: \.self) { _ in
                    Color.clear.frame(height: 30)
                }
                ForEach(1...dayCount, id: \.self) { day in
                    dayCell(day: day, firstOfMonth: firstOfMonth)
                }
            }

            HStack(spacing: 16) {
                legendDot(color: Theme.lime.opacity(0.8), label: loc("Clean day", "Jour sans musique"))
                legendDot(color: Theme.deep, label: loc("Listened", "Écouté"))
            }
            .font(.caption2)
            .foregroundStyle(Theme.deep.opacity(0.65))
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return (0..<7).map { symbols[(start + $0) % 7] }
    }

    @ViewBuilder
    private func dayCell(day: Int, firstOfMonth: Date) -> some View {
        let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) ?? firstOfMonth
        let record = days[SharedStore.dayKey(date)]
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > Date()
        let listened = record?.listened == true
        let clean = record?.opened == true && !listened

        Text("\(day)")
            .font(.caption.weight(.medium))
            .foregroundStyle(listened ? Theme.lime : Theme.deep.opacity(isFuture ? 0.35 : 0.9))
            .frame(maxWidth: .infinity, minHeight: 30)
            .background(listened ? Theme.deep : (clean ? Theme.lime.opacity(0.55) : .clear))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                if isToday {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Theme.deep, lineWidth: 1.5)
                }
            }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
        }
    }
}
