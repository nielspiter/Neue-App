import SwiftUI
import PhotoCore

extension HairMath.Verdict {
    var title: String {
        switch self {
        case .first: return T("verdict.first")
        case .unchanged: return T("verdict.unchanged")
        case .pending: return T("verdict.pending")
        case .denser: return T("verdict.denser")
        case .thinner: return T("verdict.thinner")
        case .notComparable: return T("verdict.notComparable")
        }
    }

    /// Kurzes Wort für Listen.
    var short: String {
        switch self {
        case .first: return T("verdict.first.short")
        case .unchanged: return T("trend.stable")
        case .pending: return T("trend.pending")
        case .denser: return T("trend.up")
        case .thinner: return T("trend.down")
        case .notComparable: return T("trend.notComparable")
        }
    }
}

extension HairMath.Change {
    /// Das Urteil in einem Satz, mit dem Bereich, den es betrifft.
    var title: String {
        guard let zone else { return verdict == .thinner && isStrong ? T("verdict.thinner.strong") : verdict.title }
        switch verdict {
        case .denser: return T("verdict.zone.denser", zone.title)
        case .thinner: return T(isStrong ? "verdict.zone.thinner.strong" : "verdict.zone.thinner", zone.title)
        default: return verdict.title
        }
    }
}

extension HairMath.Change {
    /// Hat sich dieser Bereich verändert (lichter oder dichter)?
    func hasChanged(_ zone: HairZone) -> Bool {
        guard let trend = trends[zone] else { return false }
        return trend == .up || trend == .down
    }
}

/// Worte zu Bereichen, Stufen und Wochen, überall gleich.
enum HairWords {
    /// „Ansatz: licht, Oberkopf: mittel, Wirbel: nicht im Bild“
    static func summary(_ levels: [HairZone: DensityLevel]) -> String {
        HairZone.allCases
            .map { "\($0.title): \(levels[$0]?.title ?? T("zone.notVisible"))" }
            .joined(separator: ", ")
    }

    /// Dritte Zeile unter einem Bereich: frühere Stufe, Richtung oder „wie zuletzt“. `nil` ohne Vergleich.
    static func note(old: DensityLevel?, new: DensityLevel?, trend: HairMath.Trend?, strong: Bool = false) -> String? {
        guard let trend, let old, let new else { return nil }
        return old == new || trend == .unsure ? change(old: old, new: new, trend: trend, strong: strong) : T("zone.before", old.title)
    }

    /// Nur die Richtung: „etwas dichter“, „etwas lichter“ (ab drei Punkten „deutlich lichter“) oder „wie zuletzt“. `nil` ohne Vergleich.
    static func change(old: DensityLevel?, new: DensityLevel?, trend: HairMath.Trend?, strong: Bool = false) -> String? {
        guard let trend, old != nil, new != nil else { return nil }
        switch trend {
        case .up: return T("zone.denser")
        case .down: return T(strong ? "zone.thinner.strong" : "zone.thinner")
        case .stable: return T("zone.same")
        case .unsure: return T("zone.unsure")
        }
    }

    /// Wie `change`, aber für zwei frei gewählte Checks: „wie zuletzt“ wäre dort falsch, wenn das ältere nicht das letzte Foto ist.
    static func pairChange(old: DensityLevel?, new: DensityLevel?, trend: HairMath.Trend?, strong: Bool = false) -> String? {
        guard let text = change(old: old, new: new, trend: trend, strong: strong) else { return nil }
        return trend == .stable ? T("zone.unchanged") : text
    }

    /// Lichter oder dichter; „wie zuletzt“ und „nicht sicher“ sind keine Veränderung.
    static func isMove(_ trend: HairMath.Trend?) -> Bool { trend == .up || trend == .down }

