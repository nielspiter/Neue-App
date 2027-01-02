import CoreGraphics
import Foundation
import PhotoCore
import SwiftUI

// Die Montage der neuen Gestaltung (`LookVariant.bold`): welche zwei Fotos übereinander liegen, ob sie sich berühren und wie hoch
// sie sind. Ohne Oberfläche, in `MontageTests` geprüft. Die Fotos werden nur zugeschnitten, nie verändert.

/// Zwei Fotos derselben Stelle: oben das ältere, darunter das neueste.
struct PhotoPair {
    /// `nil` = es gibt kein älteres Foto, das zählt.
    var before: HairCheck?
    /// `nil` = von diesem Bereich gibt es noch gar kein Foto.
    var after: HairCheck?

    var isComplete: Bool { before != nil && after != nil }
}

extension HairMath {
    /// Das Paar zum Urteil. Zählt der neueste Check nicht mit, steht er trotzdem unten, mit Lücke davor (`hasGap`).
    /// - Parameter has: Gibt es von diesem Check ein Foto des gewählten Bereichs?
    static func photoPair(_ checks: [HairCheck], story: Story?, has: (HairCheck) -> Bool) -> PhotoPair {
        guard let latest = lastCheck(checks) else { return PhotoPair() }
        let trend: [HairCheck] = checks.filter(\.countsForTrend).sorted { $0.date < $1.date }
        let shown: HairCheck? = has(latest) ? latest : trend.last(where: has)
        guard let after = shown else { return PhotoPair() }
        let earlier: [HairCheck] = trend.filter { $0 !== after && $0.date < after.date }
        // Erst die Reihenfolge, dann das erste mit Foto: So wird nur geladen, was auch zu sehen ist.
        let wanted: [HairCheck] = candidates(earlier, after: after, story: after === latest ? story : nil, checks: checks)
        return PhotoPair(before: wanted.first(where: has), after: after)
    }

    /// Welches ältere Foto am besten passt, das passendste zuerst.
    /// - Parameter story: Urteil zu `after`; `nil` = dort liegt nicht der neueste Check.
    private static func candidates(_ earlier: [HairCheck], after: HairCheck, story: Story?, checks: [HairCheck]) -> [HairCheck] {
        // Beginnt der Vergleich immer wieder neu, bleibt das allererste Startbild oben.
        if isInterrupted(checks) { return earlier }
        let nearestFirst: [HairCheck] = Array(earlier.reversed())
        guard let story, after.countsForTrend else { return nearestFirst }
        let isMove = story.verdict == .thinner || story.verdict == .denser
        // Eine Gegenprobe nach wenigen Tagen gehört neben das Foto, das sie prüft.
        if !isMove, isTooSoon(last: earlier.last?.date, now: after.date) { return nearestFirst }
        // Das Urteil gilt seit dem Startbild, also liegt es oben.
        let reference: HairCheck? = isMove ? story.previousCheck : story.startCheck
        let first: [HairCheck] = earlier.filter { $0 === reference }
        let sameSeries: [HairCheck] = earlier.filter { !crossesNewStart($0, after, in: checks) }
        return first + sameSeries + nearestFirst
    }

    /// Zwei Fotos stoßen nur aneinander, wenn beide zählen und dazwischen kein neues Startbild liegt. Sonst bleibt eine Lücke.
    static func hasGap(_ before: HairCheck, _ after: HairCheck, in checks: [HairCheck]) -> Bool {
        !before.countsForTrend || !after.countsForTrend || crossesNewStart(before, after, in: checks)
    }

    /// So ist kein Vergleich möglich: Dann hilft nur ein neues Foto, nicht „Fotos vergleichen“.
    static func needsNewPhoto(_ story: Story?, counts: Bool) -> Bool { !counts || story?.isInterrupted == true }
}

extension HairCheck {
    /// Warum das neueste Foto nicht mitzählt, als ganzer Satz mit den Gründen; `nil` = es zählt.
    var outReason: String? {
        guard let exclusion = trendExclusion else { return nil }
        guard let text = captureProblem?.captureText else { return exclusion + "." }
        return T("today.out", text)
    }

    /// Der Grund kurz unter der Überschrift: höchstens zwei Stichworte zur Aufnahme, sonst der Satz.
    var outShort: String? {
        guard let captureProblem else { return outReason }
        let named: [String] = CaptureIssue.allCases.filter { (captureProblem.captureIssues ?? []).contains($0.rawValue) }.map(\.title)
        return named.prefix(2).joined(separator: " · ")
    }

