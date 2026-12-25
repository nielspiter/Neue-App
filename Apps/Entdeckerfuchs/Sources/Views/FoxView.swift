import SwiftUI

/// Der Fuchs in acht Haltungen: steht, sitzt, winkt, springt, schnüffelt, sitzt mit dem Rücken zu uns, schläft und schaut aus
/// seinem Bau (`FoxPeek`). Dazu fünf Gesichter (`Mood`). Woran man ihn erkennt: ein Ohr mit geknickter Spitze und das blaue Halstuch.
/// Der Kopf ist überall derselbe. Er hat keinen Rand: Er wohnt hier, er ist kein Fund. Umrisse: `FoxArt.swift`.
struct FoxView: View {
    enum Pose {
        case stand, sit, wave, leap, sniff, back, curl

        /// Feld der Zeichnung. Pfoten, Ohren und Schwanz liegen ganz darin.
        var box: CGSize {
            switch self {
            case .stand: return CGSize(width: 320, height: 226)
            case .sit, .wave: return CGSize(width: 230, height: 250)
            case .leap: return CGSize(width: 340, height: 210)
            case .sniff: return CGSize(width: 330, height: 226)
            case .back: return CGSize(width: 250, height: 226)
            case .curl: return CGSize(width: 256, height: 176)
            }
        }

        /// So weit liegen die Füße über dem unteren Rand des Feldes.
        var foot: CGFloat {
            switch self {
            case .stand, .sniff: return 8
            case .sit, .wave: return 3
            case .leap: return 5
            case .back, .curl: return 6
            }
        }

        /// Gesicht, das zur Haltung gehört, solange die Seite nichts anderes sagt.
        var mood: Mood {
            switch self {
            case .stand, .wave, .back: return .calm
            case .sit: return .unsure
            case .leap: return .proud
            case .sniff: return .amazed
            case .curl: return .resting
            }
        }
    }

    /// Gesicht: ruhig, staunend (neuer Fund), unsicher (er fragt nach), stolz (geschafft), ruhend (schläft).
    enum Mood {
        case calm, amazed, unsure, proud, resting

        /// Drehung der Ohren (nah, fern) in Grad.
        var ears: (Double, Double) {
            switch self {
            case .calm: return (0, 0)
            case .amazed: return (4, -3)
            case .unsure: return (-16, 14)
            case .proud: return (-4, 2)
            case .resting: return (-14, 12)
            }
        }

        fileprivate var eyes: [FoxArt.Part] {
            switch self {
            case .calm: return FoxArt.calmEyes
            case .amazed: return FoxArt.amazedEyes
            case .unsure: return FoxArt.unsureEyes
            case .proud: return FoxArt.proudEyes
            case .resting: return FoxArt.restingEyes
            }
        }

        /// Brauen und Mund.
        fileprivate var features: [FoxArt.Part] {
            switch self {
            case .calm: return FoxArt.calmLook
            case .amazed: return FoxArt.amazedLook
            case .unsure: return FoxArt.unsureLook
            case .proud: return FoxArt.proudLook
            case .resting: return FoxArt.restingLook
            }
        }

        /// Geschlossene Augen folgen keinem Blick.
        fileprivate var hasOpenEyes: Bool { self != .proud && self != .resting }
    }

    var pose: Pose = .stand
    var width: CGFloat = 150
    /// Blickrichtung, -1 bis 1 (rechts und unten sind positiv).
    var look: CGPoint = .zero
    /// Schaut nach links statt nach rechts.
    var mirrored = false
    /// Neigt den Kopf, solange der Fuchs nachdenkt.
    var thinking = false
    /// `nil` = das Gesicht, das zur Haltung gehört.
    var mood: Mood?

    private var scale: CGFloat { width / pose.box.width }

    var body: some View {
        ZStack(alignment: .topLeading) {
            switch pose {
            case .stand:
                art(FoxArt.stand)
                head(x: 240, y: 62, size: 0.62)
            case .sit:
                art(FoxArt.sit)
                head(x: 121, y: 72, size: 0.8)
            case .wave:
                art(FoxArt.wave)
                head(x: 121, y: 72, size: 0.8)
            case .leap:
                art(FoxArt.leap)
                head(x: 256, y: 60, size: 0.62, turn: -6)
            case .sniff:
                art(FoxArt.sniff)
                head(x: 264, y: 104, size: 0.62, turn: 8)
            case .curl:
                art(FoxArt.curl)
                head(x: 140, y: 97, size: 0.66, turn: 10)
                art(FoxArt.curlFront)
            case .back:
                art(FoxArt.back)
                FoxNod(active: thinking, rest: -7, anchor: UnitPoint(x: 100 / 250, y: 110 / 226)) {
                    art(FoxArt.backHead)
                }
            }
        }
        .frame(width: pose.box.width * scale, height: pose.box.height * scale, alignment: .topLeading)
        .scaleEffect(x: mirrored ? -1 : 1, y: 1)
        .accessibilityHidden(true)
    }

