import SwiftUI

// GP-0374: Bausteine, die auf allen Hauptseiten gleich aussehen (Entwurf „Dein Tag auf einem Teller“). Farben nur aus
// `SurfaceStyle` und `Z2PlateTone`.

/// Titel jeder Hauptseite: 32 Semibold, linksbündig, 44 hoch.
struct Z2PageTitle: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 32

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: min(size, 56), weight: .semibold))
            .foregroundColor(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Die eine große Zahl einer Seite mit ihrem Wort daneben; passt beides nicht in eine Zeile, steht das Wort darunter.
struct Z2BigNumber: View {
    let number: String
    let words: String
    /// Letzte Worte in Grün und halbfett („im Zielbereich“).
    var good: String? = nil
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 64
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                figure.fixedSize()
                label.fixedSize()
            }
            HStack(alignment: .lastTextBaseline, spacing: style.spacing.s) {
                figure.fixedSize()
                label.lineLimit(2).frame(minWidth: 120, alignment: .leading)
            }
            VStack(alignment: .leading, spacing: 0) {
                // Ohne feste Höhe schrumpfte die Zahl bei großer Schrift unter ihre Worte.
                figure.fixedSize(horizontal: false, vertical: true)
                label.fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(.body)
        .foregroundColor(style.primaryText.color)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var label: Text {
        guard let good else { return Text(words) }
        return Text(words) + Text(verbatim: " ") + Text(good).fontWeight(.semibold).foregroundColor(style.balanceGood.color)
    }

    private var figure: some View {
        Text(number)
            .font(.system(size: min(size, 96), weight: .light))
            .tracking(-2)
            .foregroundColor(style.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.numericText())
    }
}

/// Umschalter als Kapsel, 44 hoch. Bei Bedienungshilfen-Schriftgrößen stehen die Möglichkeiten als Zeilen untereinander.
struct Z2Segments<Value: Hashable>: View {
    struct Item: Identifiable {
        let value: Value
        let title: String
        var spoken: String? = nil
        var id: Value { value }
    }

    let items: [Item]
    let selection: Value?
    let onSelect: (Value) -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: style.spacing.xs) { ForEach(items) { option($0) } }
                    .padding(style.spacing.xs)
                    .background(Z2PlateTone.track.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
            } else {
                HStack(spacing: 0) { ForEach(items) { option($0) } }
                    .padding(2)
                    .background(Z2PlateTone.track.color, in: Capsule())
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Form des gewählten Felds: Kapsel wie der Umschalter; untereinander gleichlaufend mit der Ecke des Umschalters.
    private var chosenShape: AnyShape {
        typeSize.isAccessibilitySize
            ? AnyShape(RoundedRectangle(cornerRadius: style.cardRadius - style.spacing.xs, style: .continuous))
            : AnyShape(Capsule())
    }

    private func option(_ item: Item) -> some View {
        let chosen: Bool = item.value == selection
        return Button { onSelect(item.value) } label: {
            Text(item.title)
                .font(.subheadline.weight(chosen ? .semibold : .regular))
                .foregroundColor(chosen ? style.primaryText.color : style.secondaryText.color)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, style.spacing.xs)
                .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 60 : 40)
                .background {
                    if chosen {
                        chosenShape
                            // Dunkel ist die Karte dunkler als die Schiene; gewählt muss sich in beiden Fassungen abheben.
                            .fill(scheme == .dark ? style.primaryText.color.opacity(0.2) : style.card.color)
                            .shadow(color: Z2PlateTone.shade.color.opacity(0.08), radius: 2, x: 0, y: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(item.spoken ?? item.title)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

/// Eine Antwort auf eine Frage: Knöpfe als Kapseln nebeneinander, 46 hoch, die Wahl mit kräftiger Kante. Passen sie nicht in
/// eine Zeile (lange Sprache), stehen sie zu zweit, bei Bedienungshilfen-Schriftgrößen untereinander.
struct Z2ChoiceRow: View {
    struct Item: Identifiable {
        let id: String
        let title: String
        var spoken: String? = nil
        let isOn: Bool
        let action: () -> Void
    }

    let items: [Item]
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                column
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: style.spacing.s) { ForEach(items) { option($0, isWhole: true) } }
                    VStack(spacing: style.spacing.s) {
                        ForEach(Array(stride(from: 0, to: items.count, by: 2)), id: \.self) { start in
                            HStack(spacing: style.spacing.s) {
                                ForEach(items[start..<min(start + 2, items.count)]) { option($0, isWhole: true) }
                            }
                        }
                    }
                    column
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var column: some View {
        VStack(spacing: style.spacing.s) { ForEach(items) { option($0, isWhole: false) } }
    }

    private func option(_ item: Item, isWhole: Bool) -> some View {
        Button(action: item.action) {
            Text(item.title)
                .font(.callout.weight(item.isOn ? .semibold : .medium))
                .foregroundColor(style.primaryText.color)
                .multilineTextAlignment(.center)
                .lineLimit(isWhole ? 1 : nil)
                .fixedSize(horizontal: isWhole, vertical: true)
                .padding(.horizontal, style.spacing.s)
                .frame(maxWidth: .infinity, minHeight: isWhole ? 46 : 60)
                .background(style.card.color, in: Capsule())
                .overlay(Capsule().strokeBorder(item.isOn ? style.accentTint.color : Z2PlateTone.ring.color,
                                                lineWidth: item.isOn ? 2 : 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.spoken ?? item.title)
        .accessibilityAddTraits(item.isOn ? .isSelected : [])
    }
}

/// Runder Knopf 44 pt im Kopf einer Seite, überall gleich groß. `isOn`: gerade aufgeklappt.
struct Z2RoundIcon: View {
    let symbol: String
    var isOn: Bool = false
    /// Neue Gestaltung (`LookVariant.bold`): auf einem Foto in hell und dunkel weiß mit dunklem Zeichen.
    var onPhoto: Bool = false
    private var ink: Color { onPhoto ? Z2BoldTone.ink.color : SurfaceStyle.current.primaryText.color }
    private var ground: Color { onPhoto ? Z2BoldTone.photoButton.color.opacity(0.94) : SurfaceStyle.current.card.color }

    var body: some View {
        Image(systemName: symbol)
            .font(.body.weight(.semibold))
            .dynamicTypeSize(.large) // 17 pt, der Kreis bleibt 44
            .foregroundColor(isOn ? SurfaceStyle.current.accentTint.color : ink)
            .frame(width: 44, height: 44)
            .background(ground, in: Circle())
            .shadow(color: Z2PlateTone.shade.color.opacity(0.1), radius: 4, x: 0, y: 2)
            .contentShape(Circle())
    }
}

/// Farben und Zeichen der Tage, einmal erklärt (dieselben Zeichen wie an den kleinen Tellern), je mit Anzahl.
struct Z2LevelLegend: View {
    struct Counts: Equatable {
        var inside: Int = 0
        var below: Int = 0
        var over: Int = 0

        /// Zählt gewertete Tage, die vorbei sind; der laufende Tag zählt noch nicht.
        static func make(_ days: [(date: Date, level: Z2PlateDay.Level?)], today: Date = .now,
                         calendar: Calendar = .app) -> Counts {
            var out = Counts()
            let start: Date = calendar.startOfDay(for: today)
            for day in days where calendar.startOfDay(for: day.date) < start {
                switch day.level {
                case .inside: out.inside += 1
                case .below: out.below += 1
                case .over: out.over += 1
                case nil: break
                }
            }
            return out
        }
    }

    let counts: Counts
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                item(.inside, T("gp374.level.inside", counts.inside)).fixedSize()
                Spacer(minLength: 12)
                item(.below, T("gp374.level.below", counts.below)).fixedSize()
                Spacer(minLength: 12)
                item(.over, T("gp374.level.over", counts.over)).fixedSize()
            }
            VStack(alignment: .leading, spacing: style.spacing.s) {
                item(.inside, T("gp374.level.inside", counts.inside))
                item(.below, T("gp374.level.below", counts.below))
                item(.over, T("gp374.level.over", counts.over))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func item(_ level: Z2PlateDay.Level, _ text: String) -> some View {
        HStack(spacing: style.spacing.s) {
            Z2LevelMark(level: level, side: 14)
            Text(text)
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
        }
    }
}

/// Wie ein Tag liegt, als Zeichen: Haken im Zielbereich, Pfeil hoch darüber, Pfeil runter darunter. Farbe und Form zusammen.
struct Z2LevelMark: View {
    let level: Z2PlateDay.Level
    var side: CGFloat = 14

    var body: some View {
        Circle()
            .fill(fill)
            .overlay {
                Glyph(level: level)
                    .stroke(level == .over ? Z2PlateTone.onOver.color : Z2PlateTone.onMark.color,
                            style: StrokeStyle(lineWidth: side * 0.14, lineCap: .round, lineJoin: .round))
            }
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }

    private var fill: Color {
        switch level {
        case .inside: return SurfaceStyle.current.balanceGood.color
        case .over: return Z2PlateTone.over.color
        case .below: return Z2PlateTone.below.color
        }
    }

    /// Maße auf einen Kreis von 12 Punkten bezogen, Mitte 0.
    struct Glyph: Shape {
        let level: Z2PlateDay.Level

        func path(in rect: CGRect) -> Path {
            let unit: CGFloat = min(rect.width, rect.height) / 12
            func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.midX + x * unit, y: rect.midY + y * unit) }
            var path = Path()
            switch level {
            case .inside:
                path.addLines([at(-2.7, 0.1), at(-0.8, 2), at(2.8, -1.9)])
            case .over:
                path.addLines([at(0, 3), at(0, -3)])
                path.addLines([at(-2.4, -0.7), at(0, -3), at(2.4, -0.7)])
            case .below:
                path.addLines([at(0, -3), at(0, 3)])
                path.addLines([at(-2.4, 0.7), at(0, 3), at(2.4, 0.7)])
            }
            return path
        }
    }
}

/// Ein Tag im Jahr: dasselbe Zeichen; ohne Wertung nur ein kleiner Punkt.
struct Z2LevelDot: View {
    let level: Z2PlateDay.Level?
    let side: CGFloat

    var body: some View {
        ZStack {
            if let level {
                Z2LevelMark(level: level, side: side)
            } else {
                Circle().fill(Z2PlateTone.ring.color).frame(width: 4, height: 4)
            }
        }
        .frame(width: side, height: side)
    }
}

/// Ein Tag in Kalender und Fortschritt: ob etwas eingetragen ist, wie er gezählt wird, sein Füllstand und kleiner Teller.
struct Z2DayMark {
    var has: Bool
    var level: Z2PlateDay.Level?
    var plate: Z2PlateDay?
    var photos: [UUID: UIImage] = [:]
}

extension Z2DayMark {
    /// Tage mit Lage und kleinem Teller, für „Heute“, Kalender und Fortschritt dieselbe Rechnung. `level` kommt aus der einen
    /// Zählung; `nil` = nicht gewertet (Schutz, unvollständig, laufender Tag).
    static func plate(of meals: [Meal], level: Z2PlateDay.Level?, range: Z2TargetRange.Range?, target: Double) -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = meals.map {
            Z2PlateDay.Portion(id: $0.id, name: $0.name, kcal: $0.kcal, protein: $0.protein)
        }
        let eaten: Double = Z2OneCount.shownKcal(meals.totals.kcal, hasEstimates: meals.hasEstimates)
        let goal: Double = max(range?.high ?? 0, target, 1)
        var plate = Z2PlateDay.make(portions: portions, shownEaten: eaten, goal: goal, low: range?.low, high: range?.high)
        plate?.countedLevel = level
        plate?.isRated = level != nil
        return plate
    }

    static func make(meals: [Meal], level: Z2PlateDay.Level?, range: Z2TargetRange.Range?, target: Double,
                     withPhotos: Bool = true) -> Z2DayMark {
        let list: [Meal] = meals.sorted { $0.date < $1.date }
        var mark = Z2DayMark(has: !list.isEmpty, level: level, plate: nil)
        guard !list.isEmpty else { return mark }
        mark.plate = plate(of: list, level: level, range: range, target: target)
        guard withPhotos else { return mark }
        for meal in list {
            if let image = Z2PlateImages.mini(id: meal.id, load: { meal.photo }) { mark.photos[meal.id] = image }
        }
        return mark
    }

    /// Wort zum Teller eines Tages; ohne Wertung (Schutzfall, zahlenarm, unvollständig) keins.
    func wordKey(isToday: Bool) -> String? {
        guard has, plate != nil else { return nil }
        if isToday { return "gp375.day.running" }
        switch level {
        case .inside: return "gp300.word.inside"
        case .below: return "gp375.day.below"
        case .over: return "gp375.day.over"
        case nil: return nil
        }
    }
}

/// Ein Tag als Zeile bei Bedienungshilfen-Schriftgrößen: Tag und Zeichen, darunter das Wort. GP-0376: ohne Teller; auf 88 pt
/// war er nur ein Fleck und machte jede Zeile doppelt so hoch.
struct Z2DayRow: View {
    let title: String
    let mark: Z2DayMark?
    let isToday: Bool
    var isSelected: Bool = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: style.spacing.m) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundColor(isSelected ? style.accentTint.color : style.primaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Z2DaySign(mark: mark, side: 44, isToday: isToday)
            }
            if let key = mark?.wordKey(isToday: isToday) {
                Text(T(key)).font(.callout).foregroundColor(style.secondaryText.color)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, style.spacing.m)
        .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(style.cardBorder.color).frame(height: 1) }
        .contentShape(Rectangle())
    }
}

