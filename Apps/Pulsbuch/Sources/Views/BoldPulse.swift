import SwiftUI
import UIKit
import PhotoCore

// Die neue Gestaltung (`LookVariant.bold`) von „Heute“: Die Messung ist ein Körper mit Licht, der zwischen den zwei Ziellinien hängt.
// Seine Enden liegen genau auf dem oberen und dem unteren Wert. Was heute noch kommt, ist eine gestrichelte Form von Linie zu Linie.

/// Farben der neuen Gestaltung.
enum BoldSky {
    static let top = dyn(0xF6F7F9, 0x14181F)
    static let middle = dyn(0xE3EBF4, 0x1B222D)
    static let bottom = dyn(0xDBE5F0, 0x0B0B0F)
    /// Mitte des Grunds auf der Bezahlseite; er endet in der Farbe des Papiers.
    static let offer = dyn(0xE1E9F3, 0x1B222D)
    /// Fläche unter einer Ziellinie.
    static let zone = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? mix(0x5E7391, 0.38) : mix(0xFFFFFF, 0.95) })
    static let open = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? mix(0xFFFFFF, 0.04) : mix(0xFFFFFF, 0.35) })
    /// Schrift auf einem Körper: hell auf dunkel, im dunklen Modus umgekehrt. Mindestens 4,5 zu 1 auf jeder Stufe.
    static let onBody = dyn(0xFFFFFF, 0x0B0B0F)
    static let shadow = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? mix(0x000000, 0.55) : mix(0x1B2A44, 0.3) })

    /// Lichtkante, Mitte und Schattenseite eines Körpers.
    static func body(_ part: Daypart) -> [Color] {
        switch part {
        case .morning: return [dyn(0x56627A, 0xF4F6F9), dyn(0x363F4F, 0xC3CAD5), dyn(0x1F2733, 0x8B94A3)]
        case .evening: return [dyn(0x607595, 0xB4C0D2), dyn(0x526789, 0x8FA0BA), dyn(0x3D5070, 0x7186A3)]
        case .daytime, .night: return [dyn(0x6B7380, 0xD5DAE2), dyn(0x5A626F, 0xB2B9C5), dyn(0x464D59, 0x8B93A0)]
        }
    }

    /// Nicht im Ziel.
    static let over = [dyn(0xCF3D70, 0xFFC2D5), dyn(0xC2255C, 0xFF7FA5), dyn(0x8C1540, 0xD9608A)]

    /// Quer über den Körper: Das Licht liegt auf einem Fünftel der Breite.
    static func light(_ colors: [Color]) -> Gradient {
        Gradient(stops: [.init(color: colors[1], location: 0), .init(color: colors[0], location: 0.22),
                         .init(color: colors[1], location: 0.6), .init(color: colors[2], location: 1)])
    }

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? mix(dark, 1) : mix(light, 1) })
    }

    private static func mix(_ rgb: UInt32, _ alpha: CGFloat) -> UIColor {
        UIColor(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255, blue: CGFloat(rgb & 0xFF) / 255, alpha: alpha)
    }
}

