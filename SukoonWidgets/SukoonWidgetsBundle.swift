import WidgetKit
import SwiftUI
import ActivityKit

// Palette (mirrors the app's Theme — widget extensions can't share app-target code).
private let deepTeal = Color(red: 0, green: 0x34 / 255.0, blue: 0x3B / 255.0)
private let nightTeal = Color(red: 0, green: 0x1F / 255.0, blue: 0x24 / 255.0)
private let lime = Color(red: 0xB6 / 255.0, green: 0xD6 / 255.0, blue: 0)
private let paleLime = Color(red: 0xD9 / 255.0, green: 0xED / 255.0, blue: 0xA0 / 255.0)

@main
struct SukoonWidgetsBundle: WidgetBundle {
    var body: some Widget {
        StreakWidget()
        LevelWidget()
        SessionLiveActivity()
    }
}

// MARK: - Level ring widget

struct LevelEntry: TimelineEntry {
    let date: Date
    let level: Int
    let levelTitle: String
    /// 0…1 progress toward the next level.
    let progress: Double
    let isMusicFree: Bool
}

struct LevelProvider: TimelineProvider {
    func placeholder(in context: Context) -> LevelEntry {
        LevelEntry(date: .now, level: 2, levelTitle: "Seeker", progress: 0.35, isMusicFree: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (LevelEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LevelEntry>) -> Void) {
        let midnight = Calendar.current.startOfDay(for: .now).addingTimeInterval(24 * 3600 + 60)
        completion(Timeline(entries: [loadEntry()], policy: .after(midnight)))
    }

    private func loadEntry() -> LevelEntry {
        let progress = SharedStore.loadProgress()
        return LevelEntry(
            date: .now,
            level: progress.level,
            levelTitle: progress.levelTitle,
            progress: progress.isMusicFree ? 1 : Double(progress.xp) / Double(max(progress.xpToNextLevel, 1)),
            isMusicFree: progress.isMusicFree
        )
    }
}

struct LevelWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SukoonLevel", provider: LevelProvider()) { entry in
            LevelWidgetView(entry: entry)
                .containerBackground(for: .widget) { nightTeal }
        }
        .configurationDisplayName("Level ring")
        .description("Your level and XP progress toward the next one.")
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}

struct LevelWidgetView: View {
    let entry: LevelEntry

    @Environment(\.widgetFamily) private var family

    private let arcFraction = 0.75

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                ring(lineWidth: 6)
                Text(entry.isMusicFree ? "🌙" : "\(entry.level)")
                    .font(.title3.bold())
            }
        default:
            VStack(spacing: 4) {
                ZStack {
                    ring(lineWidth: 11)
                    VStack(spacing: 0) {
                        if entry.isMusicFree {
                            Text("🌙")
                                .font(.system(size: 30))
                        } else {
                            Text("\(entry.level)")
                                .font(.system(size: 38, weight: .bold, design: .serif))
                                .foregroundStyle(paleLime)
                        }
                        Text(loc("LEVEL", "NIVEAU"))
                            .font(.system(size: 8, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(paleLime.opacity(0.55))
                    }
                }
                .frame(maxHeight: .infinity)

                Text(entry.levelTitle.uppercased())
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(lime)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func ring(lineWidth: CGFloat) -> some View {
        ZStack {
            Circle()
                .trim(from: 0, to: arcFraction)
                .stroke(paleLime.opacity(0.2), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: arcFraction * min(max(entry.progress, 0.02), 1))
                .stroke(lime, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
        }
        .padding(lineWidth / 2)
    }
}

// MARK: - Home-screen streak widget

struct StreakEntry: TimelineEntry {
    let date: Date
    let streak: Int
    let level: Int
    let levelTitle: String
    let cleanDays: Int
}

struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry {
        StreakEntry(date: .now, streak: 5, level: 3, levelTitle: "Committed", cleanDays: 12)
    }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let entry = loadEntry()
        // Refresh just after midnight so the streak rolls over with the day.
        let midnight = Calendar.current.startOfDay(for: .now).addingTimeInterval(24 * 3600 + 60)
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }

    private func loadEntry() -> StreakEntry {
        let progress = SharedStore.loadProgress()
        let stats = SharedStore.loadStats()
        return StreakEntry(
            date: .now,
            streak: stats.cleanStreak(),
            level: progress.level,
            levelTitle: progress.levelTitle,
            cleanDays: stats.cleanDays
        )
    }
}

struct StreakWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SukoonStreak", provider: StreakProvider()) { entry in
            StreakWidgetView(entry: entry)
                .containerBackground(for: .widget) { nightTeal }
        }
        .configurationDisplayName("Clean streak")
        .description("Your clean streak and level, at a glance.")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
    }
}

