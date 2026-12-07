import SwiftUI
import PhotoCore

/// D234 (Inventar Nr. 1 Willkommen): ruhige Vorführung „Teller-Foto → Zahl“ aus eigenen Formen und SF Symbols.
/// GP-0133: als kleines Telefon wie beim Branchenführer (eigene Grafik, keine fremden Bilder): Kamera über dem Teller,
/// dann „Wird ausgewertet“, dann der fertige Beispiel-Eintrag. Farben und Maße aus `SurfaceStyle`, Bewegung über `Z2Motion`.
/// Nur neue Oberfläche und Stufe 2; die Stufe-1-Seite bleibt unverändert. Läuft einmal ab (keine Schleife, kein Blinken).
/// Mit „Bewegung reduzieren“ steht gleich das fertige Bild da, ohne Bewegung.
enum WelcomeDemo {
    /// Schritte der Vorführung, in dieser Reihenfolge.
    /// `photo`: Kamera über dem Teller, `arrow`: wird ausgewertet, `number`: fertiger Beispiel-Eintrag.
    enum Step: Int, CaseIterable {
        case photo = 0, arrow, number
    }

    /// Die Beispielzahl: nur zum Zeigen, kein Wert für den Nutzer.
    static let exampleKcal = 650

    /// Nur neue Oberfläche und Stufe 2 (nie den Schlüssel roh lesen).
    static func isOn(defaults: UserDefaults) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults) == SurfaceStyle.stage2
    }

    /// Mit „Bewegung reduzieren“ keine Bewegung: gleich das fertige Bild.
    static func animates(reduceMotion: Bool) -> Bool { !reduceMotion }

    /// Der Schritt, mit dem die Ansicht beginnt.
    static func initialStep(reduceMotion: Bool) -> Step { animates(reduceMotion: reduceMotion) ? .photo : .number }

    /// Wartezeit (Sekunden) vor jedem folgenden Schritt. Leer ohne Bewegung. Insgesamt unter drei Sekunden.
    static func delays(reduceMotion: Bool) -> [(step: Step, after: Double)] {
        animates(reduceMotion: reduceMotion) ? [(.arrow, 0.9), (.number, 1.4)] : []
    }

    static func isVisible(_ part: Step, at current: Step) -> Bool { part.rawValue <= current.rawValue }
}

struct WelcomeDemoView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: WelcomeDemo.Step?
    /// Größe des Telefons wächst mit der Schrift mit.
    @ScaledMetric(relativeTo: .body) private var phoneWidth: CGFloat = 150

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var current: WelcomeDemo.Step { step ?? WelcomeDemo.initialStep(reduceMotion: reduceMotion) }

    var body: some View {
        VStack(spacing: style.spacing.s) {
            phone
                .frame(maxWidth: .infinity)
            Text(T("gp64.demo.caption"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp64.demo.a11y", WelcomeDemo.exampleKcal))
        .task { await run() }
    }

    /// Eigenes, schlichtes Telefon: Rahmen, Bildschirm, darin je Schritt eine Ansicht.
    private var phone: some View {
        let width: CGFloat = min(phoneWidth, 220)
        let shape = RoundedRectangle(cornerRadius: style.cardRadius * 1.6, style: .continuous)
        return ZStack {
            shape.fill(style.card.color)
            shape.strokeBorder(style.primaryText.color, lineWidth: 5)
            screen
                .padding(style.spacing.m)
        }
        .frame(width: width, height: width * 1.75)
        .shadow(color: style.primaryText.color.opacity(style.cardStyle.shadow ? 0.08 : 0), radius: 10, x: 0, y: 4)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var screen: some View {
        switch current {
        case .photo: cameraScreen
        case .arrow: analyzingScreen
        case .number: resultScreen
        }
    }

    /// Schritt 1: Sucher-Ecken über einem Teller, Auslöser unten.
    private var cameraScreen: some View {
        VStack(spacing: style.spacing.s) {
            Spacer(minLength: 0)
            ZStack {
                plate(size: 72)
                Image(systemName: "viewfinder")
                    .font(.largeTitle.weight(.ultraLight))
                    .imageScale(.large)
                    .foregroundColor(style.primaryText.color)
            }
            Spacer(minLength: 0)
            Circle()
                .strokeBorder(style.primaryText.color, lineWidth: 3)
                .frame(width: 30, height: 30)
        }
    }

    /// Schritt 2: kleiner Teller und eine ruhige Zeile „Wird ausgewertet …“ (kein Drehen, kein Blinken).
    private var analyzingScreen: some View {
        VStack(spacing: style.spacing.s) {
            Spacer(minLength: 0)
            plate(size: 48)
            Text(T("z2s.demo.analyzing"))
                .font(.caption2.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Capsule()
                .fill(style.cardBorder.color)
                .frame(height: 4)
                .overlay(alignment: .leading) {
                    Capsule().fill(style.kcalAccent.color).frame(width: 40, height: 4)
                }
            Spacer(minLength: 0)
        }
    }

    /// Schritt 3: fertiger Beispiel-Eintrag mit Zahl (nur ein Beispiel) und drei Farbstrichen ohne Zahlen.
    private var resultScreen: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Spacer(minLength: 0)
            HStack(spacing: style.spacing.xs) {
                plate(size: 28)
                Text(T("z2s.demo.meal"))
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(String(WelcomeDemo.exampleKcal))
                    .font(.title2.weight(.bold))
                    .fontDesign(style.numberDesign)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                Text(T("gp64.demo.unit"))
                    .font(.caption2)
                    .foregroundColor(style.secondaryText.color)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            HStack(spacing: style.spacing.xs) {
                Capsule().fill(style.proteinAccent.color).frame(height: 4)
                Capsule().fill(style.carbsAccent.color).frame(height: 4)
                Capsule().fill(style.fatAccent.color).frame(height: 4)
            }
            Spacer(minLength: 0)
        }
        .padding(style.spacing.xs)
        .background(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous).fill(style.background.color))
    }

    private func plate(size: CGFloat) -> some View {
        ZStack {
            Circle().fill(style.cardBorder.color)
            Circle().strokeBorder(style.secondaryText.color, lineWidth: 1.5).padding(size * 0.14)
            Image(systemName: "fork.knife")
                .font(size > 40 ? .title3.weight(.semibold) : .caption2.weight(.semibold))
                .foregroundColor(style.primaryText.color)
        }
        .frame(width: size, height: size)
    }

    private func run() async {
        guard step == nil else { return }
        step = WelcomeDemo.initialStep(reduceMotion: reduceMotion)
        for item in WelcomeDemo.delays(reduceMotion: reduceMotion) {
            try? await Task.sleep(nanoseconds: UInt64(item.after * 1_000_000_000))
            if Task.isCancelled { return }
            // Bewegung nur über Z2Motion (D283): ohne „Bewegung reduzieren“ kurz weich, sonst ohne Bewegung.
            Z2Motion.change(reduceMotion: reduceMotion) { step = item.step }
        }
    }
}