/// GP-0376: Lage eines Tages nur als Zeichen (Wochenleiste, Zeilen in größter Schrift). Der laufende Tag und Tage ohne
/// Wertung (Schutzfall, zahlenarm) haben nur einen blauen Punkt für „eingetragen“; ohne Eintrag bleibt die Stelle leer.
struct Z2DaySign: View {
    let mark: Z2DayMark?
    let side: CGFloat
    var isToday: Bool = false

    var body: some View {
        ZStack {
            if let level = mark?.level, !isToday {
                Z2LevelMark(level: level, side: side)
            } else if mark?.has == true {
                Circle().fill(SurfaceStyle.current.accentTint.color).frame(width: side * 0.42, height: side * 0.42)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// Zeile einer Speisenliste ohne Karte: 76 hoch (auf „Heute“ 50), eine feine Linie nur zwischen den Zeilen.
struct SurfaceListSegment: ViewModifier {
    let isFirst: Bool
    let isLast: Bool
    var height: CGFloat = 76

    func body(content: Content) -> some View {
        content
            .padding(.vertical, height < 76 ? SurfaceStyle.current.spacing.xs : SurfaceStyle.current.spacing.s)
            .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
            .overlay(alignment: .bottom) {
                if !isLast {
                    Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1)
                }
            }
            .contentShape(Rectangle())
    }
}

extension View {
    func surfaceListSegment(isFirst: Bool, isLast: Bool, height: CGFloat = 76) -> some View {
        modifier(SurfaceListSegment(isFirst: isFirst, isLast: isLast, height: height))
    }

    /// Hauptseiten laufen über der Menüleiste weich aus: Man sieht, dass es darunter weitergeht.
    /// GP-0383: Das unterste Stück ist deckend, so hoch wie der Fotoknopf über die Leiste ragt; so liegt er nie auf einer Zeile.
    /// `height`: ganze Höhe; „Heute“ nimmt einen kürzeren, damit die Überschrift „Gegessen“ darüber ganz lesbar bleibt.
    func z2BottomFade(height: CGFloat = 48) -> some View {
        let ground: Color = SurfaceStyle.current.background.color
        return overlay(alignment: .bottom) {
            VStack(spacing: 0) {
                LinearGradient(colors: [ground.opacity(0), ground], startPoint: .top, endPoint: .bottom)
                    .frame(height: max(height - Z2FirstMealRow.solidFoot, 0))
                ground.frame(height: Z2FirstMealRow.solidFoot)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Meldet die Höhe dieser Ansicht, anfangs und bei jeder Änderung.
    func z2OnHeight(_ report: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { report(geo.size.height) }
                    .onChange(of: geo.size.height) { _, new in report(new) }
            }
        }
    }

    /// Meldet die Oberkante dieser Ansicht im benannten Raum, anfangs und bei jeder Änderung.
    func z2OnTop(in space: String, _ report: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                let top: CGFloat = geo.frame(in: .named(space)).minY
                Color.clear
                    .onAppear { report(top) }
                    .onChange(of: top) { _, new in report(new) }
            }
        }
    }

    /// Fester Fuß einer Seite: deckender Grund mit klarer Oberkante, nie ein Verlauf über Text.
    /// `showsLine`: nur, solange Inhalt darunter durchrollt.
    func surfaceFooter(showsLine: Bool = true) -> some View {
        padding(.horizontal, SurfaceStyle.current.pageMargin)
            .padding(.vertical, SurfaceStyle.current.footerPadding)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                SurfaceStyle.current.background.color
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .top) {
                        if showsLine { Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1) }
                    }
            }
    }
}