/// Grund der ganzen Seite „Heute“, auch hinter der Leiste unten.
struct BoldSkyView: View {
    var body: some View {
        LinearGradient(stops: [.init(color: BoldSky.top, location: 0), .init(color: BoldSky.middle, location: 0.45),
                               .init(color: BoldSky.bottom, location: 1)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

/// Reine Rechnung der neuen Seite „Heute“.
enum BoldPulse {
    /// Eine Form im Bild: ein gemessenes Mittel oder, ohne `mean`, eine Tageszeit, die heute noch kommt.
    struct Item: Equatable, Identifiable {
        let part: Daypart
        let mean: Average?
        var isNewest = false
        var id: String { part.rawValue }
    }

    /// Der Tag der neuesten Messung: höchstens zwei Formen, die neueste immer. Steht heute erst eine Tageszeit da, kommt daneben die
    /// nächste, die noch offen ist. Wer nur an eine Tageszeit erinnert werden will, bekommt auch hier nur diese.
    static func items(_ values: [ReadingValue], sitting: Insights.Sitting, plan: ReminderPlan, now: Date,
                      calendar: Calendar = TextLanguage.calendar) -> [Item] {
        let day = values.filter { calendar.isDate($0.date, inSameDayAs: sitting.date) }
        let parts = Insights.dayparts(day).sorted { newest($0.readings) < newest($1.readings) }
        var result: [Item] = parts.suffix(2).map { found in
            Item(part: found.part, mean: Insights.average(found.readings), isNewest: found.part == sitting.part)
        }
        guard result.count == 1, calendar.isDate(sitting.date, inSameDayAs: now) else { return result }
        let next = [Daypart.morning, .evening].first { part in
            let isWanted = !plan.isOn || plan.timeText(part) != nil
            let isMissing = !parts.contains { $0.part == part }
            return isWanted && isMissing && Insights.isOpen(part, on: now, now: now, calendar: calendar)
        }
        if let next { result.append(Item(part: next, mean: nil)) }
        return result
    }

    private static func newest(_ readings: [ReadingValue]) -> Date { readings.map(\.instant).max() ?? .distantPast }

    /// Oberes und unteres Ende des Bilds in mmHg: alle Werte und beide Grenzen, ein Maßstab.
    struct Scale: Equatable {
        let top: Double
        let bottom: Double
        let height: CGFloat

        init(_ means: [Average], target: TargetRange?, height: CGFloat) {
            let highs = means.map(\.exactSystolic) + (target.map { [Double($0.systolicBelow)] } ?? [])
            let lows = means.map(\.exactDiastolic) + (target.map { [Double($0.diastolicBelow)] } ?? [])
            let highest = highs.max() ?? 140
            top = highest
            bottom = min(lows.min() ?? 80, highest - 10)
            self.height = height
        }

        func y(_ value: Double) -> CGFloat { CGFloat((top - value) / (top - bottom)) * height }
        func length(_ mean: Average) -> CGFloat { max(y(mean.exactDiastolic) - y(mean.exactSystolic), 0) }

        /// Anteil des kürzesten Körpers an der Höhe des Bilds.
        static func share(_ means: [Average], target: TargetRange?) -> CGFloat {
            let scale = Scale(means, target: target, height: 1)
            return means.map(scale.length).min() ?? 0
        }
    }

    /// Kürzer darf kein Körper sein, sonst passen seine zwei Zahlen mit „mmHg“ nicht hinein.
    static let leastBody: CGFloat = 104
    static let leastHero: CGFloat = 150
    static let mostHero: CGFloat = 320
    /// Hoch genug, dass in der Messwoche Punkte und Ziellinien klar getrennt sind.
    static let leastWeek: CGFloat = 84
    static let mostWeek: CGFloat = 116

    /// Liegen die Werte so weit vom Ziel oder so eng beieinander, dass die Zahlen nicht in den Körper passen, zeigt die bisherige Seite sie.
    static func isShown(_ means: [Average], target: TargetRange?) -> Bool {
        !means.isEmpty && Scale.share(means, target: target) >= 0.4
    }

    struct Heights: Equatable {
        let verdict: CGFloat
        let hero: CGFloat
        let week: CGFloat
        /// Die Seite rollt: Die Zeile „Im Ziel: morgens 5 von 7“ steht dann über den zwei Spuren und ist gleich zu sehen.
        let isScrolling: Bool
    }

    /// Alles außer Urteil, Körper und Spuren.
    static let around: CGFloat = 219

    /// `need`: Länge des neuesten Körpers, in den seine Zahlen so groß wie auf der bisherigen Seite passen. Auf hohen Bildschirmen passt
    /// alles ohne Rollen, dafür werden die Zahlen notfalls etwas kleiner. Auf niedrigen bleiben sie groß und die Seite rollt.
    static func heights(_ page: CGFloat, share: CGFloat, need: CGFloat, hasExcess: Bool) -> Heights {
        let verdict: CGFloat = page >= 600 ? 44 : 36
        let fixed = verdict * 1.2 + around + (hasExcess ? 24 : 0)
        let free = page - fixed
        let part = max(share, 0.4)
        let ideal = min(max(leastHero, max(need, leastBody) / part), mostHero)
        let week = min(max(free - ideal, leastWeek), mostWeek)
        let least = page < 540 ? ideal : max(leastHero, leastBody / part, ideal * 0.8)
        let hero = min(max(free - week, least), max(min(ideal * 1.1, mostHero), least))
        return Heights(verdict: verdict, hero: hero, week: week, isScrolling: fixed + week + hero > page + 1)
    }

    /// Breite des neuesten Körpers.
    static func width(_ page: CGFloat) -> CGFloat { min(page * 0.44, 190) }

    /// Wie die Zahlen in einem Körper stehen.
    struct Figures: Equatable {
        let size: CGFloat
        /// Von den runden Enden bis zur oberen und zur unteren Zahl.
        let top: CGFloat
        let bottom: CGFloat
        /// Passen „Oben“ und „Unten“ dazu? „mmHg“ steht immer zwischen den Zahlen.
        let hasNames: Bool
        /// So lang muss der Körper dafür sein.
        let need: CGFloat
    }

    /// Luft zwischen einem Wort und einer Zahl.
    static let air: CGFloat = 8

    /// „Oben“ und „Unten“ stehen in den runden Enden, die Zahlen erst dort, wo der Körper für sie breit genug ist.
    static func figures(_ mean: ShownMean, size: CGFloat, width: CGFloat, label: CGFloat, hasNames: Bool) -> Figures {
        let line = Praxis.lineHeight(label)
        let fitted = InkMetrics.fitting(["\(mean.systolic)", "\(mean.diastolic)"], size: size, width: width * 0.84)
        func end(_ value: Int, _ name: String) -> CGFloat {
            let digits = depth(InkMetrics("\(value)", size: fitted).width, in: width)
            guard hasNames else { return max(digits, 12) }
            let word = max(depth(min(Praxis.width(name, label), width * 0.8), in: width) + 3, 10)
            return max(digits, word + line + air)
        }
        let top = end(mean.systolic, T("value.top"))
        let bottom = end(mean.diastolic, T("value.bottom"))
        let need = top + bottom + 2 * InkMetrics("0", size: fitted).height + line + 2 * air
        return Figures(size: fitted, top: top, bottom: bottom, hasNames: hasNames, need: need)
    }

    /// Die größten Zahlen, höchstens `most`, die in diesen Körper passen. Erst wenn sie sehr klein würden, fallen „Oben“ und „Unten“ weg.
    static func fitting(_ mean: ShownMean, body: CGFloat, width: CGFloat, label: CGFloat, most: CGFloat) -> Figures {
        for hasNames in [true, false] {
            var size = most
            while size >= (hasNames ? 40 : 16) {
                let found = figures(mean, size: size, width: width, label: label, hasNames: hasNames)
                if found.need <= body { return found }
                size -= 1
            }
        }
        return figures(mean, size: 16, width: width, label: label, hasNames: false)
    }

    /// So weit vom runden Ende ist ein Körper so breit wie `wide`.
    static func depth(_ wide: CGFloat, in width: CGFloat) -> CGFloat {
        let radius = width / 2
        let half = min(wide / 2, radius)
        return radius - (radius * radius - half * half).squareRoot()
    }

    /// Schrift in einem Körper.
    static func label(isLarge: Bool) -> CGFloat { Praxis.size(15, relativeTo: .footnote, max: isLarge ? 22 : 18) }
}

/// Die Zeichnung: Ziellinien über die ganze Breite, davor die Körper, rechts unter den Linien ihre Grenzen und dazwischen, wann die
/// nächste Messung ist.
struct BoldPulseHero: View {
    let items: [BoldPulse.Item]
    let target: TargetRange?
    /// Vom höchsten bis zum tiefsten Wert.
    let height: CGFloat
    /// Größe der Zahlen, wenn der Platz reicht.
    let most: CGFloat
    /// „Nächste Messung heute, 19:30“, solange heute noch eine Tageszeit offen ist.
    var next: String?
    /// 0 bis 1: Der neueste Körper wächst nach einer neuen Messung von oben nach unten.
    var progress: CGFloat = 1
    /// Was VoiceOver nach den zwei Werten sagt.
    let meta: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var label: CGFloat { BoldPulse.label(isLarge: isLarge) }
    private var goalText: CGFloat { Praxis.size(15, relativeTo: .footnote, max: isLarge ? 24 : 18) }
    private var nameText: CGFloat { Praxis.size(17, max: isLarge ? 26 : 21) }
    /// Größte Schrift: nur die neueste Tageszeit, dafür groß. Die anderen stehen in der Liste der Woche.
    private var shown: [BoldPulse.Item] { isLarge ? items.filter(\.isNewest) : items }

    private var scale: BoldPulse.Scale { BoldPulse.Scale(shown.compactMap(\.mean), target: target, height: height) }
    private let lead: CGFloat = 4
    private var foot: CGFloat { Praxis.lineHeight(nameText) + 12 }

    var body: some View {
        GeometryReader { geo in
            let row = places(geo.size.width)
            let end = geo.size.width - Praxis.gutter
            let from = min((row.last.map { $0.x + $0.width } ?? 0) + Self.gap, end - 1)
            ZStack(alignment: .topLeading) {
                ForEach(row) { place in
                    shape(place.item, width: place.width).offset(x: place.x, y: lead + top(place.item))
                    name(place.item, width: place.width + Self.gap - 2).offset(x: place.x - Self.gap / 2 + 1, y: lead + height + 10)
                }
                limits(from: from, to: end)
                if let next, !isLarge { nextText(next, from: from, to: end) }
            }
        }
        .frame(height: lead + height + foot)
        .background(alignment: .top) { ground.frame(height: lead + height + foot + 24) }
    }

    // MARK: Plätze

    private static let gap: CGFloat = 12

    private struct Place: Identifiable {
        let item: BoldPulse.Item
        let x: CGFloat
        let width: CGFloat
        var id: String { item.id }
    }

    /// Der neueste Körper ist breit genug für große Zahlen, der andere schmaler. Den Rest bekommen die Worte rechts.
    private func places(_ page: CGFloat) -> [Place] {
        let newest: CGFloat = isLarge ? page * 0.5 : BoldPulse.width(page)
        let rest = page - 2 * Praxis.gutter - newest - 2 * Self.gap
        var x = Praxis.gutter
        return shown.map { item in
            var width: CGFloat
            if let mean = item.mean {
                // Ein kurzer Körper wird schmaler, damit er aufrecht bleibt.
                width = min(item.isNewest ? newest : page * 0.22, max(scale.length(mean) * 0.9, 80))
            } else {
                width = min(max(rest - (next.map { Self.wide($0, nextSize) } ?? 0), 64), 84)
            }
            width = width.rounded()
            defer { x += width + Self.gap }
            return Place(item: item, x: x, width: width)
        }
    }

    private var nextSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 19) }

    /// Breite des längsten Worts, halbfett.
    private static func wide(_ text: String, _ size: CGFloat) -> CGFloat {
        let words = text.split(whereSeparator: \.isWhitespace).map { Praxis.width(String($0), size) }
        return ((words.max() ?? 0) * 1.08).rounded(.up)
    }

    /// Zwischen den zwei Ziellinien, ein Wort je Zeile oder mehr. Kein Wort wird getrennt: Ist eines zu lang, wird die Schrift kleiner.
    private func nextText(_ text: String, from: CGFloat, to: CGFloat) -> some View {
        let line = target == nil ? 0 : Praxis.lineHeight(goalText) + 6
        let upper = target.map { scale.y(Double($0.systolicBelow)) } ?? 0
        let lower = target.map { scale.y(Double($0.diastolicBelow)) } ?? height
        let size = nextSize * min((to - from) / max(Self.wide(text, nextSize), 1), 1)
        return Text(text).font(.system(size: size, weight: .semibold)).foregroundStyle(Praxis.ink)
            .multilineTextAlignment(.trailing)
            .minimumScaleFactor(0.75)
            .frame(width: max(to - from, 1), height: max(lower - upper - line - 4, 1), alignment: .trailing)
            .offset(x: from, y: lead + upper + line)
            .accessibilityIdentifier("today.next")
    }

    // MARK: Linien

    private var ground: some View {
        Canvas { context, size in
            guard let target else { return }
            zone(Double(target.systolicBelow), length: height * 0.42, in: context, width: size.width)
            zone(Double(target.diastolicBelow), length: foot + 24, in: context, width: size.width)
        }
        .accessibilityHidden(true)
    }

    private func zone(_ value: Double, length: CGFloat, in context: GraphicsContext, width: CGFloat) {
        let y = lead + scale.y(value)
        let fade = Gradient(colors: [BoldSky.zone, BoldSky.zone.opacity(0)])
        context.fill(Path(CGRect(x: 0, y: y, width: width, height: length)),
                     with: .linearGradient(fade, startPoint: CGPoint(x: 0, y: y), endPoint: CGPoint(x: 0, y: y + length)))
        context.fill(Path(CGRect(x: 0, y: y - 0.75, width: width, height: 1.5)), with: .color(Praxis.goal))
    }

    /// „unter 135“ und „unter 85“ rechts neben den Körpern, jede unter ihrer Linie: Dort liegt das Ziel.
    @ViewBuilder
    private func limits(from: CGFloat, to: CGFloat) -> some View {
        if let target {
            limit(target.systolicBelow, width: to - from)
                .offset(x: from, y: lead + scale.y(Double(target.systolicBelow)) + 4)
            limit(target.diastolicBelow, width: to - from)
                .offset(x: from, y: lead + scale.y(Double(target.diastolicBelow)) + 4)
        }
    }

    private func limit(_ value: Int, width: CGFloat) -> some View {
        Text(T("goal.limit", value)).font(.system(size: goalText, weight: .medium)).foregroundStyle(Praxis.mute)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: max(width, 1), alignment: .trailing)
            .accessibilityHidden(true)
    }

    // MARK: Körper

    private func top(_ item: BoldPulse.Item) -> CGFloat {
        if let mean = item.mean { return scale.y(mean.exactSystolic) }
        return openRange.top
    }

    /// Von Linie zu Linie. Ohne Ziel so lang wie die neueste Messung, ihre Lage sagt dann nichts.
    private var openRange: (top: CGFloat, length: CGFloat) {
        guard let target else { return (0, height) }
        let upper = scale.y(Double(target.systolicBelow)) + 4
        return (upper, max(scale.y(Double(target.diastolicBelow)) + 3 - upper, 1))
    }

    @ViewBuilder
    private func shape(_ item: BoldPulse.Item, width: CGFloat) -> some View {
        if let mean = item.mean {
            let meaning = item.isNewest ? meta : "mmHg"
            let length = scale.length(mean)
            BoldBody(mean: mean, part: item.part, target: target, width: width, length: length,
                     figures: BoldPulse.fitting(mean.shown(target), body: length, width: width, label: label, most: most),
                     label: label, progress: item.isNewest ? progress : 1)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Spoken.mean(mean, target: target, meta: "\(meaning), \(item.part.title)"))
                .accessibilityIdentifier(item.isNewest ? "today.value" : "today.value.\(item.part.rawValue)")
        } else {
            open(item, width: width)
        }
    }