    /// Das Ergebnis, wenn allein die Aufnahme den Vergleich verhindert und feststeht, was daran stört.
    private var captureProblem: HairAnalysis? {
        guard !isImported, !isCorrected, role != Role.noStart.rawValue, let analysis, analysis.isUsable, analysis.hasZones,
              analysis.isIncomparable, !analysis.captureText.isEmpty else { return nil }
        return analysis
    }
}

/// Texte, wenn das neueste Foto nicht zählt: was sofort dasteht und was hinter „Mehr“ steht.
struct OutWords: Equatable {
    var lines: [String] = []
    var more: [String] = []

    /// - Parameters:
    ///   - stand: Urteil des letzten Checks, der zählt; `nil` = es gibt keinen.
    ///   - again: Schon mehrmals war die Aufnahme zu unsicher.
    @MainActor static func make(_ check: HairCheck, stand: HairMath.Story?, date: Date?, again: Bool) -> OutWords {
        var words = OutWords()
        // Nur wenn oben die Stichworte stehen, fehlt dort der ganze Satz.
        if let reason = check.outReason, reason != check.outShort { words.more.append(reason) }
        if let stand, let date {
            words.lines.append(T("today.stand", date.dayMonth, stand.title))
            words.more.append(T("today.out.d"))
            if let origin = stand.originText { words.lines.append(origin) }
            // „Lichter“ und jede Abweichung behalten ihren Rat zur Hautarztpraxis offen auf der Seite.
            if let advice = StoryNotes.advice(stand) {
                if StoryNotes.shortensSlow(stand) { words.more.append(advice) } else { words.lines.append(advice) }
            }
        } else {
            words.lines.append(T("today.out.d"))
        }
        if again { words.more.append(T("weak.again")) }
        return words
    }
}

/// Texte, wenn die Aufnahme schon mehrmals zu unsicher war: EIN Rat zum nächsten Foto, darunter immer sichtbar der Schutz.
struct UnsureWords: Equatable {
    /// Was das nächste Foto besser macht.
    let tip: String
    /// Steht immer offen da: wann in eine Hautarztpraxis und, wenn es zutreffen kann, dass keine Behandlung wegen der Fotos endet.
    let protection: [String]
    /// Steht hinter „Mehr“, jeder Satz im vollen Wortlaut.
    let more: [String]

    /// „Noch nicht sicher“, und schon mehrmals lag es an der Aufnahme: Dann hilft nur ein neues Foto.
    static func applies(_ story: HairMath.Story) -> Bool {
        story.verdict == .pending && story.unsureInRow >= 2 && !story.isInterrupted
    }

    /// - Parameters:
    ///   - notes: Alle Sätze zum Urteil (`StoryNotes.lines`).
    ///   - others: Was sonst dastünde.
    /// - Returns: `nil` = es gilt mehr als der ruhige Satz zum langsamen Rückgang (weniger Haar, abweichendes Startbild): Dann bleibt alles offen.
    @MainActor static func make(_ story: HairMath.Story, notes: [String], others: [String]) -> UnsureWords? {
        guard applies(story), story.origin == nil, StoryNotes.advice(story) == T("slow.note") else { return nil }
        var protection: [String] = [T("weak.care")]
        if notes.contains(T("treat.keep")) { protection.append(T("advice.treat") + ".") }
        return UnsureWords(tip: T("weak.tip"), protection: protection, more: others + notes)
    }
}

/// Regeln für das nächste Foto, dieselben Worte wie vor der Kamera (`guide.rule.…`).
enum PhotoRule: String, CaseIterable, Identifiable {
    case light, distance, dry, part

    var id: String { rawValue }
    var title: String { T("guide.rule.\(rawValue)") }

    var symbol: String {
        switch self {
        case .light: return "sun.max"
        case .distance: return "iphone"
        case .dry: return "drop"
        case .part: return "comb"
        }
    }

    private static func fixing(_ issue: CaptureIssue) -> PhotoRule {
        switch issue {
        case .unevenLight, .harshLight, .dark, .blurry: return .light
        case .angle, .distance: return .distance
        case .wet, .styled: return .dry
        case .covered: return .part
        }
    }