/// GP-0382: Der runde Fotoknopf ragt über die Menüleiste. Läge in der Ruhelage der Name der ersten Mahlzeit hinter ihm, rückt
/// die Liste so weit nach unten, dass „Gegessen“ frei steht und der Name ganz im deckenden Fuß verschwindet. GP-0383: Läge
/// die Überschrift selbst im Auslauf, beginnt sie erst unter der Leiste.
enum Z2FirstMealRow {
    /// Zeile wie `surfaceListSegment(height:)` auf „Heute“; der Name steht in ihrer Mitte.
    static let height: CGFloat = 50
    static let nameInset: CGFloat = 14
    /// So weit steht der Knopf samt Rand über der Leiste (Kern, `TabShell`).
    static let buttonLift: CGFloat = 11
    /// Deckender Teil des Auslaufs. GP-0387: neun Punkt Luft über dem Knopf, damit auch halb ausgeblendeter Text ihn nie berührt.
    static let solidFoot: CGFloat = buttonLift + 9
    /// Ganzer Auslauf auf „Heute“.
    static let fade: CGFloat = solidFoot + 12

    /// Zusätzlicher Abstand über „Gegessen“; 0, wenn Überschrift und Name frei stehen oder ganz unter der Leiste liegen.
    /// `gap`: Abstand zwischen Überschrift und erster Zeile.
    static func push(rowTop: CGFloat, titleHeight: CGFloat, gap: CGFloat = 8, barTop: CGFloat) -> CGFloat {
        guard barTop > 0 else { return 0 }
        let clear: CGFloat = barTop - fade
        let titleBottom: CGFloat = rowTop - gap
        if titleBottom > clear {
            // Die Überschrift stünde halb im Auslauf: ganz darunter.
            return max(barTop - (titleBottom - titleHeight), 0)
        }
        // Der Name läge im Auslauf: So weit hinab, wie die Überschrift noch frei bleibt.
        let nameBottom: CGFloat = rowTop + height - nameInset
        return nameBottom > clear ? clear - titleBottom : 0
    }

