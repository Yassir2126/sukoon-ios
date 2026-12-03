import SwiftUI

extension Color {
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

enum Theme {
    static let pale = Color(hex: 0xD9EDA0)   // soft lime cream, darkened
    static let lime = Color(hex: 0xB6D600)   // electric lime, darkened
    static let deep = Color(hex: 0x00343B)   // deep teal, darkened
    static let night = Color(hex: 0x001F24)  // near-black teal, for dark screens

    static let card = Color.white.opacity(0.55)
    static let darkCard = Color.white.opacity(0.10)
}

/// Tactile feedback, used consistently across the app.
enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func thump() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}

enum Legal {
    /// Served by GitHub Pages from docs/privacy/ in this repo — also paste this URL
    /// into App Store Connect's "Privacy Policy URL" field when submitting.
    static let privacyPolicy = URL(string: "https://yassir2126.github.io/sukoon-ios/privacy/")!
    /// Apple's standard EULA — accepted by App Review for subscription apps.
    static let termsOfUse = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}

/// A gently flickering flame for streak displays.
struct FlickeringFlame: View {
    var size: Font = .footnote
    @State private var flicker = false

    var body: some View {
        Image(systemName: "flame.fill")
            .font(size)
            .foregroundStyle(.orange)
            .scaleEffect(flicker ? 1.18 : 0.92)
            .rotationEffect(.degrees(flicker ? 5 : -5))
            .animation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true), value: flicker)
            .onAppear { flicker = true }
    }
}

extension View {
    /// Soft elevation shadow used by every card and tile in the app.
    func cardShadow() -> some View {
        shadow(color: Theme.deep.opacity(0.18), radius: 10, x: 0, y: 5)
    }

    /// Stronger shadow for dark surfaces (quiz screen).
    func darkCardShadow() -> some View {
        shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}

/// Press-down feedback for custom card-shaped buttons.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Soft blurred blobs of the palette that slowly drift and cross-fade,
/// echoing the grainy gradient reference image.
struct AnimatedGradientBackground: View {
    enum Style {
        case light   // pale cream base — main pages
        case dark    // deep teal base — quiz and focus screens
    }

    var style: Style = .light

    @State private var animate = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                base

                Circle()
                    .fill(blob1)
                    .frame(width: geo.size.width * 1.1)
                    .blur(radius: 70)
                    .offset(
                        x: animate ? -geo.size.width * 0.35 : geo.size.width * 0.25,
                        y: animate ? -geo.size.height * 0.30 : -geo.size.height * 0.10
                    )

                Circle()
                    .fill(blob2)
                    .frame(width: geo.size.width * 1.2)
                    .blur(radius: 80)
                    .offset(
                        x: animate ? geo.size.width * 0.40 : -geo.size.width * 0.20,
                        y: animate ? geo.size.height * 0.35 : geo.size.height * 0.15
                    )

                Circle()
                    .fill(blob3)
                    .frame(width: geo.size.width * 0.9)
                    .blur(radius: 60)
                    .offset(
                        x: animate ? geo.size.width * 0.10 : -geo.size.width * 0.30,
                        y: animate ? -geo.size.height * 0.05 : geo.size.height * 0.30
                    )
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }

    private var base: Color {
        style == .light ? Theme.pale : Theme.night
    }

    private var blob1: Color {
        style == .light
            ? Theme.lime.opacity(animate ? 0.85 : 0.45)
            : Theme.deep.opacity(animate ? 0.9 : 0.55)
    }

    private var blob2: Color {
        style == .light
            ? Theme.deep.opacity(animate ? 0.7 : 0.4)
            : Theme.lime.opacity(animate ? 0.25 : 0.10)
    }

    private var blob3: Color {
        style == .light
            ? Theme.pale.opacity(animate ? 0.9 : 0.5)
            : Theme.deep.opacity(animate ? 0.6 : 0.3)
    }
}