    /// Nur, was diesmal gestört hat. Ist nichts Bestimmtes genannt, stehen alle vier da.
    static func needed(issues: [String], correction: String = "") -> [PhotoRule] {
        var rules: [PhotoRule] = CaptureIssue.allCases.filter { issues.contains($0.rawValue) }.map(fixing)
        switch CheckCorrection(rawValue: correction) {
        case .wet: rules = [.dry]
        case .light: rules = [.light]
        case .angle: rules = [.distance]
        case .cut, .zone: rules = []
        case nil: break
        }
        return rules.isEmpty ? allCases : allCases.filter(rules.contains)
    }
}

/// Ein ärztlicher Rat: was zu tun ist, darunter wann oder wie.
struct AdvicePoint: Equatable, Identifiable {
    let title: String
    let detail: String
    var sign: Montage.Sign = .practice

    var id: String { title }
    /// Beides als gewöhnlicher Text, wenn schon ein anderer Rat den Block anführt.
    var sentence: String { title + ". " + detail }
}

/// Teilt die Sätze einer Seite auf: was auf Praxis und Behandlung verweist, in einen Block, der Rest darunter. Kein Satz geht verloren.
struct MontageAdvice: Equatable {
    /// Der wichtigste Rat zuerst.
    var points: [AdvicePoint] = []
    var lines: [String] = []
    /// Ein Hinweis auf die Praxis führt den Block an: Er steht direkt unter den Bereichen.
    var isUrgent: Bool { points.first?.sign == .practice }

    @MainActor static func make(doctor: AdvicePoint?, lines: [String], story: HairMath.Story?) -> MontageAdvice {
        var result = MontageAdvice()
        if let doctor { result.points.append(doctor) }
        let practice: [String] = lines.filter { StoryNotes.isPracticeRow($0, story) }
        if !practice.isEmpty { result.points.append(AdvicePoint(title: T("advice.practice"), detail: T("advice.practice.d"))) }
        // Ohne Hinweis auf die Praxis bleibt der Satz zur Behandlung im Wortlaut bei den übrigen Sätzen.
        guard !result.points.isEmpty else { return MontageAdvice(lines: lines) }
        let keep: String = T("treat.keep")
        if lines.contains(keep) { result.points.append(AdvicePoint(title: T("advice.treat"), detail: T("advice.treat.d"), sign: .treatment)) }
        result.lines = lines.filter { $0 != keep && !practice.contains($0) }
        return result
    }
}

/// Maße und Worte der Montage.
enum Montage {
    /// Schmale Fuge in Seitenfarbe zwischen zwei Fotos, die sich vergleichen lassen.
    static let line: CGFloat = 4
    /// Lücke zwischen zwei Fotos, die sich nicht vergleichen lassen.
    static let gap: CGFloat = 16

    /// Ausschnitt beider Fotos. Hat sich der Ansatz verändert, liegt er etwas höher: Lichter wird zuerst das Haar über der Kante und an den
    /// Ecken, nicht die Stirn. Wo genau im Foto etwas anders ist, weiß die App nicht (nur den Bereich), deshalb gibt es keine Markierung.
    static func crop(_ zone: HairZone, story: HairMath.Story?) -> PhotoCrop {
        guard zone == .hairline, let trend = story?.change.trends[zone], trend == .down || trend == .up else { return zone.pair }
        return PhotoCrop(x: 0.5, y: 0.57, span: .width(1))
    }

    /// Die drei Sätze des ruhigen Hinweises.
    struct CalmWords: Equatable {
        /// Wie spät ein langsamer Rückgang zu sehen ist.
        let lead: String
        /// Wann in eine Hautarztpraxis; `nil` = steht noch im ersten Satz.
        let practice: String?
        /// Was die App nicht ist.
        let note: String
    }

    @MainActor static func calmWords() -> CalmWords {
        let parts = HairWords.split(T("slow.once.short"))
        return CalmWords(lead: parts.lead, practice: parts.rest.isEmpty ? nil : parts.rest, note: StoryNotes.disclaimer(once: true))
    }

    /// Der Pflichthinweis, in seine zwei Sätze geteilt. Lässt er sich nicht trennen, steht er ganz in `note`.
    /// - Parameter isWhole: Kein Rat darüber nennt die Praxis.
    @MainActor static func disclaimerWords(isWhole: Bool) -> (practice: String?, note: String) {
        guard isWhole else { return (practice: nil, note: StoryNotes.disclaimer(once: true)) }
        guard let practice = StoryNotes.practiceSentence else { return (practice: nil, note: StoryNotes.disclaimer(once: false)) }
        return (practice: practice, note: StoryNotes.disclaimer(once: true))
    }