    private func art(_ parts: [FoxArt.Part]) -> some View {
        FoxParts(parts: parts, box: pose.box, scale: scale)
    }

    private func head(x: CGFloat, y: CGFloat, size: CGFloat, turn: Double = 0) -> some View {
        FoxHead(scale: size * scale, mood: mood ?? pose.mood, look: look)
            .rotationEffect(.degrees(turn))
            .position(x: x * scale, y: y * scale)
    }
}

/// Der Fuchs stellt sich im Gang auf und stützt die Arme auf die Wiese. Der Rand des Eingangs liegt bei (110, 130) im Feld 220 × 420.
/// Er schaut nach links oben, zur Aufgabe.
struct FoxPeek: View {
    static let box = CGSize(width: 220, height: 420)
    static let rim = CGPoint(x: 110, y: 130)

    var scale: CGFloat = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            FoxParts(parts: FoxArt.peek, box: Self.box, scale: scale, origin: Self.rim)
            FoxHead(scale: 0.88 * scale, mood: .calm, look: CGPoint(x: 0.7, y: -1.2))
                .scaleEffect(x: -1, y: 1)
                .rotationEffect(.degrees(4))
                .position(x: (Self.rim.x - 4) * scale, y: (Self.rim.y - 46) * scale)
                .offset(y: isUp || reduceMotion ? 0 : 26 * scale)
            FoxParts(parts: FoxArt.peekFront, box: Self.box, scale: scale, origin: Self.rim)
        }
        .frame(width: Self.box.width * scale, height: Self.box.height * scale, alignment: .topLeading)
        .onAppear {
            guard !reduceMotion, !isUp else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { isUp = true }
        }
        .accessibilityHidden(true)
    }
}

/// Zeichnet Umrisse; darf über das eigene Feld hinausragen (Ohren am Kopf).
private struct FoxParts: View {
    let parts: [FoxArt.Part]
    let box: CGSize
    let scale: CGFloat
    var origin: CGPoint = .zero
    /// Beim Wechsel zwischen hell und dunkel neu zeichnen.
    @Environment(\.colorScheme) private var scheme

    private static let margin: CGFloat = 40

    var body: some View {
        let _ = scheme
        Canvas { context, _ in
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: Self.margin + origin.x, y: Self.margin + origin.y)
            for part in parts { part.draw(in: context) }
        }
        .frame(width: (box.width + 2 * Self.margin) * scale, height: (box.height + 2 * Self.margin) * scale)
        .frame(width: box.width * scale, height: box.height * scale)
        .allowsHitTesting(false)
    }
}

/// Kopf im Feld 200 × 170, dreiviertel nach rechts. Die Ohren sind eigene Teile und zucken ab und zu.
private struct FoxHead: View {
    let scale: CGFloat
    let mood: FoxView.Mood
    var look: CGPoint = .zero

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var twitch = false

    private static let box = CGSize(width: 200, height: 170)

    var body: some View {
        let ears = mood.ears
        ZStack {
            art(FoxArt.farEar)
                .rotationEffect(.degrees(ears.1), anchor: UnitPoint(x: 0.7, y: 70 / 170))
            art(FoxArt.nearEar)
                .rotationEffect(.degrees(ears.0 - (twitch ? 12 : 0)), anchor: UnitPoint(x: 0.3, y: 70 / 170))
            art(FoxArt.face)
            art(FoxArt.nose)
            art(mood.eyes)
                .offset(x: mood.hasOpenEyes ? look.x * 2 * scale : 0, y: mood.hasOpenEyes ? look.y * 1.5 * scale : 0)
            art(mood.features)
        }
        .frame(width: Self.box.width * scale, height: Self.box.height * scale)
        .task { await twitchNowAndThen() }
    }

    private func art(_ parts: [FoxArt.Part]) -> some View { FoxParts(parts: parts, box: Self.box, scale: scale) }

    private func twitchNowAndThen() async {
        guard !reduceMotion, mood != .resting else { return }
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: UInt64.random(in: 6_000_000_000...9_000_000_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.09)) { twitch = true }
            try? await Task.sleep(nanoseconds: 110_000_000)
            withAnimation(.easeInOut(duration: 0.18)) { twitch = false }
        }
    }
}

/// Langsames Kopfneigen beim Nachdenken.
private struct FoxNod<Content: View>: View {
    let active: Bool
    let rest: Double
    let anchor: UnitPoint
    @ViewBuilder let content: Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilted = false

    var body: some View {
        content
            .rotationEffect(.degrees(tilted ? -rest * 0.7 : rest), anchor: anchor)
            .onAppear {
                guard active, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { tilted = true }
            }
    }
}
