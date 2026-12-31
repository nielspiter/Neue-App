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

/// Fläche hinter einem Wort im Himmel: Ohne sie wäre helle Schrift auf dem Morgenrot nicht zu lesen.
struct SkyWordPlate: View {
    static let opacity = 0.64

    var body: some View { Capsule().fill(Palette.skyPlate.opacity(Self.opacity)) }
}

// MARK: Maße

/// Startseite: wo der Horizont liegt und wie groß die Sonne ist. Höhen ohne die Statusleiste.
struct DawnNight: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Mitte der Sonne über dem Horizont.
    let lift: CGFloat
    /// Platz unter dem Horizont im ersten Bild.
    let below: CGFloat
    /// Davon für das Tal; darunter ist nur noch Grund, dort stehen Texte und Knöpfe.
    let hill: CGFloat
    /// Kleines iPhone: Abstände knapper.
    let isShort: Bool

    /// Mitte der Sonne über dem Horizont, in Radien. Gestellt steht sie halb über dem Kamm.
    static let up: CGFloat = 0.52
    static let half: CGFloat = 0

    /// Sichtbarer Anteil der Sonne: so weit nimmt sie den Tipp an.
    static var visible: Double { Double((1 + up) / 2) }

    /// `text` und `ground` = gemessene Höhen der Schrift über der Sonne und des Inhalts unter dem Tal. Brauchen sie mehr Platz, schrumpft
    /// erst die Sonne, dann rückt der Horizont tiefer und die Seite rollt.
    static func make(size: CGSize, text: CGFloat, ground: CGFloat, isSet: Bool, isBig: Bool) -> DawnNight {
        let share = isSet ? half : up
        let cap = 1 + share
        let isShort = size.height < 640
        var below: CGFloat, hill: CGFloat
        let gap: CGFloat, least: CGFloat, most: CGFloat
        if isSet {
            hill = isShort || isBig ? 44 : min(100, size.height * 0.12)
            below = hill + ground
            gap = isBig ? 8 : (isShort ? 12 : 20)
            least = isBig ? 56 : 64
            most = size.width * 0.3
        } else {
            below = max(size.height * 0.31, ground + 72)
            hill = isBig ? below * 0.87 : below - ground
            gap = isBig ? 28 : (isShort ? 40 : 56)
            least = isBig ? 110 : 84
            most = size.width * 0.357
        }
        let horizon = max(size.height - below, text + gap + least * cap)
        if !isSet, !isBig {
            // Schiebt ein Hinweis den Horizont tiefer, wird das Tal niedriger: Die Wege darunter bleiben ganz über der Leiste.
            hill = min(hill, max(44, size.height - horizon - ground))
            below = hill + ground
        }
        let radius = min(most, (horizon - text - gap) / cap)
        return DawnNight(horizon: horizon, radius: radius, lift: radius * share, below: below, hill: hill, isShort: isShort)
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
    /// Abstand von der gewählten Nacht bis zum Schnitt der Woche.
    let valuesGap: CGFloat

    /// Bettzeiten und Gruppen unter dem Horizont.
    var timeTop: CGFloat { isCompact ? 46 : 70 }
    var captionTop: CGFloat { isCompact ? 73 : 100 }
    /// Das Bild endet über den Bettzeiten: Sie stehen auf dem Grund, nicht im Nebel.
    var fade: (start: CGFloat, length: CGFloat) { isCompact ? (14, 30) : (22, 46) }
    /// Vom Horizont bis unter die gewählte Nacht: Zeiten, Gruppen, Zeiträume, Nacht.
    static func chosenEnd(isCompact: Bool) -> CGFloat { isCompact ? 193 : 232 }
    /// Dazu die Überschrift „Schnitt“ mit ihrer ersten Zeile ganz über dem weichen Auslauf.
    static let valuesHeight: CGFloat = 104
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
        let isCompact = height < 640
        let columns = CGFloat(max(7, count))
        // Alle Sonnen bleiben im Seitenrand, mit etwas Luft dazwischen.
        let radius = min(27, (width - 2 * Metrics.side - 5 * (columns - 1)) / (2 * columns))
        let step = (width - 2 * Metrics.side - 2 * radius) / (columns - 1)
        let least = text + 24 + 2 * radius + 3 * 50
        let used = chosenEnd(isCompact: isCompact), edge = Metrics.softEdge(isBig: false)
        // Entweder steht die erste Zeile des Schnitts ganz im ersten Bild, oder er beginnt erst darunter: nie halb ausgeblendet.
        let raised = height - used - valuesHeight - edge
        let showsValues = !isCompact && raised >= max(least, 340)
        let horizon = showsValues ? raised : max(height - used - edge, least)
        let valuesGap = showsValues ? 18 : max(18, height - horizon - used)
        let rise = min(84 * min(1.15, horizon / 512), (horizon - text - 24 - radius) / 3)
        let first = (width - step * CGFloat(max(0, count - 1))) / 2
        return DawnWeek(horizon: horizon, radius: radius, rise: rise, first: first, step: step, isCompact: isCompact,
                        valuesGap: valuesGap)
    }

    func x(_ index: Int) -> CGFloat { first + step * CGFloat(index) }

    /// Mitte der Sonne über dem Horizont: „Mäßig“ ist halb zu sehen, „Schlecht“ nur noch als Rand.
    func lift(_ feeling: Int) -> CGFloat { feeling <= 1 ? -radius * 0.5 : 2 + rise * CGFloat(feeling - 2) }

    /// Wo ein Wort auf der Höhe seines Gefühls frei steht, ohne Sonne oder Lichtsäule dahinter: rechts, sonst links, sonst nirgends.
    /// `word` = Breite des Worts.
    func isFree(_ level: Int, trailing: Bool, feelings: [Int], width: CGFloat, word: CGFloat = 92) -> Bool {
        return feelings.indices.allSatisfy { index in
            let x = self.x(index)
            let isNear = trailing ? x + radius > width - Metrics.side - word : x - radius < Metrics.side + word
            return !isNear || feelings[index] < level
        }
    }

    /// Ein Wort der Skala: Mitte und Höhe über dem Horizont.
    struct Level: Equatable, Identifiable {
        let feeling: Int
        let x: CGFloat
        let lift: CGFloat
        let width: CGFloat
        var id: Int { feeling }
        static let height: CGFloat = 22
    }

    /// Je vorkommender Stufe genau ein Wort: auf ihrer Höhe am rechten, sonst am linken Rand. Ist dort überall eine Sonne, steht es über
    /// einer Sonne dieser Stufe, möglichst weit rechts und nicht unter einer Nachbarin, die eine Stufe höher steht.
    func scale(_ feelings: [Int], width: CGFloat, title: (Int) -> String) -> [Level] {
        let found = Set(feelings.filter { $0 > 0 }).sorted(by: >)
        let placed = found.map { level -> Level in
            let word = min(128, CGFloat(title(level).count) * 8.6 + 16)
            let low = Metrics.side + word / 2, high = width - Metrics.side - word / 2
            if isFree(level, trailing: true, feelings: feelings, width: width, word: word) {
                return Level(feeling: level, x: high, lift: wordLift(level, with: found), width: word)
            }
            if isFree(level, trailing: false, feelings: feelings, width: width, word: word) {
                return Level(feeling: level, x: low, lift: wordLift(level, with: found), width: word)
            }
            let own = feelings.indices.filter { feelings[$0] == level }
            let open = own.filter { index in
                ![index - 1, index + 1].contains { feelings.indices.contains($0) && feelings[$0] == level + 1 }
            }
            let place = x(open.last ?? own.last ?? 0)
            let above: CGFloat = level <= 1 ? 9 : (level == 2 && found.contains(1) ? 20 : 13)
            return Level(feeling: level, x: min(max(place, low), high), lift: lift(level) + radius + above, width: word)
        }
        return Self.spread(placed)
    }

    /// Wörter, die sich berühren würden, rücken von unten nach oben auseinander.
    private static func spread(_ levels: [Level]) -> [Level] {
        var done: [Level] = []
        for level in levels.sorted(by: { $0.feeling < $1.feeling }) {
            let below = done.filter { abs($0.x - level.x) < ($0.width + level.width) / 2 }
            let least = below.map { $0.lift + Level.height }.max() ?? level.lift
            done.append(Level(feeling: level.feeling, x: level.x, lift: max(level.lift, least), width: level.width))
        }
        return done.reversed()
    }

    /// Die beiden untersten Stufen liegen dicht beieinander und halb hinter dem Kamm: Ihre Wörter stehen über ihm und nie aufeinander.
    private func wordLift(_ level: Int, with others: [Int]) -> CGFloat {
        switch level {
        case ...1: return 11
        case 2: return others.contains(1) ? 34 : 16
        default: return lift(level)
        }
    }

    /// Feine Hilfslinie auf der Höhe einer Stufe, neben ihrem Wort zu Ende. „Schlecht“ und „Mäßig“ liegen am Horizont: Dort ist der Kamm die Linie.
    struct Guide: Equatable, Identifiable {
        let feeling: Int
        let lift: CGFloat
        let start: CGFloat
        let end: CGFloat
        var id: Int { feeling }
    }

    func guides(_ levels: [Level], width: CGFloat) -> [Guide] {
        levels.filter { $0.feeling > 2 }.map { level -> Guide in
            let height = lift(level.feeling)
            var start = Metrics.side, end = width - Metrics.side
            if abs(level.lift - height) < Level.height / 2 + 2 {
                if level.x > width / 2 { end = level.x - level.width / 2 - 4 } else { start = level.x + level.width / 2 + 4 }
            }
            return Guide(feeling: level.feeling, lift: height, start: start, end: end)
        }
    }

    /// Trennlinie zwischen den Nächten vor und nach Mitternacht; `nil`, wenn es nur eine Art gibt.
    func middle(_ nights: [Night]) -> CGFloat? {
        let early = nights.filter(\.isEarly).count
        guard early > 0, early < nights.count else { return nil }
        return (x(early - 1) + x(early)) / 2
    }
}

