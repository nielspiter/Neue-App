import SwiftUI
import PhotoCore

/// Zeigt vor dem Fragebogen einmal die Begrüßung der App. „Alles löschen“ setzt sie zurück.
struct WelcomeGate<Content: View>: View {
    /// Stand des Kerns: 0 = Fragebogen, danach Plan und Hauptbereich (`CoreRootStage`, im Kern nicht öffentlich).
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("stilfaden.welcomed") private var welcomed = false
    @ViewBuilder var content: () -> Content

    private var shows: Bool {
        guard stage == 0, !welcomed else { return false }
        // Automatische Bildschirmfotos (`-shotStage 0`): Begrüßung, mit `-shotQuestion` gleich der Fragebogen.
        let defaults = UserDefaults.standard
        return defaults.object(forKey: "shotStage") == nil || defaults.object(forKey: "shotQuestion") == nil
    }

    var body: some View {
        Group {
            if shows { WelcomeView { withAnimation(.easeInOut) { welcomed = true } } } else { content() }
        }
        .transition(.opacity)
    }
}

/// Einstieg: eine Kombi aus dem Schrank, vom Faden verbunden, darunter der eine Satz.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onContinue: () -> Void
    @State private var drawn: CGFloat = 0

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Klein genug, dass Titel und Text auf jedem iPhone ohne Rollen darunter passen.
                    picture(height: big ? 230 : min(max(geo.size.height - 250, 240), 400))
                    Text(T("sample.label")).font(Face.small).foregroundStyle(Tone.muted).padding(.horizontal, 24).padding(.top, big ? 8 : 0)
                    Text(T("q.welcome.title")).font(big ? Face.hero : .system(size: 40, weight: .semibold)).tracking(-0.9).foregroundStyle(Tone.ink)
                        .minimumScaleFactor(0.6).fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24).padding(.top, 28).accessibilityAddTraits(.isHeader)
                    Text(T("q.welcome.sub")).font(Face.body).foregroundStyle(Tone.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24).padding(.top, 14)
                }
                .padding(.top, 12).padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("q.welcome.next"), action: onContinue).buttonStyle(.ink)
                .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 16).background(Tone.page).softEdge()
                .accessibilityIdentifier("welcome.continue")
        }
        .pageGround()
        .underClock()
        .onAppear {
            if reduceMotion { drawn = 1 } else { withAnimation(.easeInOut(duration: 1.1)) { drawn = 1 } }
        }
    }

    private func picture(height: CGFloat) -> some View {
        let pieces = [FigurePiece(sample: "teil-shirt", category: .top), FigurePiece(sample: "teil-jeans", category: .bottom),
                      FigurePiece(sample: "teil-sneaker", category: .shoes)]
        let factor = height / 400
        return GeometryReader { geo in
            // Die Zeichnung ist 393 breit gedacht; schmaler oder breiter bleibt sie in der Mitte.
            let shift = (geo.size.width - 393 * factor) / 2
            ZStack(alignment: .topLeading) {
                Twine(line: ThreadPath(line: Self.arcs(from: -shift / factor - 20).fitted(factor, x: shift)), width: 4, drawn: drawn)
                OutfitFigure(pieces: pieces, height: height).offset(x: shift + 110 * factor)
                Twine(line: ThreadPath(line: Self.tail().fitted(factor, x: shift)), width: 4, drawn: drawn)
                Needle(x: shift + 267 * factor, y: 396 * factor, angle: -10, length: 100 * factor, width: 5.5)
            }
        }
        .frame(height: height + 14)
        .accessibilityHidden(true)
    }

    /// Bögen hinter der Kombi, von links hereinkommend. Maße einer 393 breiten Seite, Figur 400 hoch.
    private static func arcs(from left: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: left, y: 116))
        path.addCurve(to: CGPoint(x: 118, y: 118), control1: CGPoint(x: 28, y: 80), control2: CGPoint(x: 66, y: 98))
        path.move(to: CGPoint(x: 236, y: 98))
        path.addCurve(to: CGPoint(x: 236, y: 204), control1: CGPoint(x: 318, y: 94), control2: CGPoint(x: 334, y: 184))
        path.move(to: CGPoint(x: 190, y: 314))
        path.addCurve(to: CGPoint(x: 262, y: 384), control1: CGPoint(x: 300, y: 302), control2: CGPoint(x: 338, y: 374))
        path.addCurve(to: CGPoint(x: 196, y: 374), control1: CGPoint(x: 226, y: 388), control2: CGPoint(x: 214, y: 384))
        return path
    }

    private static func tail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 196, y: 374))
        path.addCurve(to: CGPoint(x: 267, y: 396), control1: CGPoint(x: 214, y: 384), control2: CGPoint(x: 240, y: 400))
        return path
    }
}
