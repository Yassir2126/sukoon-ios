import SwiftUI

/// Curated replacements for music: Quran, lectures, vocal nasheeds,
/// audiobooks, and dhikr — filling the silence with something better.
struct LibraryView: View {
    @EnvironmentObject private var progressStore: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !progressStore.profile.replacements.isEmpty {
                        Text(loc("You chose: ", "Tu as choisi : ") + progressStore.profile.replacements.joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(Theme.deep.opacity(0.65))
                            .frame(maxWidth: .infinity, alignment: .center)
                    }

                    LibrarySection(title: loc("QURAN", "CORAN"), items: [
                        .init(name: "Quran.com", subtitle: loc("Read & listen — every reciter, every surah", "Lire et écouter — tous les récitateurs, toutes les sourates"), icon: "book.fill", url: "https://quran.com"),
                        .init(name: "Quran Central", subtitle: loc("Full audio libraries by reciter", "Bibliothèques audio complètes par récitateur"), icon: "waveform", url: "https://qurancentral.com"),
                    ])

                    LibrarySection(title: loc("LECTURES & PODCASTS", "CONFÉRENCES ET PODCASTS"), items: [
                        .init(name: "Muslim Central", subtitle: loc("Thousands of free lectures & podcasts", "Des milliers de conférences et podcasts gratuits"), icon: "mic.fill", url: "https://muslimcentral.com"),
                        .init(name: "Yaqeen Institute", subtitle: loc("Research, series & khutbahs", "Recherches, séries et khutbahs"), icon: "graduationcap.fill", url: "https://yaqeeninstitute.org"),
                    ])

                    LibrarySection(title: loc("VOCAL NASHEEDS", "NASHEEDS SANS INSTRUMENTS"), items: [
                        .init(name: "Muhammad al-Muqit", subtitle: loc("Vocals-only nasheeds", "Nasheeds voix seule"), icon: "music.mic", url: "https://www.youtube.com/results?search_query=muhammad+al+muqit+vocals+only+nasheed"),
                        .init(name: "Ahmed Bukhatir", subtitle: loc("Classic vocal nasheeds", "Nasheeds vocaux classiques"), icon: "music.mic", url: "https://www.youtube.com/results?search_query=ahmed+bukhatir+vocals+only+nasheed"),
                    ])

                    LibrarySection(title: loc("AUDIOBOOKS & MORE", "LIVRES AUDIO ET PLUS"), items: [
                        .init(name: "LibriVox", subtitle: loc("Free audiobooks for commutes & chores", "Livres audio gratuits pour les trajets et les tâches"), icon: "headphones", url: "https://librivox.org"),
                        .init(name: "Sunnah.com", subtitle: loc("Read hadith collections", "Lire les recueils de hadiths"), icon: "text.book.closed.fill", url: "https://sunnah.com"),
                    ])

                    dhikrCard
                }
                .padding()
            }
            .background(AnimatedGradientBackground())
            .navigationTitle(loc("Replace the silence", "Remplace le silence"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc("Done", "OK")) { dismiss() }
                        .foregroundStyle(Theme.deep)
                }
            }
        }
    }

    private var dhikrCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(loc("OR JUST DHIKR", "OU SIMPLEMENT LE DHIKR"))
                .font(.caption2)
                .tracking(2)
                .foregroundStyle(Theme.deep.opacity(0.55))
            Text(loc("No app needed — SubhanAllah, Alhamdulillah, Allahu Akbar, each 33 times. The Prophet ﷺ called it \u{201C}more beloved to me than all the sun rises upon.\u{201D}", "Aucune app nécessaire — SubhanAllah, Alhamdulillah, Allahu Akbar, 33 fois chacun. Le Prophète ﷺ disait que cela lui était « plus cher que tout ce que le soleil éclaire »."))
                .font(.callout)
                .fontDesign(.serif)
                .foregroundStyle(Theme.deep)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .cardShadow()
    }
}

private struct LibraryItem: Identifiable {
    let name: String
    let subtitle: String
    let icon: String
    let url: String
    var id: String { name }
}

private struct LibrarySection: View {
    let title: String
    let items: [LibraryItem]

    fileprivate init(title: String, items: [LibraryItem]) {
        self.title = title
        self.items = items
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption2)
                .tracking(2)
                .foregroundStyle(Theme.deep.opacity(0.55))
                .padding(.horizontal, 4)

            VStack(spacing: 10) {
                ForEach(items) { item in
                    Link(destination: URL(string: item.url)!) {
                        HStack(spacing: 12) {
                            Image(systemName: item.icon)
                                .foregroundStyle(Theme.deep)
                                .frame(width: 40, height: 40)
                                .background(Theme.lime.opacity(0.55))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(Theme.deep)
                                Text(item.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(Theme.deep.opacity(0.6))
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.deep.opacity(0.4))
                        }
                    }
                }
            }
            .padding(14)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .cardShadow()
        }
    }
}
