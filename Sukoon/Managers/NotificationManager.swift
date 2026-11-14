import Foundation
import UserNotifications

enum NotificationManager {
    static let tips: [String] = [
        loc("Try replacing music with Quran recitation today — even one page brings peace to the heart.",
            "Essaie de remplacer la musique par la récitation du Coran aujourd'hui — même une page apaise le cœur."),
        loc("Feeling the urge to listen? Make wudu and pray 2 rak'ahs instead. The craving passes.",
            "L'envie d'écouter te prend ? Fais tes ablutions et prie 2 rakaat. L'envie passe."),
        loc("Delete saved playlists you no longer need. Out of sight, out of mind.",
            "Supprime les playlists dont tu n'as plus besoin. Loin des yeux, loin du cœur."),
        loc("Fill silence with dhikr: SubhanAllah, Alhamdulillah, Allahu Akbar.",
            "Remplis le silence de dhikr : SubhanAllah, Alhamdulillah, Allahu Akbar."),
        loc("Swap your commute music for a beneficial Islamic podcast or lecture.",
            "Remplace la musique du trajet par un podcast ou une conférence islamique."),
        loc("Vocal-only nasheeds can ease the transition away from music.",
            "Les nasheeds sans instruments facilitent la transition loin de la musique."),
        loc("Every time you resist, remember: leaving something for Allah brings something better.",
            "À chaque fois que tu résistes, souviens-toi : délaisser une chose pour Allah apporte mieux en retour."),
        loc("Keep your streak alive — consistency in small deeds is beloved to Allah.",
            "Garde ta série vivante — la constance dans les petites œuvres est aimée d'Allah."),
        loc("Tell a friend or family member about your goal. Accountability helps.",
            "Parle de ton objectif à un ami ou un proche. Être accompagné aide."),
        loc("When it feels hard, remember why you started. Your heart will thank you.",
            "Quand c'est dur, rappelle-toi pourquoi tu as commencé. Ton cœur te remerciera."),
        loc("Audiobooks are a great music replacement for workouts and chores.",
            "Les livres audio remplacent très bien la musique pour le sport et les tâches."),
        loc("Make dua: 'O Allah, make me love what You love, and leave what You dislike.'",
            "Fais cette invocation : « Ô Allah, fais-moi aimer ce que Tu aimes, et délaisser ce que Tu n'aimes pas. »"),
    ]

    /// Tips tailored to the situations the user said they listen in.
    static func contextTips(for contexts: [String]) -> [String] {
        // Contexts may be stored in either language, so match both.
        func has(_ en: String, _ fr: String) -> Bool {
            contexts.contains(en) || contexts.contains(fr)
        }

        var tailored: [String] = []
        if has("At the gym", "À la salle de sport") {
            tailored.append(loc("Gym day? Load a Quran playlist or Islamic podcast before you leave — decide once, not at the rack.",
                                "Jour de sport ? Prépare une playlist Coran ou un podcast avant de partir — décide une fois, pas devant la barre."))
        }
        if has("While studying", "En étudiant") {
            tailored.append(loc("Studying tonight? Silence beats music for focus — try one full session with no sound.",
                                "Tu étudies ce soir ? Le silence bat la musique pour la concentration — essaie une session complète sans son."))
        }
        if has("While driving", "En conduisant") || has("On my commute", "Dans les transports") {
            tailored.append(loc("Before you drive, queue a lecture or audiobook so the radio never gets a chance.",
                                "Avant de conduire, lance une conférence ou un livre audio pour ne pas laisser sa chance à la radio."))
        }
        if has("While gaming", "En jouant aux jeux vidéo") {
            tailored.append(loc("Gaming? Keep the game sounds, skip the playlist behind them.",
                                "En jeu ? Garde les sons du jeu, coupe la playlist derrière."))
        }
        if has("While walking", "En marchant") {
            tailored.append(loc("Try one walk today with just dhikr — notice how different it feels.",
                                "Essaie une marche aujourd'hui avec seulement du dhikr — sens la différence."))
        }
        if has("In my room", "Dans ma chambre") {
            tailored.append(loc("Make your room a music-free zone: charge your headphones somewhere else tonight.",
                                "Fais de ta chambre une zone sans musique : recharge tes écouteurs ailleurs ce soir."))
        }
        if has("In the shower", "Sous la douche") {
            tailored.append(loc("Shower without the speaker today — a few quiet minutes of reflection instead.",
                                "Douche sans enceinte aujourd'hui — quelques minutes de calme et de réflexion à la place."))
        }
        return tailored
    }

    /// The tip of the day — deterministic, so the morning popup, the Home card,
    /// and the evening notification all show the same advice.
    static func dailyTip(for date: Date, profile: UserProfile) -> String {
        let pool = contextTips(for: profile.listeningContexts) + tips
        guard !pool.isEmpty else { return "" }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        let year = Calendar.current.component(.year, from: date)
        return pool[(day + year) % pool.count]
    }

    static func requestPermission() async {
        _ = try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// Schedules a daily 8 PM check-in for the next 7 days, each with the user's
    /// current progress and a rotating piece of advice — biased toward their own
    /// listening triggers from the intake. Re-scheduled on every app open.
    static func scheduleDailyReminders(progress: UserProgress, streak: Int, profile: UserProfile) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let calendar = Calendar.current
        // Personal trigger tips first, general advice after.
        let shuffledTips = contextTips(for: profile.listeningContexts).shuffled() + tips.shuffled()

        for dayOffset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: Date()) else { continue }
            var components = calendar.dateComponents([.year, .month, .day], from: day)
            components.hour = 20
            components.minute = 0
            guard let fireDate = calendar.date(from: components), fireDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = loc("Sukoon — \(streak + dayOffset) clean days 🌙",
                                "Sukoon — \(streak + dayOffset) jours sans musique 🌙")
            content.body = loc("Level \(progress.level) (\(progress.levelTitle)) · \(shuffledTips[dayOffset % shuffledTips.count])",
                               "Niveau \(progress.level) (\(progress.levelTitle)) · \(shuffledTips[dayOffset % shuffledTips.count])")
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate),
                repeats: false
            )
            center.add(UNNotificationRequest(identifier: "sukoon.daily.\(dayOffset)", content: content, trigger: trigger))
        }
    }
}