    /// GP-0385: Ist die Liste verschoben, beginnt der Name erst unter der Oberkante der Leiste. Vorher lag er auf den Punkt genau
    /// hinter dem Knopf, und eine Zeile mehr darüber genügte, damit er daneben hervorsah.
    static func drop(push: CGFloat) -> CGFloat { push > 0 ? 16 : 0 }
}

/// GP-0388: Eine Zeile, deren Text in den Auslauf über der Menüleiste gerät, verschwindet ganz, statt halb neben oder unter dem
/// Fotoknopf stehen zu bleiben. Beim Rollen kommt sie auf wenigen Punkten Weg weich wieder.
enum Z2RowClear {
    /// So weit rollt eine Zeile zwischen ganz da und ganz weg. Kurz, damit keine Zeile halb verblasst stehen bleibt und gesperrt wirkt.
    static let range: CGFloat = 2
    /// Höhere Zeilen (Karten, größte Schrift) laufen wie bisher im Auslauf aus: Sie auszublenden ließe eine große Lücke.
    static let maxHeight: CGFloat = 120

    /// `bottom`: Unterkante der Zeile, `inset`: Luft unter ihrem Text, `barTop`: Oberkante der Leiste, `fade`: Höhe des Auslaufs.
    static func opacity(bottom: CGFloat, height: CGFloat, inset: CGFloat, barTop: CGFloat, fade: CGFloat) -> Double {
        guard barTop > 0, height > 0, height <= maxHeight else { return 1 }
        let over: CGFloat = bottom - inset - (barTop - fade)
        guard over > 0 else { return 1 }
        return Double(max(1 - over / range, 0))
    }
}