/// Verlauf, 30 Tage: zwei große Durchschnittssonnen oder bis zu vier Wochen, jede mit ihrem Wort darüber.
struct DawnMonth: Equatable {
    struct Sun: Equatable, Identifiable {
        let id: Int
        /// Gefühl, nach dem die Höhe gezeichnet wird.
        let height: Double
        let word: String
        let caption: String
        var isPale = false
    }

    let horizon: CGFloat
    let radius: CGFloat
    /// Mitten der Sonnen und Platz je Sonne.
    let centers: [CGFloat]
    let share: CGFloat
    let isCompact: Bool
    /// So viel mehr vom Tal ist zu sehen, wenn der Himmel sonst zu leer wäre.
    var hill: CGFloat = 0

    /// Vom Horizont bis zu den Unterschriften. Das Bild endet darüber.
    var caption: CGFloat { (isCompact ? 40 : 58) + hill }
    var fade: (start: CGFloat, length: CGFloat) { (caption * 0.28, caption * 0.68) }

    /// Höhe des Worts und sein Platz über der Sonne.
    static let word: CGFloat = 30
    /// Freier Himmel zwischen Unterzeile und höchstem Wort, höchstens.
    static let air: CGFloat = 48

    /// `height` = sichtbare Höhe der Rollfläche, `text` = gemessene Höhe von Satz und Beleg, `best` = höchstes Gefühl im Bild. Gesperrt
    /// folgen unter den Zeiträumen nur zwei Zeilen, auf dem kleinen iPhone nichts.
    static func make(width: CGFloat, height: CGFloat, text: CGFloat, count: Int, best: Double = 5, isLocked: Bool = false) -> DawnMonth {
        let isCompact = height < 640
        let number = max(1, count)
        let column: CGFloat = (width - 2 * Metrics.side) / CGFloat(number)
        let centers: [CGFloat]
        let most: CGFloat, share: CGFloat
        if number == 2 {
            centers = DawnPlus.centers.map { $0 * width }
            most = min(88, (centers[1] - centers[0] - 12) / 2)
            share = width * 0.42
        } else {
            centers = (0..<number).map { index -> CGFloat in Metrics.side + column * (CGFloat(index) + 0.5) }
            most = min(88, column / 2 - 4)
            share = column
        }
        let above: CGFloat = text + 16 + word
        let below: CGFloat = isLocked ? (isCompact ? 150 : 284) : (isCompact ? 200 : 290)
        // Höchster Stand der Oberkante über dem Horizont, in Radien.
        let top: CGFloat = 1 + DawnPlus.lift(best)
        let lowest = max(height - below, above + min(most, 52) * top)
        // Bleibt über den Sonnen viel leerer Himmel, rückt das Bild hoch und zeigt dafür mehr vom Tal.
        let spare = max(0, lowest - above - most * top)
        let hill = min(64, max(0, spare - air))
        let horizon = spare > air ? above + most * top + air : lowest
        let radius = min(most, (horizon - above) / top)
        return DawnMonth(horizon: horizon, radius: radius, centers: centers, share: share, isCompact: isCompact, hill: hill)
    }

