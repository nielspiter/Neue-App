import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): dasselbe Tal wie beim Wecken als randloses Bild hinter Startseite, Verlauf und Bezahlseite. Die Sonnen
// stehen vor dem Himmel und hinter dem Kamm. Unten geht das Bild weich in den Grund der Seite über.

/// Bild mit Horizont auf `horizon` (von der Oberkante des Bildes). Unter `horizon + fadeStart + fadeLength` ist nur noch Grund.
struct DawnPicture<Suns: View>: View {
    let width: CGFloat
    let horizon: CGFloat
    let fadeStart: CGFloat
    let fadeLength: CGFloat
    /// Dunkel und gestellt: Nach dem Sonnenuntergang wird der Himmel blau.
    var isDusk = false
    @ViewBuilder let suns: () -> Suns
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.pageGround) private var pageGround

    /// Höhe des ganzen Fotos: Der Himmel reicht immer bis oben, das Foto immer über beide Seitenränder.
    static func photoHeight(width: CGFloat, horizon: CGFloat) -> CGFloat {
        let tall = horizon * 1.07 * Valley.photo.height / Valley.horizon
        let wide = width * Valley.photo.height / Valley.photo.width
        return max(tall, wide)
    }

    private var isDark: Bool { colorScheme == .dark }
    private var height: CGFloat { horizon + fadeStart + fadeLength }

    var body: some View {
        let tall = Self.photoHeight(width: width, horizon: horizon)
        let photo = CGSize(width: tall * Valley.photo.width / Valley.photo.height, height: tall)
        let place = CGSize(width: (width - photo.width) / 2, height: horizon - tall * Valley.horizon / Valley.photo.height)
        ZStack(alignment: .topLeading) {
            valley(photo).offset(place)
            if isDark { shade }
            suns()
            valley(photo)
                .mask { Image(Valley.hills).resizable().frame(width: photo.width, height: photo.height) }
                .offset(place)
            LinearGradient(colors: [pageGround.opacity(0), pageGround], startPoint: .top, endPoint: .bottom)
                .frame(width: width, height: fadeLength + 1)
                .offset(y: horizon + fadeStart)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func valley(_ size: CGSize) -> some View {
        ZStack {
            Image((isDark ? SkyPhoto.first : SkyPhoto.morning).rawValue).resizable()
            if isDark { Image(SkyPhoto.blue.rawValue).resizable().opacity(isDusk ? 1 : 0) }
        }
        .frame(width: size.width, height: size.height)
    }

    /// Dunkler Himmel hinter der hellen Schrift; am Horizont bleibt das Licht.
    private var shade: some View {
        LinearGradient(stops: [.init(color: Palette.skyShade.opacity(0.35), location: 0),
                               .init(color: Palette.skyShade.opacity(0.35), location: 0.7),
                               .init(color: Palette.skyShade.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(width: width, height: horizon)
    }
}

/// Eine Sonne mit ihrem Schein, mittig auf `center`.
struct DawnSun: View {
    let center: CGPoint
    let radius: CGFloat
    /// Stärke des Scheins, 0…1.
    var glow = 1.0
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let near = (colorScheme == .dark ? 0.5 : 0.42) * glow
        ZStack {
            RadialGradient(stops: [.init(color: Palette.sunGlow.opacity(near), location: 0.36),
                                   .init(color: Palette.sunGlow.opacity(0.16 * glow), location: 0.58),
                                   .init(color: Palette.sunGlow.opacity(0), location: 1)],
                           center: .center, startRadius: 0, endRadius: radius * 2.5)
                .frame(width: radius * 5, height: radius * 5)
            Circle().fill(LinearGradient(stops: [.init(color: Color(hex: 0xFFCF6E), location: 0),
                                                 .init(color: Color(hex: 0xFDB437), location: 0.38),
                                                 .init(color: Color(hex: 0xF08E12), location: 0.82)],
                                         startPoint: .top, endPoint: .bottom))
                .frame(width: radius * 2, height: radius * 2)
        }
        .position(center)
    }
}

/// Lichtsäule von einer Sonne bis zum Kamm.
struct DawnBeam: View {
    let x: CGFloat
    let top: CGFloat
    let bottom: CGFloat
    let width: CGFloat

    var body: some View {
        let height = max(0, bottom - top)
        Rectangle()
            .fill(LinearGradient(stops: [.init(color: Palette.sunGlow.opacity(0.62), location: 0),
                                         .init(color: Palette.sunGlow.opacity(0.24), location: 0.6),
                                         .init(color: Palette.sunGlow.opacity(0.1), location: 1)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: width, height: height)
            .blur(radius: 6)
            .position(x: x, y: top + height / 2)
    }
}

// MARK: Maße

/// Startseite: wo der Horizont liegt und wie groß die Sonne ist. Höhen ohne die Statusleiste.
struct DawnNight: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Mitte der Sonne über dem Horizont; gestellt liegt sie darunter.
    let lift: CGFloat
    /// Platz unter dem Horizont im ersten Bild.
    let below: CGFloat

    /// Mitte der Sonne über dem Horizont, in Radien.
    static let up: CGFloat = 0.52
    static let sunk: CGFloat = -0.74
    /// Knopf, Satz und Nebenwege, solange der Wecker steht.
    static let setContent: CGFloat = 166

    /// Sichtbarer Anteil der Sonne: so weit nimmt sie den Tipp an.
    static var visible: Double { Double((1 + up) / 2) }

    /// `text` = gemessene Höhe der Schrift über der Sonne. Braucht sie mehr Platz, schrumpft erst die Sonne, dann rückt der Horizont tiefer.
    static func make(size: CGSize, text: CGFloat, isSet: Bool, isBig: Bool) -> DawnNight {
        let share = isSet ? sunk : up
        let cap = 1 + share
        let below = isSet ? max(size.height * 0.31, setContent + 16) : size.height * 0.31
        let gap: CGFloat = isSet ? 20 : (isBig ? 28 : 56)
        let least: CGFloat = isSet ? 90 : (isBig ? 110 : 84)
        let horizon = max(size.height - below, text + gap + least * cap)
        let radius = min(size.width * 0.357, (horizon - text - gap) / cap)
        return DawnNight(horizon: horizon, radius: radius, lift: radius * share, below: below)
    }
}

/// Verlauf, 7 Tage: jede Nacht als Sonne, geordnet nach der Bettzeit, die Höhe sagt, wie gut es morgens ging.
struct DawnWeek: Equatable {
    struct Night: Equatable, Identifiable {
        let item: SunItem
        let isEarly: Bool
        var id: Date { item.id }
        var feeling: Int { Int(item.feeling.rounded()) }
    }

    let horizon: CGFloat
    let radius: CGFloat
    /// Abstand zwischen zwei Stufen des Gefühls.
    let rise: CGFloat
    /// Mitte der ersten Sonne und Abstand von Sonne zu Sonne.
    let first: CGFloat
    let step: CGFloat
    /// Kleines iPhone: Das Bild unter dem Horizont ist niedriger.
    let isCompact: Bool

    /// Bettzeiten und Gruppen unter dem Horizont.
    var timeTop: CGFloat { isCompact ? 41 : 69 }
    var captionTop: CGFloat { isCompact ? 70 : 106 }
    var fade: (start: CGFloat, length: CGFloat) { isCompact ? (20, 40) : (34, 62) }
    static let timeHeight: CGFloat = 26

    /// Früheste Bettzeit zuerst, gerechnet vom Abend an: 23:10 steht vor 0:20.
    static func order(_ facts: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> [Night] {
        func offset(_ night: NightFacts) -> TimeInterval {
            night.bedtime.timeIntervalSince(BedSpan.evening(for: night.bedtime, calendar: night.bedCalendar(calendar)))
        }
        let sorted = facts.filter { $0.wakeTime != nil }.sorted { offset($0) < offset($1) }
        return sorted.flatMap { night -> [Night] in
            let isEarly = TrendStatement.isEarly(night, calendar: calendar)
            return SunGroup.items([night], calendar: calendar).map { Night(item: $0, isEarly: isEarly) }
        }
    }

    /// `height` = sichtbare Höhe der Rollfläche, `text` = gemessene Höhe von Satz und Beleg.
    static func make(width: CGFloat, height: CGFloat, text: CGFloat, count: Int) -> DawnWeek {
        let isCompact = height < 580
        let columns = CGFloat(max(7, count))
        // Alle Sonnen bleiben im Seitenrand, mit etwas Luft dazwischen.
        let radius = min(27, (width - 2 * Metrics.side - 5 * (columns - 1)) / (2 * columns))
        let step = (width - 2 * Metrics.side - 2 * radius) / (columns - 1)
        let least = text + 24 + 2 * radius + 3 * 50
        let horizon = max(height - (isCompact ? 135 : 190), least)
        let rise = min(84 * min(1.15, horizon / 512), (horizon - text - 24 - radius) / 3)
        let first = (width - step * CGFloat(max(0, count - 1))) / 2
        return DawnWeek(horizon: horizon, radius: radius, rise: rise, first: first, step: step, isCompact: isCompact)
    }

    func x(_ index: Int) -> CGFloat { first + step * CGFloat(index) }

    /// Mitte der Sonne über dem Horizont: „Mäßig“ ist halb zu sehen, „Schlecht“ nur noch als Rand.
    func lift(_ feeling: Int) -> CGFloat { feeling <= 1 ? -radius * 0.5 : 2 + rise * CGFloat(feeling - 2) }

    /// Wo ein Wort auf der Höhe seines Gefühls frei steht, ohne Sonne oder Lichtsäule dahinter: rechts, sonst links, sonst nirgends.
    func isFree(_ level: Int, trailing: Bool, feelings: [Int], width: CGFloat) -> Bool {
        let word: CGFloat = 92
        return feelings.indices.allSatisfy { index in
            let x = self.x(index)
            let isNear = trailing ? x + radius > width - Metrics.side - word : x - radius < Metrics.side + word
            return !isNear || feelings[index] < level
        }
    }

    /// Trennlinie zwischen den Nächten vor und nach Mitternacht; `nil`, wenn es nur eine Art gibt.
    func middle(_ nights: [Night]) -> CGFloat? {
        let early = nights.filter(\.isEarly).count
        guard early > 0, early < nights.count else { return nil }
        return (x(early - 1) + x(early)) / 2
    }
}

/// Bezahlseite: Maße des Vergleichsbildes, die größte Fassung zuerst. Höhen ohne die Statusleiste.
struct DawnPlus: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Abstand vom Horizont bis zu den Unterschriften.
    let caption: CGFloat
    /// Titel neben dem Schließen-Knopf statt darunter.
    let isCompact: Bool

    static let large = DawnPlus(horizon: 312, radius: 88, caption: 76, isCompact: false)
    static let medium = DawnPlus(horizon: 284, radius: 76, caption: 62, isCompact: false)
    static let small = DawnPlus(horizon: 256, radius: 64, caption: 48, isCompact: false)
    static let compact = DawnPlus(horizon: 206, radius: 60, caption: 42, isCompact: true)
    static let tiny = DawnPlus(horizon: 186, radius: 50, caption: 36, isCompact: true)

    /// Mitten der beiden Sonnen, Anteil der Breite.
    static let centers: [CGFloat] = [0.29, 0.735]

    /// Auf schmalen iPhones kleiner: 12 Punkt bleiben zwischen den Sonnen.
    func fitting(width: CGFloat) -> CGFloat { min(radius, ((Self.centers[1] - Self.centers[0]) * width - 12) / 2) }

    private static let lifts: [CGFloat] = [-0.7, -0.4, -0.12, 0.8, 1.05]

    /// Mitte der Sonne über dem Horizont in Radien, auch für Zwischenwerte.
    static func lift(_ feeling: Double) -> CGFloat {
        let value = min(5, max(1, feeling)) - 1
        let low = min(3, Int(value))
        return lifts[low] + (lifts[low + 1] - lifts[low]) * CGFloat(value - Double(low))
    }

    /// Mitte des Worts: in der Sonne, bei einer flachen in ihrem sichtbaren Teil.
    static func wordLift(_ lift: CGFloat) -> CGFloat { lift > 0.5 ? lift : (1 + lift) / 2 }
}

// MARK: Seite

/// Rollende Seite mit Himmel bis unter die Statusleiste: Erst beim Rollen legt sich dort Milchglas über die Schrift.
struct SkyPage: ViewModifier {
    let isScrolled: Bool
    static let space = "himmel.rollen"

    func body(content: Content) -> some View {
        content
            .background { SkyGround() }
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1)
                    .background(.ultraThinMaterial, ignoresSafeAreaEdges: .top)
                    .opacity(isScrolled ? 1 : 0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Hinter dem Bild: oben die Farbe des Himmels, unten der Grund. Zu sehen nur, wenn man über den Rand hinaus zieht.
private struct SkyGround: View {
    @Environment(\.pageGround) private var pageGround

    var body: some View {
        VStack(spacing: 0) {
            Palette.skyTop
            pageGround
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// Am Inhalt einer Rollfläche mit `coordinateSpace(name: SkyPage.space)`.
    func tracksScroll(_ isScrolled: Binding<Bool>) -> some View {
        background {
            GeometryReader { proxy in
                let moved = proxy.frame(in: .named(SkyPage.space)).minY < -12
                Color.clear.onChange(of: moved, initial: true) { _, now in isScrolled.wrappedValue = now }
            }
        }
    }

    /// Meldet die eigene Höhe. Beim ersten Mal ohne Bewegung: Die Seite steht gleich richtig da.
    func readsHeight(_ height: Binding<CGFloat>) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.height, initial: true) { _, new in
                    guard abs(new - height.wrappedValue) > 0.5 else { return }
                    var change = Transaction()
                    change.disablesAnimations = height.wrappedValue == 0
                    withTransaction(change) { height.wrappedValue = new }
                }
            }
        }
    }
}