struct StreakWidgetView: View {
    let entry: StreakEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: 0) {
                Image(systemName: "flame.fill")
                    .font(.caption)
                Text("\(entry.streak)")
                    .font(.title3.bold())
                    .monospacedDigit()
            }
        case .accessoryRectangular:
            HStack(spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 0) {
                    Text(loc("\(entry.streak)-day clean streak", "\(entry.streak) jours sans musique"))
                        .font(.headline)
                    Text(loc("Level \(entry.level) · \(entry.levelTitle)", "Niveau \(entry.level) · \(entry.levelTitle)"))
                        .font(.caption)
                        .opacity(0.75)
                }
            }
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.title3)
                        .foregroundStyle(.orange)
                    Text("\(entry.streak)")
                        .font(.system(size: 40, weight: .bold, design: .serif))
                        .foregroundStyle(lime)
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                }
                Text(loc("day clean streak", "jours sans musique"))
                    .font(.caption)
                    .foregroundStyle(paleLime.opacity(0.7))

                Spacer(minLength: 0)

                Text(loc("LEVEL \(entry.level) — \(entry.levelTitle.uppercased())", "NIVEAU \(entry.level) — \(entry.levelTitle.uppercased())"))
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(nightTeal)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(lime)
                    .clipShape(Capsule())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

/// Lock-screen banner + Dynamic Island for an active listening session.
struct SessionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SessionActivityAttributes.self) { context in
            LockScreenSessionView(context: context)
                .activityBackgroundTint(nightTeal)
                .activitySystemActionForegroundColor(lime)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "music.note.list")
                        .font(.title3)
                        .foregroundStyle(lime)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(loc("Listening session", "Session d'écoute"))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(paleLime)
                        Text(timerInterval: context.state.startDate...context.state.endDate, countsDown: true)
                            .font(.title2.bold())
                            .monospacedDigit()
                            .foregroundStyle(lime)
                            .multilineTextAlignment(.center)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(loc("Apps re-lock after \(context.attributes.allowedMinutes) min of listening", "Reblocage après \(context.attributes.allowedMinutes) min d'écoute"))
                        .font(.caption2)
                        .foregroundStyle(paleLime.opacity(0.7))
                }
            } compactLeading: {
                Image(systemName: "music.note")
                    .foregroundStyle(lime)
            } compactTrailing: {
                Text(timerInterval: context.state.startDate...context.state.endDate, countsDown: true)
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(lime)
                    .frame(maxWidth: 44)
            } minimal: {
                Image(systemName: "music.note")
                    .foregroundStyle(lime)
            }
        }
    }
}

private struct LockScreenSessionView: View {
    let context: ActivityViewContext<SessionActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "music.note.list")
                .font(.title3)
                .foregroundStyle(nightTeal)
                .frame(width: 44, height: 44)
                .background(lime)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(loc("Sukoon — session active", "Sukoon — session active"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(paleLime)
                Text(loc("Re-locks after \(context.attributes.allowedMinutes) min of listening", "Reblocage après \(context.attributes.allowedMinutes) min d'écoute"))
                    .font(.caption2)
                    .foregroundStyle(paleLime.opacity(0.65))
            }

            Spacer()

            Text(timerInterval: context.state.startDate...context.state.endDate, countsDown: true)
                .font(.title3.bold())
                .monospacedDigit()
                .foregroundStyle(lime)
                .frame(maxWidth: 70)
                .multilineTextAlignment(.trailing)
        }
        .padding(16)
    }
}