    /// Zweites, niedriges Bild weiter unten auf der Seite: ein oder zwei Sonnen im selben Tal, oben weich auslaufend.
    static func band(width: CGFloat, count: Int, best: Double) -> DawnMonth {
        let full = make(width: width, height: 2000, text: 0, count: count, best: best)
        let radius = min(64, full.radius)
        let horizon = bandEdge + word + radius * (1 + DawnPlus.lift(best))
        return DawnMonth(horizon: horizon, radius: radius, centers: full.centers, share: full.share, isCompact: true, hill: 10)
    }
    static let bandEdge: CGFloat = 44

    /// Mitte der Sonne über dem Horizont.
    func lift(_ sun: Sun) -> CGFloat { DawnPlus.lift(sun.height) * radius }

    /// Mitte des Worts über dem Horizont: über der Sonne.
    func wordLift(_ sun: Sun) -> CGFloat { lift(sun) + radius + Self.word / 2 }
}

/// Bezahlseite: Maße des Vergleichsbildes, die größte Fassung zuerst. Höhen ohne die Statusleiste.
struct DawnPlus: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Abstand vom Horizont bis zu den Unterschriften. Das Bild endet darüber.
    let caption: CGFloat
    var fade: (start: CGFloat, length: CGFloat) { (caption * 0.28, caption * 0.68) }
    /// Titel neben dem Schließen-Knopf statt darunter.
    let isCompact: Bool
    /// Höhe einer Zeile der Leistungen.
    let row: CGFloat

    static let large = DawnPlus(horizon: 312, radius: 88, caption: 58, isCompact: false, row: 40)
    static let medium = DawnPlus(horizon: 284, radius: 76, caption: 50, isCompact: false, row: 36)
    static let small = DawnPlus(horizon: 256, radius: 64, caption: 42, isCompact: false, row: 32)
    static let compact = DawnPlus(horizon: 206, radius: 60, caption: 36, isCompact: true, row: 28)
    static let tiny = DawnPlus(horizon: 186, radius: 50, caption: 32, isCompact: true, row: 24)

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