    /// Trennt den ersten Satz ab. Beide Teile zusammen sind immer der ganze Text; ohne klares Satzende bleibt er in einem Stück.
    static func split(_ text: String) -> (lead: String, rest: String) {
        let short: Set<String> = ["bzw", "evtl", "ggf", "usw", "etc", "inkl", "max", "min", "Std", "tzw", "bijv", "por", "env"]
        var index = text.startIndex
        while index < text.endIndex {
            let next = text.index(after: index)
            if ".!?".contains(text[index]), next < text.endIndex, text[next] == " " {
                let start = text.index(after: next)
                let last: Substring = text[text.startIndex..<index].split(separator: " ").last ?? ""
                let word: String = String(last).filter { $0.isLetter }
                // „z. B.“, „1. Dezember“ und Abkürzungen sind kein Satzende; nach „?“ schon.
                let ends = text[index] != "." || (word.count >= 3 && !short.contains(word))
                if ends, start < text.endIndex, text[start].isUppercase {
                    return (String(text[..<next]), String(text[start...]))
                }
            }
            index = next
        }
        return (text, "")
    }

    /// Vor dem ersten Check: was gratis ist und dass erst der vierte Check einen sicheren Vergleich erlaubt.
    static func startOffer(free: Int) -> String { T("reveal.price", free) + " " + T("paywall.honest") }

    /// Zahlen bis zwölf als Wort, wie im Satz. Polnisch behält Ziffern, dort hängt die Form am Fall.
    /// - Parameter feminine: Portugiesisch unterscheidet „dois“ und „duas“.
    static func number(_ value: Int, feminine: Bool = false, language: String = AppLang.current) -> String {
        guard (2...12).contains(value), language != "pl" else { return "\(value)" }
        if language == "pt", value == 2, feminine { return "duas" }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: language)
        formatter.numberStyle = .spellOut
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    /// „Dieselbe Stelle, vier Wochen auseinander.“
    static func apart(_ start: Date, _ end: Date) -> String {
        let weeks = HairMath.weeksBetween(start, end)
        if weeks < 1 { return T("result.apart.days") }
        return weeks == 1 ? T("result.apart.week") : T("result.apart", number(weeks, feminine: true))
    }

    /// Titel im Vergleich: „Kein Unterschied in acht Wochen“, bei einer Veränderung das Urteil mit Bereich.
    static func overall(_ change: HairMath.Change, from start: Date, to end: Date) -> String {
        guard change.verdict == .unchanged else { return change.title }
        let weeks = HairMath.weeksBetween(start, end)
        if weeks < 1 { return change.title }
        return weeks == 1 ? T("timeline.title.week") : T("timeline.title", number(weeks, feminine: true))
    }
}

extension DensityLevel {
    /// Gefüllte Felder der dreistufigen Skala: licht 1, mittel 2, dicht 3. „Sehr licht“ liegt darunter und füllt keines.
    var filledSteps: Int { rawValue - 1 }

    /// Stufe für sich allein: „mittel“ sagt ohne Zusatz nicht, was gemeint ist. „Licht“ und „dicht“ schon.
    var label: String { self == .medium ? T("level.medium.label") : title }
}

/// Der Maßstab zu „licht“, „mittel“ und „dicht“: drei Felder. Das Wort steht immer daneben, für VoiceOver genügt es.
struct LevelBar: View {
    let level: DensityLevel

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...3, id: \.self) { step in
                Rectangle().fill(step <= level.filledSteps ? Ink.text : Ink.line)
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}

/// Ein Satz dazu, was „Dichte: mittel“ heißt: nur, was auf dem Foto zu sehen ist.
struct MediumNote: View {
    var body: some View {
        Text(T("level.medium.note")).font(.footnote).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Bereich links, rechts Skala und Stufe.
struct LevelRow: View {
    let title: String
    let level: DensityLevel?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                name.lineLimit(1)
                Spacer(minLength: 8)
                scale
            }
            VStack(alignment: .leading, spacing: 4) {
                name
                scale
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.body)
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(title).fontWeight(.semibold).foregroundStyle(Ink.text) }

    @ViewBuilder private var scale: some View {
        if let level {
            HStack(spacing: 10) {
                LevelBar(level: level).frame(width: 60)
                Text(level.label).foregroundStyle(Ink.text).lineLimit(1)
            }
        }
    }
}

