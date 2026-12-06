import SwiftUI
import PhotoCore

/// D234 (Inventar Nr. 1 Willkommen): ruhige Vorführung „Teller-Foto → Zahl“ aus eigenen Formen und SF Symbols.
/// Nur neue Oberfläche und Stufe 2; die Stufe-1-Seite bleibt unverändert. Läuft einmal ab (keine Schleife, kein Blinken).
/// Mit „Bewegung reduzieren“ steht gleich das fertige Bild da, ohne Bewegung.
enum WelcomeDemo {
    /// Schritte der Vorführung, in dieser Reihenfolge.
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
        animates(reduceMotion: reduceMotion) ? [(.arrow, 0.7), (.number, 1.0)] : []
    }

    static func isVisible(_ part: Step, at current: Step) -> Bool { part.rawValue <= current.rawValue }
}

struct WelcomeDemoView: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step: WelcomeDemo.Step?

    private var current: WelcomeDemo.Step { step ?? WelcomeDemo.initialStep(reduceMotion: reduceMotion) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                plateTile
                Image(systemName: typeSize.isAccessibilitySize ? "arrow.down" : "arrow.right")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .opacity(WelcomeDemo.isVisible(.arrow, at: current) ? 1 : 0)
                numberTile
            }
            Text(T("gp64.demo.caption"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp64.demo.a11y", WelcomeDemo.exampleKcal))
        .task { await run() }
    }

    private var plateTile: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous).fill(theme.accent.opacity(0.10))
            Circle().stroke(theme.accent, lineWidth: 3).padding(16)
            Circle().fill(theme.accent.opacity(0.25)).padding(30)
            Image(systemName: "fork.knife")
                .font(.title3.weight(.semibold))
                .foregroundStyle(theme.accent)
        }
        .frame(width: 96, height: 96)
        .accessibilityHidden(true)
    }

    private var numberTile: some View {
        VStack(spacing: 2) {
            Text(String(WelcomeDemo.exampleKcal))
                .font(theme.font(.title, weight: .bold))
                .monospacedDigit()
            Text(T("gp64.demo.unit"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minWidth: 96, minHeight: 96)
        .padding(.horizontal, 8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(theme.accent.opacity(0.10)))
        .opacity(WelcomeDemo.isVisible(.number, at: current) ? 1 : 0)
        .accessibilityHidden(true)
    }

    private func run() async {
        guard step == nil else { return }
        step = WelcomeDemo.initialStep(reduceMotion: reduceMotion)
        for item in WelcomeDemo.delays(reduceMotion: reduceMotion) {
            try? await Task.sleep(nanoseconds: UInt64(item.after * 1_000_000_000))
            if Task.isCancelled { return }
            withAnimation(.easeOut(duration: 0.5)) { step = item.step }
        }
    }
}
