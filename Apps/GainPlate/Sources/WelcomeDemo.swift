import SwiftUI
import PhotoCore

/// D234 (Inventar Nr. 1 Willkommen): ruhige Vorführung aus eigenen Formen und eigenen Beispielbildern: ein Tag füllt den Teller.
/// Farben und Maße aus `SurfaceStyle`, Bewegung über `Z2Motion`.
/// Nur neue Oberfläche und Stufe 2; die Stufe-1-Seite bleibt unverändert. Läuft einmal ab (keine Schleife, kein Blinken).
/// Mit „Bewegung reduzieren“ steht gleich das fertige Bild da, ohne Bewegung.
enum WelcomeDemo {
    /// Schritte der Vorführung, in dieser Reihenfolge.
    /// `photo`: die erste Mahlzeit, `arrow`: drei Mahlzeiten, `number`: der ganze Tag.
    enum Step: Int, CaseIterable {
        case photo = 0, arrow, number
    }

    /// Nur neue Oberfläche und Stufe 2 (nie den Schlüssel roh lesen).
    static func isOn(defaults: UserDefaults) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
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

/// GP-0374: die Vorführung ist der Teller selbst: erst eine Mahlzeit, dann drei, dann der ganze Tag mit grünem Rand. Genau so
/// sieht es später auf „Heute“ aus. Beispielbilder, keine Zahlen und keine Daten der Person.
struct WelcomeDemoView: View {
    /// Größe, die neben den Texten noch Platz hat (`Z2WelcomeFit`); `nil` = nur nach dem Bildschirm.
    var fittedSide: CGFloat? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step: WelcomeDemo.Step?

    private var current: WelcomeDemo.Step { step ?? WelcomeDemo.initialStep(reduceMotion: reduceMotion) }

    /// Fast die ganze Breite; auf kleinen iPhones begrenzt die Höhe, damit der Titel darunter sichtbar bleibt.
    static func side(screen: CGSize, isAccessibilitySize: Bool) -> CGFloat {
        let limit: CGFloat = isAccessibilitySize ? 240 : Z2WelcomeFit.largest
        return max(min(limit, screen.width - 40, screen.height * 0.41), 160)
    }

    var body: some View {
        let side: CGFloat = fittedSide
            ?? Self.side(screen: UIScreen.main.bounds.size, isAccessibilitySize: typeSize.isAccessibilitySize)
        Group {
            if let example = Z2PaywallHero.welcome {
                Z2PlateRing(plate: Self.shown(example.plate, at: current), side: side, photos: example.photos)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp374.welcome.a11y"))
        .task { await run() }
    }

    /// So viele Mahlzeiten liegen in jedem Schritt auf dem Teller.
    static func count(at step: WelcomeDemo.Step, of all: Int) -> Int {
        switch step {
        case .photo: return min(1, all)
        case .arrow: return min(3, all)
        case .number: return all
        }
    }

    static func shown(_ day: Z2PlateDay, at step: WelcomeDemo.Step) -> Z2PlateDay {
        var out: Z2PlateDay = day
        out.segments = Array(day.segments.prefix(count(at: step, of: day.segments.count)))
        return out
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

/// Teilt die erste Seite auf: Der Teller nimmt, was die Texte übrig lassen, damit der Satz darunter nie hinter dem festen Fuß
/// verschwindet, auch nicht in der längsten Sprache.
struct Z2WelcomeFit: Equatable {
    var side: CGFloat
    /// Alles ist ohne Rollen zu sehen. Sonst füllen Teller, Titel und Satz genau die Seite, und der Rest beginnt darunter.
    var showsAll: Bool

    static let largest: CGFloat = 327
    /// Neue Gestaltung: 280 bis 300, wo die Höhe reicht.
    static let boldLargest: CGFloat = 300
    static let smallest: CGFloat = 140
    /// Lieber ein großer Teller und unten etwas zum Rollen als ein kleiner Teller mit allem.
    static let stillLarge: CGFloat = 240

    /// `room`: Höhe zwischen Uhrzeit und Fuß ohne Ränder; `texts`: Kopf, Titel, Satz und ihre Abstände; `details`: was darunter
    /// folgt, mit Abstand; `width`: nutzbare Breite; `largest`: Obergrenze des Tellers.
    static func make(room: CGFloat, texts: CGFloat, details: CGFloat, width: CGFloat,
                     largest: CGFloat = Z2WelcomeFit.largest) -> Z2WelcomeFit {
        let limit: CGFloat = max(min(largest, width), smallest)
        let withAll: CGFloat = room - texts - details
        if withAll >= min(stillLarge, limit) { return Z2WelcomeFit(side: min(withAll, limit), showsAll: true) }
        return Z2WelcomeFit(side: max(min(room - texts, limit), smallest), showsAll: false)
    }
}
