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
        /// Uhrzeit der eigenen Erinnerung, solange sie noch kommt.
        var time: String?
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
        if let next {
            let time = plan.isPast(next, now: now, calendar: calendar) ? nil : plan.timeText(next)
            result.append(Item(part: next, mean: nil, time: time))
        }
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
    static let leastWeek: CGFloat = 68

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
    static let around: CGFloat = 235

    static func heights(_ page: CGFloat, share: CGFloat, hasExcess: Bool) -> Heights {
        let verdict: CGFloat = page >= 540 ? 60 : 44
        let fixed = verdict * 1.2 + around + (hasExcess ? 24 : 0)
        let free = page - fixed
        let week = min(max(free * 0.28, leastWeek), 110)
        let least = max(leastHero, leastBody / max(share, 0.4))
        let hero = min(max(free - week, least), mostHero)
        return Heights(verdict: verdict, hero: hero, week: week, isScrolling: fixed + week + hero > page + 1)
    }

    /// Größe der Zahlen in einem Körper und ob „Oben“ und „Unten“ dazu passen. „mmHg“ steht immer dazwischen.
    static func digits(body: CGFloat, width: CGFloat, label: CGFloat, most: CGFloat) -> (size: CGFloat, hasNames: Bool) {
        let room = body - 2 * inset(width, body: body) - label - 8
        let named = (room - 2 * label - 6) / 1.42
        if named >= 30 { return (min(named, most), true) }
        return (min(max(room / 1.42, 16), most), false)
    }

    /// Abstand der Zahlen von den runden Enden.
    static func inset(_ width: CGFloat, body: CGFloat) -> CGFloat { min(width, body) * 0.18 }
}

/// Die Zeichnung: Ziellinien über die ganze Breite, davor die Körper, rechts an den Linien ihre Grenzen.
struct BoldPulseHero: View {
    let items: [BoldPulse.Item]
    let target: TargetRange?
    /// Vom höchsten bis zum tiefsten Wert.
    let height: CGFloat
    /// 0 bis 1: Der neueste Körper wächst nach einer neuen Messung von oben nach unten.
    var progress: CGFloat = 1
    /// Was VoiceOver nach den zwei Werten sagt.
    let meta: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var label: CGFloat { Praxis.size(height < 170 ? 12 : 14, relativeTo: .footnote, max: isLarge ? 22 : 17) }
    private var goalText: CGFloat { Praxis.size(15, relativeTo: .footnote, max: isLarge ? 24 : 18) }
    private var nameText: CGFloat { Praxis.size(17, max: isLarge ? 26 : 21) }
    /// Größte Schrift: nur die neueste Tageszeit, dafür groß. Die anderen stehen in der Liste der Woche.
    private var shown: [BoldPulse.Item] { isLarge ? items.filter(\.isNewest) : items }

    private var scale: BoldPulse.Scale { BoldPulse.Scale(shown.compactMap(\.mean), target: target, height: height) }
    /// Platz über dem Bild, damit „unter 135“ über seiner Linie steht.
    private var lead: CGFloat {
        guard let target else { return 4 }
        return max(Praxis.lineHeight(goalText) + 4 - scale.y(Double(target.systolicBelow)), 4)
    }
    private var foot: CGFloat { Praxis.lineHeight(nameText) + 12 }