    private func open(_ item: BoldPulse.Item, width: CGFloat) -> some View {
        Capsule().fill(BoldSky.open)
            .overlay { Capsule().strokeBorder(Praxis.radio, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 8])) }
            .overlay {
                Text(T("today.open")).font(.system(size: goalText)).foregroundStyle(Praxis.mute)
                    .multilineTextAlignment(.center).minimumScaleFactor(0.7)
                    .padding(.horizontal, 7)
            }
            .frame(width: width, height: openRange.length)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(item.part.title), \(T("today.open"))")
            .accessibilityIdentifier("today.openpart")
    }

    private func name(_ item: BoldPulse.Item, width: CGFloat) -> some View {
        Text(item.part.title).font(.system(size: nameText, weight: item.isNewest ? .semibold : .regular))
            .foregroundStyle(item.isNewest ? Praxis.ink : Praxis.mute)
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: width)
            .accessibilityHidden(true)
    }
}

/// Ein Wertepaar als Körper mit Licht. Himbeere ist die Hälfte, deren Wert nicht im Ziel ist.
private struct BoldBody: View {
    let mean: Average
    let part: Daypart
    let target: TargetRange?
    let width: CGFloat
    let length: CGFloat
    let figures: BoldPulse.Figures
    let label: CGFloat
    var progress: CGFloat = 1