/// Eine Woche als sieben Streifen: so viele Felder wie geplante Male, gefüllt ist, was gemacht wurde.
struct WeekStrips: View {
    let planned: Int
    let done: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<7, id: \.self) { index in
                Rectangle().fill(index < done ? Ink.text : index < planned ? Ink.line : Color.clear)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Ruhiger Zusatz unter dem Urteil: warum es noch keines gibt, was seit dem Startbild gilt, und der Rat zur Behandlung.
struct StoryNotes: View {
    let story: HairMath.Story
    /// Warum die Aufnahme nichts bestätigen kann.
    let weakReason: String?
    let showsTreatment: Bool
    /// Die Seite nennt die Praxis nur hier (`namesPracticeOnce`).
    var isOnlyPlace = false

    /// Das Startbild weicht von den Checks danach ab, und ein Urteil dazu gibt es nicht.
    private static func showsApart(_ story: HairMath.Story) -> Bool {
        story.isStartApart && [.pending, .unchanged].contains(story.verdict)
    }

    /// Der eine Satz zur Hautarztpraxis: Ist weniger Haar bestätigt, steht er immer da; nach einem Sprung spricht er auch von plötzlichem Ausfall.
    static func advice(_ story: HairMath.Story) -> String? {
        if story.isThinner || story.verdict == .thinner { return T("thinner.care") }
        if showsApart(story) { return T("apart.care") }
        return HairMath.showsSlowNote(story) ? T("slow.note") : nil
    }

    /// Bekommt der Rat einen fetten ersten Satz? Nicht der ruhige Satz zum langsamen Rückgang.
    static func isUrgent(_ line: String, _ story: HairMath.Story) -> Bool { line == advice(story) && line != T("slow.note") }

    /// Ohne jede Abweichung darf der Satz zum langsamen Rückgang als kurze Zeile dastehen, einen Tipp vom ganzen Satz entfernt.
    /// Bei „noch nicht sicher“, einem Neubeginn oder weniger Haar steht er immer ganz da.
    static func shortensSlow(_ story: HairMath.Story) -> Bool {
        story.verdict == .unchanged && !story.isInterrupted && story.origin == nil && advice(story) == T("slow.note")
    }

    /// „Heute“ nennt die Hautarztpraxis ohne jede Abweichung nur einmal: Der Satz zum langsamen Rückgang nennt dann in großer Schrift
    /// auch alle Anlässe aus dem Pflichthinweis, und dieser sagt nur noch, was die App nicht ist.
    static func namesPracticeOnce(_ story: HairMath.Story?, counts: Bool) -> Bool {
        guard let story, counts else { return false }
        return shortensSlow(story)
    }

    /// Steht „lichter“ schon in der Überschrift, wird der Rat zur Hautarztpraxis zum eigenen Block in zwei Rängen (`AdviceBlock`). Sie nennt auch alle
    /// Anlässe aus dem Pflichthinweis, deshalb folgt dann dessen kurze Fassung. Sonst bleibt der ganze Absatz.
    static func isPracticeRow(_ line: String, _ story: HairMath.Story?) -> Bool {
        story?.verdict == .thinner && line == T("thinner.care")
    }

    static func disclaimer(once: Bool) -> String { T(once ? "disclaimer.once" : "disclaimer") }

    /// Der zweite Satz des Pflichthinweises: wann in eine Hautarztpraxis. Mit `disclaimer.once` zusammen ist es der ganze Hinweis;
    /// `nil` = nicht zu trennen, dann bleibt er in einem Stück.
    static var practiceSentence: String? {
        let whole: String = T("disclaimer"), first: String = T("disclaimer.once")
        guard whole.hasPrefix(first) else { return nil }
        let rest: String = whole.dropFirst(first.count).trimmingCharacters(in: .whitespaces)
        return rest.isEmpty ? nil : rest
    }

    /// Unter der Überschrift im Vergleich, mit denselben Worten wie im Ergebnis.
    static func overview(_ story: HairMath.Story) -> [String] {
        var lines: [String] = []
        if story.isInterrupted { lines.append(T("interrupted.d")) }
        if story.verdict == .pending { lines.append(T("verdict.pending.d")) }
        if showsApart(story) { lines += [T("start.apart"), T("start.apart.fix")] }
        if let text = story.originText { lines.append(text) }
        if let advice = advice(story) { lines.append(advice) }
        return lines
    }

    /// Urteil für den geteilten Text: mit den Stufen und demselben Satz zur Hautarztpraxis wie in der App.
    static func shared(_ story: HairMath.Story) -> [String] {
        [story.title + ". " + HairWords.summary(story.levels)] + [advice(story)].compactMap { $0 }
    }

    /// Unter zwei frei gewählten Checks: was „nicht sicher“ heißt und wann eine Hautarztpraxis hilft.
    /// - Parameter isApart: Das ältere ist ein Startbild, das von allen späteren Checks abweicht.
    static func pair(_ trend: HairMath.Trend?, appointments: Int, isApart: Bool = false) -> [String] {
        switch trend {
        case .down: return [T("thinner.care")]
        case .unsure: return [T("verdict.pending.d"), T(isApart ? "apart.care" : "slow.note")]
        case .stable: return HairMath.showsSlowNote(.unchanged, appointments: appointments) ? [T("slow.note")] : []
        case .up, nil: return []
        }
    }

    static func lines(_ story: HairMath.Story, weakReason: String?, showsTreatment: Bool) -> [String] {
        var lines: [String] = []
        if let weakReason, story.verdict == .pending || (story.isInterrupted && story.unsureInRow > 0) { lines.append(weakReason) }
        if story.unsureInRow >= 2 { lines.append(T("weak.again")) }
        let isApart = showsApart(story)
        if isApart { lines += [T("start.apart"), T("start.apart.fix")] }
        if let text = story.originText { lines.append(text) }
        // Steht das Startbild allein da, sagt „auch seit dem Startbild kein Unterschied“ das Falsche.
        if story.verdict == .unchanged, story.appointments >= HairMath.firstVerdict, !isApart, !story.isThinner, let start = story.startCheck {
            lines.append(T(start.startsNew ? "result.sinceNewStart" : "result.sinceStart", start.date.dayMonth))
        }
        // Liegt es am Startbild oder steht der Rat zur Aufnahme schon da, hilft dieser Tipp nicht.
        if story.verdict == .pending, story.unsureInRow < 2, !isApart { lines.append(T("pending.tip")) }
        if let advice = advice(story) { lines.append(advice) }
        if showsTreatment { lines.append(T("treat.keep")) }
        return lines
    }

    var body: some View {
        let lines = Self.lines(story, weakReason: weakReason, showsTreatment: showsTreatment)
        VStack(alignment: .leading, spacing: 10) {
            ForEach(lines, id: \.self) { line in
                AdviceText(text: isOnlyPlace && line == T("slow.note") ? T("slow.once") : line, isAdvice: Self.isUrgent(line, story))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, lines.isEmpty ? 0 : 12)
    }
}

/// Ein Absatz. Beim ärztlichen Rat ist der erste Satz (was los ist) fett, darunter steht, was zu tun ist: jedes Wort bleibt da.
struct AdviceText: View {
    let text: String
    var isAdvice = true

    var body: some View {
        let parts: (lead: String, rest: String) = isAdvice ? HairWords.split(text) : (lead: text, rest: "")
        VStack(alignment: .leading, spacing: 4) {
            Text(parts.lead).font(parts.rest.isEmpty ? .body : .body.weight(.semibold))
            if !parts.rest.isEmpty { Text(parts.rest).font(.body) }
        }
        .foregroundStyle(Ink.text)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// „Wie kommt es dir selbst vor?“ Passt die Antwort nicht zum Urteil, stehen beide nebeneinander, mit Grund und Rat zum neuen Foto.
struct FeelingSection: View {
    let story: HairMath.Story
    @Binding var feeling: String
    /// Der Schalter für starken Ausfall ist an: Dann ist die Frage schon beantwortet.
    let hasLoss: Bool
    /// Auf „Heute“ wird nicht gefragt, dort steht nur der Hinweis.
    var asks = true
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nur wenn wirklich zwei Aufnahmen verglichen werden.
    static func applies(_ story: HairMath.Story) -> Bool {
        story.previousDate != nil && story.verdict != .first && story.verdict != .notComparable
    }

    /// Die Angabe, die dem Urteil widerspricht; `nil` = kein Hinweis.
    static func conflict(_ story: HairMath.Story, feeling: String, hasLoss: Bool) -> HairFeeling? {
        guard applies(story), let stated = HairFeeling.stated(feeling, hasLoss: hasLoss),
              stated.differs(from: story.verdict, isThinner: story.isThinner) else { return nil }
        return stated
    }

    private var row: AnyLayout {
        typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
    }

    var body: some View {
        let stated = Self.conflict(story, feeling: feeling, hasLoss: hasLoss)
        if Self.applies(story), (asks && !hasLoss) || stated != nil {
            VStack(alignment: .leading, spacing: 14) {
                if asks, !hasLoss { question }
                if let stated { note(stated) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 20)
        }
    }

    private var question: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("feel.q")).font(.body).foregroundStyle(Ink.text)
            row {
                ForEach(HairFeeling.allCases, id: \.self) { choice($0) }
            }
        }
    }

    private func choice(_ value: HairFeeling) -> some View {
        let isOn = feeling == value.rawValue
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        return Button {
            feeling = isOn ? "" : value.rawValue
        } label: {
            Text(value.title).font(.body.weight(.medium))
                .foregroundStyle(isOn ? Ink.onButton : Ink.text)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Ink.button : Color.clear, in: shape)
                .overlay { shape.strokeBorder(Ink.line, lineWidth: 1) }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("feel.\(value.rawValue)")
    }

    private func note(_ stated: HairFeeling) -> some View {
        let own: String = hasLoss ? T("symptom.loss") : stated.title
        let needsDoctor = stated == .thinner && !hasLoss && StoryNotes.advice(story) == nil
        return VStack(alignment: .leading, spacing: 8) {
            Hairline()
            Text(T("feel.differs")).sectionTitle()
            row {
                side(T("feel.you"), own)
                side(T("feel.photos"), story.title)
            }
            Text(T(stated == .thinner ? "feel.why.thinner" : "feel.why.other")).font(.body).foregroundStyle(Ink.text)
            Text(T("feel.next")).font(.body).foregroundStyle(Ink.text)
            if needsDoctor { Text(T("feel.doctor")).font(.body).foregroundStyle(Ink.text) }
        }
        .accessibilityIdentifier("feel.note")
    }

    private func side(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.subheadline).foregroundStyle(Ink.muted)
            Text(value).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Hinweis auf die Hautarztpraxis (plötzlicher oder fleckiger Ausfall, Rötung).
struct DoctorNote: View {
    let text: String
    var title = T("doctor.title")

    init(text: String) { self.text = text }

    init(hint: DoctorHint) {
        text = hint.text
        title = hint.title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Ink.text).frame(height: 2)
            Text(title).sectionTitle().padding(.top, 14)
            // Höchstens drei kurze Absätze: was los ist, was zu tun ist, was die App nicht kann.
            AdviceText(text: text).padding(.top, 6)
            Text(T("doctor.foot")).font(.subheadline).foregroundStyle(Ink.muted).padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Entpackte Fotos im Arbeitsspeicher, damit Naht und Streifen nicht bei jedem Neuzeichnen neu laden.
enum PhotoCache {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        // Höchstens etwa 160 MB; iOS räumt bei Platzmangel selbst auf.
        cache.totalCostLimit = 160_000_000
        return cache
    }()

    static func image(_ key: String, maxSide: CGFloat = 1280, load: () -> Data?) -> UIImage? {
        let name = key as NSString
        if let hit = cache.object(forKey: name) { return hit }
        guard let data = load(), let image = ImagePrep.downsampled(data: data, maxSide: maxSide) else { return nil }
        let cost = image.size.width * image.scale * image.size.height * image.scale * 4
        cache.setObject(image, forKey: name, cost: Int(cost))
        return image
    }

    static func removeAll() { cache.removeAllObjects() }
}

extension HairCheck {
    /// Foto einer Zone, fertig entpackt. Der Schlüssel ändert sich, wenn ein Foto gelöscht wird.
    func zoneImage(_ zone: HairZone) -> UIImage? {
        let bytes = zone == .hairline ? photo?.count ?? 0 : extraPhotos?.count ?? 0
        guard bytes > 0 else { return nil }
        return PhotoCache.image("\(id.uuidString).\(zone.rawValue).\(bytes)") { zonePhoto(zone) }
    }
}

/// Foto einer Zone, füllt den angebotenen Platz; ohne Foto eine ruhige Fläche mit dem Zeichen der App.
struct ZonePhoto: View {
    let image: UIImage?

    var body: some View {
        Color.clear
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    ZStack {
                        Ink.slot
                        HairMark().stroke(Ink.muted, style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                            .frame(width: 22, height: 18)
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Pflegeschritt: links abhaken, rechts antippen für den Grund.
struct CareRow: View {
    let item: CareItem
    let doneThisWeek: Int
    let doneToday: Bool
    let isOpen: Bool
    var line = true
    let onToggle: () -> Void
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if line { Hairline() }
            HStack(alignment: .top, spacing: isLarge ? 12 : 0) {
                Button(action: onToggle) { check }
                    .buttonStyle(.plain)
                    .accessibilityLabel(doneToday ? T("care.undo.a11y", item.shownTitle) : T("care.do.a11y", item.shownTitle))

                Button(action: onOpen) {
                    VStack(alignment: .leading, spacing: 4) {
                        if let week {
                            ViewThatFits(in: .horizontal) {
                                HStack(alignment: .firstTextBaseline, spacing: 12) {
                                    title.lineLimit(1)
                                    Spacer(minLength: 4)
                                    Text(week).font(.subheadline).foregroundStyle(Ink.muted).lineLimit(1)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    title
                                    Text(week).font(.subheadline).foregroundStyle(Ink.muted)
                                }
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        } else {
                            title
                        }
                        if isOpen {
                            Text(item.shownDetail).font(.subheadline).foregroundStyle(Ink.muted)
                            if item.fromCheck {
                                Text(T("care.fromCheck")).font(.subheadline).foregroundStyle(Ink.muted)
                            }
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("care.open.hint"))
            }
        }
    }

    private var title: some View {
        Text(item.shownTitle).font(.body).foregroundStyle(doneToday ? Ink.muted : Ink.text)
    }

    private var week: String? {
        item.isDaily ? nil : T("care.week", min(doneThisWeek, item.timesPerWeek), item.timesPerWeek)
    }

    private var check: some View {
        let side: CGFloat = isLarge ? 40 : 28
        return ZStack {
            Circle().strokeBorder(Ink.quiet, lineWidth: 1.8).opacity(doneToday ? 0 : 1)
            Circle().fill(Ink.button).opacity(doneToday ? 1 : 0)
            Image(systemName: "checkmark").font(.system(size: side * 0.46, weight: .bold)).foregroundStyle(Ink.onButton)
                .opacity(doneToday ? 1 : 0)
        }
        .frame(width: side, height: side)
        .frame(width: 44, height: isLarge ? 72 : 50, alignment: .leading)
        .contentShape(Rectangle())
    }
}

extension HairPlan {
    /// In welcher Zeit ein Check zu einem Termin zählt: ab einer Woche vorher bis eine Woche vor dem nächsten Termin.
    static func window(of index: Int, in dates: [Date], calendar: Calendar = TextLanguage.calendar) -> (start: Date, end: Date) {
        func weekBefore(_ date: Date) -> Date { calendar.date(byAdding: .day, value: -7, to: date) ?? date }
        return (weekBefore(dates[index]), index + 1 < dates.count ? weekBefore(dates[index + 1]) : Date.distantFuture)
    }
}