extension View {
    /// `space`: benannter Raum der Liste, `barTop`: ihre Höhe (`z2OnHeight`), `fade`: wie bei `z2BottomFade`.
    func z2RowClear(space: String, barTop: CGFloat, fade: CGFloat, inset: CGFloat = 0) -> some View {
        visualEffect { content, geo in
            let frame: CGRect = geo.frame(in: .named(space))
            let shown: Double = Z2RowClear.opacity(bottom: frame.maxY, height: frame.height, inset: inset, barTop: barTop, fade: fade)
            return content.opacity(shown)
        }
    }
}

/// Lage zweier Zeilen von „Heute“. Bewusst ohne Beobachtung, damit das Rollen nichts neu zeichnet.
final class Z2ListMarks {
    /// Kopfzeile; `nil`, wenn sie weggerollt ist.
    var head: CGFloat?
    /// Überschrift „Gegessen“ ohne ihren Zusatzabstand.
    var eaten: CGFloat?

    /// Nur solange die Kopfzeile ganz zu sehen ist: Danach meldet eine Liste ihre Lage nicht mehr verlässlich.
    var distance: CGFloat? {
        guard let head, let eaten, head >= 0 else { return nil }
        return eaten - head
    }
}

/// Leere letzte Zeile einer Liste: Am Ende der Seite steht das Letzte über dem Auslauf (`z2BottomFade`).
struct Z2BottomRoom: View {
    /// GP-0388: höher als der ganze Auslauf (48), damit auch die letzte Zeile frei steht.
    static let height: CGFloat = 56