/// Rollende Seite mit Himmel bis unter die Statusleiste: Erst beim Rollen legt sich dort die Farbe des Himmels über die Schrift, unten
/// weich auslaufend.
struct SkyPage: ViewModifier {
    let isScrolled: Bool
    static let space = "himmel.rollen"

    func body(content: Content) -> some View {
        content
            .background { SkyGround() }
            .overlay(alignment: .top) {
                LinearGradient(stops: [.init(color: Palette.skyTop, location: 0), .init(color: Palette.skyTop.opacity(0.7), location: 0.4),
                                       .init(color: Palette.skyTop.opacity(0), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 32)
                    .background(alignment: .top) {
                        // Nur der Streifen der Statusleiste selbst ist deckend.
                        Color.clear.frame(height: 1).background(Palette.skyTop, ignoresSafeAreaEdges: .top)
                    }
                    .opacity(isScrolled ? 1 : 0)
                    .animation(.easeOut(duration: 0.15), value: isScrolled)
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
    /// Am Inhalt einer Rollfläche: das Bild oben, darunter bis zum Ende des Inhalts der Grund. Ohne ihn schiene beim Rollen die
    /// Kante von `SkyGround` durch.
    func skyPicture<Picture: View>(top: CGFloat, @ViewBuilder _ picture: () -> Picture) -> some View {
        background(alignment: .top) { picture().offset(y: -top) }
            .background(Palette.ground)
    }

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