    var body: some View {
        let shown = mean.shown(target)
        surface
            .frame(width: width, height: length)
            .clipShape(Capsule())
            .overlay { Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1.5) }
            .mask(alignment: .top) { Capsule().frame(width: width, height: max(length * progress, 1)) }
            .shadow(color: BoldSky.shadow, radius: 18, x: min(width * 0.16, 20), y: min(width * 0.2, 24))
            .overlay {
                VStack(spacing: 0) {
                    if figures.hasNames { word(T("value.top")).padding(.bottom, BoldPulse.air) }
                    InkNumber("\(shown.systolic)", size: figures.size, color: BoldSky.onBody)
                    Spacer(minLength: 0)
                    word("mmHg")
                    Spacer(minLength: 0)
                    InkNumber("\(shown.diastolic)", size: figures.size, color: BoldSky.onBody)
                    if figures.hasNames { word(T("value.bottom")).padding(.top, BoldPulse.air) }
                }
                .padding(.top, figures.top - words + spare)
                .padding(.bottom, figures.bottom - words + spare)
                .opacity(progress < 1 ? Double(max(progress * 2 - 1, 0)) : 1)
            }
    }

    /// Höhe von „Oben“ oder „Unten“ mit der Luft zur Zahl.
    private var words: CGFloat { figures.hasNames ? Praxis.lineHeight(label) + BoldPulse.air : 0 }
    /// Bleibt Platz, rücken die Zahlen aus den runden Enden zur Mitte.
    private var spare: CGFloat { min(max((length - figures.need) / 5, 0), 14) }

    private func word(_ text: String) -> some View {
        Text(text).font(.system(size: label)).foregroundStyle(BoldSky.onBody)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 8)
    }

    private var surface: some View {
        let check = target?.check(mean) ?? TargetCheck()
        return ZStack {
            LinearGradient(gradient: BoldSky.light(BoldSky.body(part)), startPoint: .leading, endPoint: .trailing)
            if !check.isUnder {
                LinearGradient(gradient: BoldSky.light(BoldSky.over), startPoint: .leading, endPoint: .trailing)
                    .mask {
                        LinearGradient(stops: [.init(color: .black.opacity(check.isUpperOver ? 1 : 0), location: 0.46),
                                               .init(color: .black.opacity(check.isLowerOver ? 1 : 0), location: 0.54)],
                                       startPoint: .top, endPoint: .bottom)
                    }
            }
        }
    }
}