    var body: some View {
        Color.clear
            .frame(height: Self.height)
            .listRowInsets(EdgeInsets()).listRowSeparator(.hidden).listRowBackground(Color.clear)
            .accessibilityHidden(true)
    }
}

/// Auslauf über einem festen Fuß: Eine angeschnittene Zeile verschwindet ganz, statt halb lesbar stehen zu bleiben.
struct Z2FootFade: View {
    var height: CGFloat = 56

    var body: some View {
        let ground: Color = SurfaceStyle.current.background.color
        LinearGradient(stops: [.init(color: ground.opacity(0), location: 0), .init(color: ground.opacity(0.92), location: 0.6),
                               .init(color: ground, location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Kleiner Teller eines Tages (Woche, Monat). Ohne Zahlen (Schutzfall) nur ein Punkt für „eingetragen“, keine Wertung.
struct Z2DayPlate: View {
    let mark: Z2DayMark?
    var side: CGFloat = 42
    var isFuture: Bool = false
    /// Der laufende Tag ist noch nicht gewertet.
    var isRunning: Bool = false

    var body: some View {
        if let plate = mark?.plate {
            Z2PlateRing(plate: plate, side: side, photos: mark?.photos ?? [:], isRunning: isRunning)
        } else {
            ZStack {
                Z2PlateRing(plate: Z2PlateDay(segments: []), side: side, isFuture: !isRunning, isRunning: isRunning)
                if mark?.has == true, !isFuture, !isRunning {
                    Circle().fill(SurfaceStyle.current.accentTint.color).frame(width: side * 0.2, height: side * 0.2)
                }
            }
        }
    }
}

/// GP-0385: Ein Tag im Monat: die Zahl in einem Ring, unten rechts das Zeichen der Lage. Regel wie am großen Teller: Solange das
/// Ziel offen ist, reicht der Ring so weit wie das Gegessene; voll grün = im Zielbereich, voll orange = darüber.
struct Z2DayRing: View {
    let day: String
    let mark: Z2DayMark?
    var side: CGFloat = 38
    /// Der laufende Tag ist noch nicht gewertet: blau, ohne Zeichen.
    var isRunning: Bool = false
    var isSelected: Bool = false
    var isFuture: Bool = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Länge des farbigen Bogens (0 bis 1). Ohne Wertung und ohne Zahlen (Schutz, zahlenarm) keiner.
    static func filled(_ mark: Z2DayMark?, isRunning: Bool) -> Double {
        guard let mark, let plate = mark.plate else { return 0 }
        if isRunning { return min(max(plate.eatenEnd, 0), 1) }
        switch mark.level {
        case .inside, .over: return 1
        case .below: return min(max(plate.eatenEnd, 0), 1)
        case nil: return 0
        }
    }

    private var tone: Color { isRunning ? style.accentTint.color : Z2PlateRing.smallRim(mark?.level).color }

    var body: some View {
        let line: CGFloat = 3.5
        let share: CGFloat = CGFloat(Self.filled(mark, isRunning: isRunning))
        ZStack {
            if isSelected { Circle().fill(Z2PlateTone.accentSoft.color) }
            if mark?.has == true, !isFuture {
                Circle().inset(by: line / 2).stroke(Z2PlateTone.bar.color, lineWidth: line)
                Circle().inset(by: line / 2)
                    .trim(from: 0, to: share)
                    .stroke(tone, style: StrokeStyle(lineWidth: line, lineCap: share < 1 ? .round : .butt))
                    // Ein Kreis beginnt rechts, der Teller oben.
                    .rotationEffect(.degrees(-90))
            }
            Text(verbatim: day)
                .font(.callout.weight(isSelected || isRunning ? .semibold : .regular))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundColor(isSelected || isRunning ? style.accentTint.color
                                 : (isFuture ? style.secondaryText.color : style.primaryText.color))
                .padding(.horizontal, line + 2)
        }
        .frame(width: side, height: side)
        .overlay(alignment: .bottomTrailing) {
            if !isRunning, !isFuture {
                if let level = mark?.level {
                    Z2LevelMark(level: level, side: 13)
                        .padding(1.5)
                        .background(style.background.color, in: Circle())
                        .offset(x: 3, y: 3)
                } else if mark?.has == true {
                    // Nicht gewertet: nur „eingetragen“.
                    Circle().fill(style.accentTint.color).frame(width: 7, height: 7).offset(x: -1, y: -1)
                }
            }
        }
    }
}
