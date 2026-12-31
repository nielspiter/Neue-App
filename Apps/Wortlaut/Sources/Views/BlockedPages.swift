import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): Mikrofon gesperrt und Aufnahme ohne Spracherkennung. Beide erklären den Weg in drei Schritten am Faden.

/// Kleinstes iPhone (375 x 667): Abstände und Schrift knapper.
enum SmallScreen {
    @MainActor static var isSmall: Bool { UIScreen.main.bounds.height < 700 }
}

/// Das Mikrofon ist abgelehnt: warum es ohne nicht geht, wie es wieder geht, und was auch ohne geht.
struct MicrophoneBlocked: View {
    let onSettings: () -> Void
    let onImport: () -> Void
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette
    private static let count = 3

    var body: some View {
        let isSmall: Bool = SmallScreen.isSmall
        // Auf dem kleinen iPhone steht der Titel neben „Schließen“, in sehr großer Schrift braucht er die ganze Breite.
        let isBeside: Bool = isSmall && !typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                if isBeside { title(27) }
                Spacer(minLength: 0)
                close
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !isBeside { title(isSmall ? 27 : 34).padding(.top, isSmall ? 4 : 14) }
                    Text(T("mic.blocked.sub") + "\n" + T("q.welcome.local"))
                        .typo(isSmall ? 16 : 18, .regular, relativeTo: .body)
                        .foregroundStyle(P.muted)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, isSmall ? 8 : 12)
                    steps(gap: isSmall ? 22 : 38).padding(.top, isSmall ? 20 : 36)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            buttons
        }
    }

    private func title(_ size: CGFloat) -> some View {
        Text(T("mic.blocked.title"))
            .typo(size, .bold, relativeTo: .largeTitle)
            .foregroundStyle(P.ink)
            .bigTitle()
    }

    private var close: some View {
        Button(action: onClose) { HeadIcon(symbol: "xmark") }
            .buttonStyle(.plain)
            .accessibilityLabel(T("rec.close"))
            .accessibilityIdentifier("rec.close")
    }

    private func steps(gap: CGFloat) -> some View {
        VStack(spacing: 0) {
            ThreadStep(number: 1, count: Self.count, gap: gap) { StepLine(text: T("mic.step.settings")) }
            ThreadStep(number: 2, count: Self.count, gap: gap) {
                VStack(alignment: .leading, spacing: 10) {
                    StepLine(text: T("mic.step.switch"))
                    switchPicture
                }
            }
            // Dasselbe Zeichen wie auf dem Knopf „Aufnehmen“ der Startseite.
            ThreadStep(number: 3, count: Self.count, gap: gap) { StepLine(text: T("mic.step.back", T("tab.record")), symbol: "mic.fill") }
        }
    }

    /// So sieht der Schalter in den Einstellungen aus. Wer ihn hier antippt, kommt zum echten.
    private var switchPicture: some View {
        Button(action: onSettings) {
            HStack(spacing: 12) {
                Image("AppZeichen").resizable()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(P.line, lineWidth: 1) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("mic.row")).typo(17, .semibold, relativeTo: .body).foregroundStyle(P.ink)
                    Text(AppRecipe.config.displayName).typo(14, .regular, relativeTo: .footnote).foregroundStyle(P.muted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                Capsule().fill(AppRecipe.dynamic(0xD5D8DE, 0x3A3D46))
                    .frame(width: 52, height: 32)
                    .overlay(alignment: .leading) {
                        Circle().fill(Color.white).frame(width: 28, height: 28).padding(.leading, 2)
                            .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                    }
            }
            .quietText()
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(P.card, in: RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: AppRecipe.radius, style: .continuous).stroke(P.line, lineWidth: 1) }
        }
        .buttonStyle(.plain)
        // Vorgelesen klänge das Bild wie ein Schalter, den es hier nicht gibt.
        .accessibilityHidden(true)
    }

    private var buttons: some View {
        VStack(spacing: 0) {
            Button(T("rec.openSettings"), action: onSettings)
                .buttonStyle(PillButtonStyle())
                .accessibilityIdentifier("rec.openSettings")
            Button(action: onImport) {
                Text(T("home.import"))
                    .typo(16, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("rec.import")
        }
        .padding(.top, 8)
        .padding(.bottom, ScreenEdge.gap(34))
    }
}

/// Ein Schritt am Faden: Nummer in Kopiertinte, von ihr läuft die Linie zur nächsten.
struct ThreadStep<Content: View>: View {
    let number: Int
    let count: Int
    /// Abstand zum nächsten Schritt.
    let gap: CGFloat
    /// Nummer neben der Mitte des Textes statt neben seiner ersten Zeile.
    var isCentered = false
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    /// Anfang und Ende der Linie in einer Zeile der Höhe `height`; vor der ersten und nach der letzten Nummer steht keine.
    static func line(number: Int, count: Int, height: CGFloat, center: CGFloat) -> (top: CGFloat, bottom: CGFloat) {
        (number == 1 ? center : 0, number == count ? center : height)
    }

    var body: some View {
        let size: CGFloat = typeSize.isAccessibilitySize ? 38 : 30
        HStack(alignment: isCentered ? .center : .top, spacing: 16) {
            Text(verbatim: "\(number)")
                .font(.system(size: typeSize.isAccessibilitySize ? 21 : 16, weight: .semibold))
                .foregroundStyle(P.paper)
                .frame(width: size, height: size)
                .background(P.brick, in: Circle())
            content()
                .padding(.top, isCentered ? 0 : 3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, isCentered ? gap / 2 : 0)
        .padding(.bottom, isCentered || number == count ? 0 : gap)
        .background(alignment: .topLeading) {
            GeometryReader { geo in
                let line = Self.line(number: number, count: count, height: geo.size.height, center: isCentered ? geo.size.height / 2 : size / 2)
                Rectangle().fill(P.brick)
                    .frame(width: 3, height: max(0, line.bottom - line.top))
                    .offset(x: size / 2 - 1.5, y: line.top)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Text eines Schritts. Zwischen Sternchen steht, was genau so auf einem Knopf steht: halbfett, auf Wunsch mit dessen Zeichen.
struct StepLine: View {
    let text: String
    var size: CGFloat = 18
    var symbol: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    static func parts(_ text: String) -> [(text: String, isBold: Bool)] {
        text.components(separatedBy: "*").enumerated()
            .map { (text: $0.element, isBold: $0.offset % 2 == 1) }
            .filter { !$0.text.isEmpty }
    }

    static func plain(_ text: String) -> String { text.replacingOccurrences(of: "*", with: "") }

    private var styled: Text {
        var line = Text(verbatim: "")
        for part in Self.parts(text) {
            if part.isBold, let symbol { line = line + Text(Image(systemName: symbol)) + Text(verbatim: "\u{00A0}") }
            line = line + Text(verbatim: part.text).fontWeight(part.isBold ? .semibold : .regular)
        }
        return line
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                styled.font(.system(size: fitted))
            } else {
                styled.typo(size, .regular, relativeTo: .body)
            }
        }
        .foregroundStyle(AppRecipe.Palette.ink)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityLabel(Self.plain(text))
    }

    /// So groß, dass das längste Wort neben der Nummer in eine Zeile passt.
    private var fitted: CGFloat {
        let width: CGFloat = UIScreen.main.bounds.width - AppRecipe.margin * 2 - 54
        return WordFit.size(of: Self.plain(text), size: size, weight: .semibold, style: .body, isStyleSize: false, typeSize: typeSize, width: width)
    }
}

/// Der Ton der letzten Sekunden als Balken, rechts der Schreibpunkt: rot nur, solange aufgenommen wird. Ohne Faden, denn es entsteht kein Text.
struct LevelTrack: View {
    let levels: [Float]
    let isRunning: Bool
    /// „Bewegung reduzieren“: Die Balken bleiben flach, nur der Hof um den Punkt wird mit dem Ton kräftiger.
    let reduceMotion: Bool
    private typealias P = AppRecipe.Palette
    /// So viele der jüngsten Balken sind dunkler.
    static let fresh = 10

    static func barHeight(_ level: Float, height: CGFloat) -> CGFloat { max(4, height * CGFloat(min(1, max(0, level)))) }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
            .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let middle: CGFloat = size.height / 2
        let dot: CGFloat = size.width - RecordingTrack.dotInset
        let step: CGFloat = (dot - 14) / CGFloat(max(1, levels.count))
        let width: CGFloat = min(4, step * 0.55)
        for (index, level) in levels.enumerated() {
            let tall: CGFloat = reduceMotion ? 4 : Self.barHeight(level, height: size.height)
            let rect = CGRect(x: CGFloat(index) * step + 1, y: middle - tall / 2, width: width, height: tall)
            let isFresh: Bool = index >= levels.count - Self.fresh
            context.fill(Path(roundedRect: rect, cornerRadius: width / 2), with: .color(isFresh ? P.faded : P.voice3))
        }
        if isRunning {
            let level: Double = Double(min(1, max(0, levels.last ?? 0)))
            context.fill(circle(x: dot, y: middle, radius: 20), with: .color(P.recording.opacity(reduceMotion ? 0.08 + 0.16 * level : 0.14)))
        }
        context.fill(circle(x: dot, y: middle, radius: 10), with: .color(isRunning ? P.recording : P.muted))
    }

    private func circle(x: CGFloat, y: CGFloat, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }
}
