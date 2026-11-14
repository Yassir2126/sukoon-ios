import SwiftUI

/// The onboarding questionnaire: 10 questions about the user's music habits,
/// including proof of the Islamic ruling, ending with their personalized plan.
struct IntakeView: View {
    let onComplete: (UserProfile) -> Void

    @State private var page = 0
    @State private var profile = UserProfile()
    @State private var name = ""
    @State private var selectedContexts: Set<String> = []
    @State private var selectedReplacements: Set<String> = []

    private let totalPages = 11

    var body: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(page), total: Double(totalPages - 1))
                .tint(Theme.deep)
                .padding(.horizontal, 24)
                .padding(.top, 8)

            Group {
                switch page {
                case 0: namePage
                case 1: hoursPage
                case 2: frequencyPage
                case 3: contextsPage
                case 4: quitHistoryPage
                case 5: rulingPage
                case 6: evidencePage
                case 7: reasonPage
                case 8: replacementsPage
                case 9: pacePage
                default: summaryPage
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)
            .id(page)
        }
        .animation(.easeInOut(duration: 0.35), value: page)
        .background(AnimatedGradientBackground())
    }

    private func next() { page += 1 }

    // MARK: - Pages

    private var namePage: some View {
        IntakePage(title: loc("First, let's get to know you", "D'abord, faisons connaissance"), subtitle: loc("What should we call you?", "Comment doit-on t'appeler ?")) {
            VStack(spacing: 16) {
                TextField(loc("Your name", "Ton prénom"), text: $name)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .cardShadow()
                    .autocorrectionDisabled()

                Button(loc("Continue", "Continuer")) {
                    profile.name = name.trimmingCharacters(in: .whitespaces)
                    next()
                }
                .buttonStyle(IntakePrimaryButtonStyle())
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private var hoursPage: some View {
        IntakeChoicePage(
            title: loc("How many hours a day do you usually listen to music?", "Combien d'heures par jour écoutes-tu de la musique ?"),
            subtitle: loc("Be honest — your plan is built from this.", "Sois honnête — ton plan est construit à partir de ça."),
            options: [loc("Less than 1 hour", "Moins d'1 heure"), loc("1–2 hours", "1–2 heures"), loc("2–4 hours", "2–4 heures"), loc("4–6 hours", "4–6 heures"), loc("More than 6 hours", "Plus de 6 heures")]
        ) { choice in
            profile.usualDailyMinutes = switch choice {
            case loc("Less than 1 hour", "Moins d'1 heure"): 45
            case loc("1–2 hours", "1–2 heures"): 90
            case loc("2–4 hours", "2–4 heures"): 180
            case loc("4–6 hours", "4–6 heures"): 300
            default: 420
            }
            next()
        }
    }

    private var frequencyPage: some View {
        IntakeChoicePage(
            title: loc("How often do you reach for music during the day?", "À quelle fréquence lances-tu de la musique dans la journée ?"),
            subtitle: nil,
            options: [loc("Rarely", "Rarement"), loc("A few times", "Quelques fois"), loc("Many times", "Souvent"), loc("Almost constantly", "Presque constamment")]
        ) { choice in
            profile.reachFrequency = choice
            next()
        }
    }

    private var contextsPage: some View {
        IntakeMultiSelectPage(
            title: loc("When do you usually listen?", "Quand écoutes-tu en général ?"),
            subtitle: loc("Select all that apply — knowing your triggers is half the battle.", "Sélectionne tout ce qui s'applique — connaître tes déclencheurs, c'est déjà la moitié du combat."),
            options: [loc("While studying", "En étudiant"), loc("At the gym", "À la salle de sport"), loc("While gaming", "En jouant aux jeux vidéo"), loc("While walking", "En marchant"),
                      loc("While driving", "En conduisant"), loc("In my room", "Dans ma chambre"), loc("In the shower", "Sous la douche"), loc("On my commute", "Dans les transports")],
            selection: $selectedContexts
        ) {
            profile.listeningContexts = Array(selectedContexts)
            next()
        }
    }

    private var quitHistoryPage: some View {
        IntakeChoicePage(
            title: loc("Have you tried to stop before?", "As-tu déjà essayé d'arrêter ?"),
            subtitle: nil,
            options: [loc("This is my first try", "C'est ma première tentative"), loc("I've tried once or twice", "J'ai essayé une ou deux fois"), loc("I've tried many times", "J'ai essayé plusieurs fois"), loc("I've struggled for years", "Je lutte depuis des années")]
        ) { choice in
            profile.quitHistory = choice
            next()
        }
    }

    private var rulingPage: some View {
        IntakeChoicePage(
            title: loc("Did you know that the majority of scholars consider music haram?", "Savais-tu que la majorité des savants considèrent la musique comme haram ?"),
            subtitle: nil,
            options: [loc("Yes, I know", "Oui, je le sais"), loc("I had doubts", "J'avais des doutes"), loc("No, I didn't know", "Non, je ne le savais pas")]
        ) { choice in
            profile.knewRuling = choice
            next()
        }
    }

    private var evidencePage: some View {
        IntakePage(title: loc("The proof", "Les preuves"), subtitle: nil) {
            VStack(alignment: .leading, spacing: 16) {
                EvidenceCard(
                    source: loc("Quran — Surah Luqman 31:6", "Coran — Sourate Luqman 31:6"),
                    text: loc("\u{201C}And of the people is he who buys the amusement of speech to mislead others from the way of Allah…\u{201D}\n\nIbn Mas\u{2019}ud (may Allah be pleased with him) swore by Allah that \u{201C}the amusement of speech\u{201D} refers to singing and music.", "« Parmi les gens, il en est qui achètent de plaisants discours pour égarer hors du chemin d'Allah… »\n\nIbn Mas'ud (qu'Allah l'agrée) a juré par Allah que « les plaisants discours » désignent le chant et la musique.")
                )
                EvidenceCard(
                    source: loc("Sahih al-Bukhari 5590", "Sahih al-Bukhari 5590"),
                    text: loc("The Prophet ﷺ said: \u{201C}There will be among my nation people who make lawful zina, silk, wine, and musical instruments (ma\u{2019}azif).\u{201D}", "Le Prophète ﷺ a dit : « Il y aura dans ma communauté des gens qui rendront licites la zina, la soie, le vin et les instruments de musique (ma'azif). »")
                )
                Text(loc("The door of repentance is always open — and what Allah replaces it with is better for the heart.", "La porte du repentir est toujours ouverte — et ce qu'Allah donne en échange est meilleur pour le cœur."))
                    .font(.footnote)
                    .foregroundStyle(Theme.deep.opacity(0.8))

                Button(loc("I understand", "J'ai compris")) { next() }
                    .buttonStyle(IntakePrimaryButtonStyle())
            }
        }
    }

    private var reasonPage: some View {
        IntakeChoicePage(
            title: loc("What's your biggest reason for quitting?", "Quelle est ta plus grande raison d'arrêter ?"),
            subtitle: loc("Remember it every time it gets hard.", "Souviens-t'en à chaque fois que c'est difficile."),
            options: [loc("To please Allah", "Plaire à Allah"), loc("Peace of heart", "La paix du cœur"), loc("Better focus", "Mieux me concentrer"), loc("Self-discipline", "La discipline")]
        ) { choice in
            profile.mainReason = choice
            next()
        }
    }

    private var replacementsPage: some View {
        IntakeMultiSelectPage(
            title: loc("What will you fill the silence with?", "Avec quoi rempliras-tu le silence ?"),
            subtitle: loc("Select all that appeal to you.", "Sélectionne tout ce qui te parle."),
            options: [loc("Quran recitation", "Récitation du Coran"), loc("Islamic podcasts & lectures", "Podcasts et conférences islamiques"), loc("Vocal-only nasheeds", "Nasheeds sans instruments"),
                      loc("Audiobooks", "Livres audio"), loc("Dhikr & silence", "Dhikr et silence")],
            selection: $selectedReplacements
        ) {
            profile.replacements = Array(selectedReplacements)
            next()
        }
    }

    private var pacePage: some View {
        IntakeChoicePage(
            title: loc("How fast do you want to cut down?", "À quelle vitesse veux-tu réduire ?"),
            subtitle: loc("Your daily allowance shrinks each level until it reaches zero.", "Ton temps quotidien diminue à chaque niveau jusqu'à atteindre zéro."),
            options: UserProfile.Pace.allCases.map(\.label)
        ) { choice in
            profile.pace = UserProfile.Pace.allCases.first { $0.label == choice } ?? .balanced
            next()
        }
    }

    private var summaryPage: some View {
        let start = UserProgress.allowance(for: 1, profile: profile)
        return IntakePage(
            title: "Bismillah, \(profile.name.isEmpty ? loc("friend", "ami") : profile.name) 🌙",
            subtitle: loc("Here is your personal plan.", "Voici ton plan personnel.")
        ) {
            VStack(alignment: .leading, spacing: 14) {
                PlanRow(icon: "clock.fill", text: loc("You listen about \(formatMinutes(profile.usualDailyMinutes)) a day today.", "Tu écoutes environ \(formatMinutes(profile.usualDailyMinutes)) par jour aujourd'hui."))
                PlanRow(icon: "arrow.down.right.circle.fill", text: loc("You'll start with \(formatMinutes(start)) a day at Level 1, earned by quiz.", "Tu commenceras avec \(formatMinutes(start)) par jour au niveau 1, à mériter par quiz."))
                PlanRow(icon: "chart.line.downtrend.xyaxis", text: loc("Each level shrinks your allowance — reaching zero at Level \(UserProgress.maxLevel).", "Chaque niveau réduit ton temps — jusqu'à zéro au niveau \(UserProgress.maxLevel)."))
                PlanRow(icon: "heart.fill", text: loc("Your reason: \(profile.mainReason.isEmpty ? "a heart at peace" : profile.mainReason.lowercased()).", "Ta raison : \(profile.mainReason.isEmpty ? "un cœur en paix" : profile.mainReason.lowercased())."))

                Button(loc("Let's begin", "C'est parti")) { onComplete(profile) }
                    .buttonStyle(IntakePrimaryButtonStyle())
                    .padding(.top, 8)
            }
        }
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes >= 60 {
            let h = minutes / 60, m = minutes % 60
            return m == 0 ? "\(h)h" : "\(h)h \(m)m"
        }
        return "\(minutes) min"
    }
}

// MARK: - Building blocks

private struct IntakePage<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.deep)
                if let subtitle {
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(Theme.deep.opacity(0.7))
                }
                content
                    .padding(.top, 12)
            }
            .padding(24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

private struct IntakeChoicePage: View {
    let title: String
    let subtitle: String?
    let options: [String]
    let onSelect: (String) -> Void

    var body: some View {
        IntakePage(title: title, subtitle: subtitle) {
            VStack(spacing: 10) {
                ForEach(options, id: \.self) { option in
                    Button {
                        onSelect(option)
                    } label: {
                        Text(option)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(IntakeOptionButtonStyle(isSelected: false))
                }
            }
        }
    }
}

private struct IntakeMultiSelectPage: View {
    let title: String
    let subtitle: String?
    let options: [String]
    @Binding var selection: Set<String>
    let onContinue: () -> Void

    var body: some View {
        IntakePage(title: title, subtitle: subtitle) {
            VStack(spacing: 10) {
                ForEach(options, id: \.self) { option in
                    Button {
                        if selection.contains(option) {
                            selection.remove(option)
                        } else {
                            selection.insert(option)
                        }
                    } label: {
                        HStack {
                            Text(option)
                            Spacer()
                            Image(systemName: selection.contains(option) ? "checkmark.circle.fill" : "circle")
                        }
                    }
                    .buttonStyle(IntakeOptionButtonStyle(isSelected: selection.contains(option)))
                }

                Button(loc("Continue", "Continuer")) { onContinue() }
                    .buttonStyle(IntakePrimaryButtonStyle())
                    .disabled(selection.isEmpty)
                    .padding(.top, 8)
            }
        }
    }
}

private struct EvidenceCard: View {
    let source: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(source, systemImage: "book.closed.fill")
                .font(.subheadline.bold())
                .foregroundStyle(Theme.deep)
            Text(text)
                .font(.callout)
                .foregroundStyle(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .cardShadow()
    }
}

private struct PlanRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.deep)
                .frame(width: 26)
            Text(text)
                .font(.callout)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .cardShadow()
    }
}

struct IntakePrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Theme.lime)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.deep.opacity(isEnabled ? 1 : 0.35))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .cardShadow()
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct IntakeOptionButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundStyle(isSelected ? Theme.lime : Theme.deep)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Theme.deep : Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .cardShadow()
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