    /// So viel höher ist das obere Foto: Es reicht bis unter die Uhr. Der Streifen zeigt nur etwas mehr vom selben Foto; der
    /// verglichene Ausschnitt darunter ist bei beiden gleich groß und gleich gelegen (`pairRect`).
    static func lead(clock: CGFloat) -> CGFloat { (max(clock, 0) * 0.6).rounded() }

    /// Lage des ganzen Fotos im verglichenen Ausschnitt. Darüber bleibt immer genug Foto für den Streifen hinter der Uhr, auch bei Querformat.
    /// - Parameter frame: der verglichene Ausschnitt, ohne den Streifen (`lead`).
    static func pairRect(image: CGSize, crop: PhotoCrop, in frame: CGSize, lead: CGFloat) -> CGRect {
        guard image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else { return .zero }
        let ratio: CGFloat = image.height / image.width
        let wanted: CGFloat
        switch crop.span {
        case .width(let part): wanted = frame.width / max(part, 0.05)
        case .height(let part): wanted = frame.height / max(part, 0.05) / ratio
        }
        let width: CGFloat = max(wanted, frame.width, (frame.height + lead) / ratio)
        let height: CGFloat = width * ratio
        let x: CGFloat = min(max(frame.width / 2 - crop.x * width, frame.width - width), 0)
        let y: CGFloat = min(max(frame.height / 2 - crop.y * height, frame.height - height), -lead)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    /// Höhe eines Fotos bei sehr großer Schrift. Steht ein Hinweis auf die Praxis an, rückt er mit niedrigeren Fotos nach oben.
    static func largePhoto(isUrgent: Bool) -> CGFloat { isUrgent ? 110 : 180 }

    /// „Neuer Check in … Tagen“ direkt über dem festen Knopf.
    static let nextLine: CGFloat = 28

    /// Steht die Zeile zum nächsten Check am Knopf? Auf dem kleinsten iPhone (SE) hat ein Hinweis auf die Praxis Vorrang: Dann folgt sie unter ihm.
    static func showsNextAtButton(screen: CGFloat, isUrgent: Bool) -> Bool { screen >= 700 || !isUrgent }

    /// Haben alle Bereiche dasselbe Ergebnis? Dann sagt es schon die Überschrift, und es steht nur noch klein darunter.
    static func isUniform(_ words: [String]) -> Bool { words.count > 1 && Set(words).count == 1 }

    /// Welches Wort unter den Namen der Bereiche steht. Sagt die Überschrift schon für alle drei dasselbe, steht keines da; weicht einer ab,
    /// trägt jeder sein Ergebnis, das unveränderte kurz („gleich“). VoiceOver nennt immer das ganze Ergebnis.
    static func shownWords(_ words: [HairZone: String], story: HairMath.Story) -> [HairZone: String] {
        if let only = words.values.first, isUniform(Array(words.values)), only == headlineWord(story) { return [:] }
        let calm: String = T("zone.unchanged")
        return words.mapValues { $0 == calm ? T("today.zone.same") : $0 }
    }

    /// Das Ergebnis je Bereich, das die Überschrift schon ausspricht.
    private static func headlineWord(_ story: HairMath.Story) -> String? {
        switch story.verdict {
        case .unchanged: return T("zone.unchanged")
        case .pending: return T("zone.unsure")
        case .first: return story.short
        case .notComparable: return T("trend.notComparable")
        case .thinner, .denser: return nil
        }
    }

    /// Höhe der zwei Fotos zusammen. Sie nehmen, was neben Urteil, Pflichthinweis und Rat im ersten Bild übrig bleibt (`PageStack`): Auf
    /// kleinen iPhones werden eher die Fotos flacher, als dass ein Schutzhinweis herausfällt.
    /// - Parameters:
    ///   - isPair: Es gibt zwei Fotos; sonst liegt unter dem einen gleich hoch der leere Rahmen. Dort steht weniger Text, die Fotos dürfen höher sein.
    ///   - between: Linie oder Lücke zwischen den Fotos.
    ///   - lead: Streifen hinter der Uhr, um den das obere Foto höher ist.
    static func flex(width: CGFloat, isPair: Bool, between: CGFloat, isLarge: Bool, lead: CGFloat = 0, isUrgent: Bool = false) -> PageFlex {
        if isLarge {
            let both: CGFloat = 2 * largePhoto(isUrgent: isUrgent) + between + lead
            return PageFlex(min: both, good: both, max: both)
        }
        let extra: CGFloat = between + lead
        // Im leeren Rahmen müssen zwei Zeilen Text Platz haben.
        let least: CGFloat = isPair ? 52 : 84
        let most: CGFloat = (width * (isPair ? 0.5 : 0.62)).rounded()
        return PageFlex(min: 2 * least + extra, good: 2 * 100 + extra, max: 2 * most + extra)
    }

    /// Kleines iPhone, auch ohne festen Knopf (SE: knapp 600): kleinere Sätze und Abstände, damit der nächste Schritt ohne Rollen zu sehen ist.
    static func isSmall(page: CGFloat) -> Bool { page < 620 }

    /// Größte Schrift für Rat und Hinweis: So passt „Hautarztpraxis“ auch auf ein schmales iPhone, ohne im Wort zu brechen.
    static let adviceLimit: DynamicTypeSize = .accessibility3

    /// Hält die letzten zwei Wörter zusammen, damit nie eines allein in der letzten Zeile steht. Nur, wenn beide zusammen kurz sind.
    static func keepingLastWords(_ text: String) -> String {
        guard let space = text.lastIndex(of: " ") else { return text }
        let before: Substring = text[..<space]
        let previous: Substring = before.split(separator: " ").last ?? before
        let length: Int = previous.count + text.distance(from: space, to: text.endIndex)
        guard length <= 24 else { return text }
        return String(before) + "\u{00A0}" + String(text[text.index(after: space)...])
    }

    /// Was hinter „Mehr“ steht: die vollen Sätze zu den Hinweisen, die oben kurz und immer sichtbar dastehen.
    @MainActor static func moreLines(_ lines: [String], unsure: UnsureWords?, isSlow: Bool) -> [String] {
        let start: [String] = isSlow ? [T("slow.once")] : []
        return start + lines + (unsure?.more ?? [])
    }

    /// Schriftgröße des Urteils. Das kurze „Kein Unterschied“ darf groß sein, „Ansatz deutlich lichter“ passt auch auf ein schmales iPhone in eine Zeile.
    static func titleSize(width: CGFloat, isShort: Bool = false) -> CGFloat {
        if isShort { return width < 380 ? 28 : 30 }
        if width < 380 { return 25 }
        return width < 410 ? 27 : 29
    }

    /// Tag eines Fotos. Liegt fast ein Jahr dazwischen, steht das Jahr dabei.
    static func day(_ date: Date, comparedTo other: Date) -> String {
        let isLong = abs(other.timeIntervalSince(date)) > 300 * 24 * 3600
        return isLong ? date.fullDay : date.dayMonth
    }

    /// Zweite Zeile des Urteils: „seit 3. November“ oder „als am 6. Oktober“. Nur, wenn genau dieser Vergleich gemeint ist.
    static func dateLine(_ story: HairMath.Story, before: HairCheck?, latest: HairCheck) -> String? {
        guard latest.countsForTrend, !story.isInterrupted, !story.startsNew else { return nil }
        switch story.verdict {
        case .thinner, .denser:
            return story.previousDate.map { T("today.than", day($0, comparedTo: latest.date)) }
        case .unchanged:
            guard let start = story.startCheck, start === before else { return nil }
            return T("today.since", day(start.date, comparedTo: latest.date))
        case .first, .pending, .notComparable:
            return nil
        }
    }

    /// Zeichen vor den Ratschlägen: zur Praxis, zur Behandlung.
    enum Sign: String, CaseIterable {
        case practice = "stethoscope"
        case treatment = "pills"
    }

    /// Das kurze Ergebnis eines Bereichs, jeder für sich bewertet. Die Dichte-Stufe steht in der Einzelansicht.
    static func word(_ zone: HairZone, story: HairMath.Story, hasPhoto: Bool) -> String {
        guard hasPhoto else { return T("result.missing") }
        switch story.change.trends[zone] {
        case .up: return T("zone.denser")
        case .down: return T(story.change.strong.contains(zone) ? "zone.thinner.strong" : "zone.thinner")
        case .stable: return T("zone.unchanged")
        case .unsure: return T("zone.unsure")
        case nil:
            if story.levels[zone] == nil { return T("zone.notVisible") }
            return story.verdict == .first && !story.isInterrupted ? story.short : T("trend.notComparable")
        }
    }
}