    var body: some View {
        GeometryReader { geo in
            let width = isLarge ? min(geo.size.width * 0.44, 176) : min(geo.size.width * 0.285, 136)
            let figures = digits(width)
            ZStack(alignment: .topLeading) {
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, item in
                    let x = left + CGFloat(index) * (width + 24)
                    shape(item, width: width, figures: figures).offset(x: x, y: lead + top(item))
                    name(item, width: width).offset(x: x, y: lead + height + 10)
                }
                limits(from: left + CGFloat(max(shown.count, 1)) * (width + 24) - 14, to: geo.size.width - Praxis.gutter)
            }
        }
        .frame(height: lead + height + foot)
        .background(alignment: .top) { ground.frame(height: lead + height + foot + 24) }
    }

    private var left: CGFloat { isLarge ? Praxis.gutter : 28 }

    private func digits(_ width: CGFloat) -> (size: CGFloat, hasNames: Bool) {
        let means = shown.compactMap(\.mean)
        let shortest = means.map(scale.length).min() ?? height
        let found = BoldPulse.digits(body: shortest, width: width, label: Praxis.lineHeight(label), most: isLarge ? 76 : 58)
        let texts = means.flatMap { mean -> [String] in
            let value = mean.shown(target)
            return ["\(value.systolic)", "\(value.diastolic)"]
        }
        return (InkMetrics.fitting(texts, size: found.size, width: width * 0.74), found.hasNames)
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

    /// „unter 135“ über der oberen, „unter 85“ unter der unteren Linie, rechts neben den Körpern.
    @ViewBuilder
    private func limits(from: CGFloat, to: CGFloat) -> some View {
        if let target {
            let line = Praxis.lineHeight(goalText)
            limit(target.systolicBelow, width: to - from)
                .offset(x: from, y: lead + scale.y(Double(target.systolicBelow)) - line - 3)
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
    private func shape(_ item: BoldPulse.Item, width: CGFloat, figures: (size: CGFloat, hasNames: Bool)) -> some View {
        if let mean = item.mean {
            let meaning = item.isNewest ? meta : "mmHg"
            BoldBody(mean: mean, part: item.part, target: target, width: width, length: scale.length(mean), digits: figures.size,
                     hasNames: figures.hasNames, label: label, progress: item.isNewest ? progress : 1)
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
                VStack(spacing: 5) {
                    if let time = item.time {
                        Text(verbatim: time).font(.system(size: height < 170 ? 25 : 30)).foregroundStyle(Praxis.ink)
                            .lineLimit(1).minimumScaleFactor(0.5)
                    }
                    Text(T("today.open")).font(.system(size: goalText)).foregroundStyle(Praxis.mute)
                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.75)
                }
                .padding(.horizontal, 12)
            }
            .frame(width: width, height: openRange.length)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([item.part.title, item.time ?? "", T("today.open")].filter { !$0.isEmpty }.joined(separator: ", "))
            .accessibilityIdentifier("today.openpart")
    }

    private func name(_ item: BoldPulse.Item, width: CGFloat) -> some View {
        Text(item.part.title).font(.system(size: nameText, weight: item.isNewest ? .semibold : .regular))
            .foregroundStyle(item.isNewest ? Praxis.ink : Praxis.mute)
            .lineLimit(1).minimumScaleFactor(0.7)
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
    let digits: CGFloat
    let hasNames: Bool
    let label: CGFloat
    var progress: CGFloat = 1

    var body: some View {
        let shown = mean.shown(target)
        surface
            .frame(width: width, height: length)
            .clipShape(Capsule())
            .overlay { Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1.5) }
            .mask(alignment: .top) { Capsule().frame(width: width, height: max(length * progress, 1)) }
            .shadow(color: BoldSky.shadow, radius: 18, x: width * 0.16, y: width * 0.2)
            .overlay {
                VStack(spacing: 0) {
                    InkNumber("\(shown.systolic)", size: digits, color: BoldSky.onBody)
                    if hasNames { word(T("value.top")).padding(.top, 3) }
                    Spacer(minLength: 2)
                    word("mmHg")
                    Spacer(minLength: 2)
                    if hasNames { word(T("value.bottom")).padding(.bottom, 3) }
                    InkNumber("\(shown.diastolic)", size: digits, color: BoldSky.onBody)
                }
                .padding(.vertical, BoldPulse.inset(width, body: length) + air)
                .opacity(progress < 1 ? Double(max(progress * 2 - 1, 0)) : 1)
            }
    }

    /// Bleibt Platz, rücken die Zahlen aus den runden Enden zur Mitte.
    private var air: CGFloat {
        let line = Praxis.lineHeight(label)
        let used = 1.42 * digits + (hasNames ? 3 : 1) * line + 14
        return min(max((length - used - 2 * BoldPulse.inset(width, body: length)) / 4, 0), width * 0.16)
    }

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
