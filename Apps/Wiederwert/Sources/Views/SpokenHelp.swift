import SwiftUI
import PhotoCore

/// WW-0104 (Messlatte A19, Nr. 40): Was Sehende sehen, hört auch VoiceOver. Nur in der neuen Oberfläche; ohne Schalter
/// bleibt alles wie bisher.
enum Announce {
    /// Ob gerade angesagt wird (reine Regel für Tests).
    static func speaks(surfaceOn: Bool = NewSurface.isOn, text: String) -> Bool {
        surfaceOn && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Kurze Ansage für VoiceOver (kopiert, übernommen, Hinweis, Fortschritt). Ohne VoiceOver passiert nichts.
    static func say(_ text: String) {
        guard speaks(text: text) else { return }
        AccessibilityNotification.Announcement(text).post()
    }

    /// WW-0123: Pause, bevor nach einem Bildschirmwechsel angesagt wird (VoiceOver liest sonst zuerst den neuen Titel).
    static let transitionDelay: TimeInterval = 0.8

    /// Ansage nach einem Bildschirmwechsel.
    static func sayAfterTransition(_ text: String) {
        guard speaks(text: text) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + transitionDelay) { say(text) }
    }

    /// „Beschreibung kopiert“.
    static func copiedText(field: String) -> String { T("a11y.copied", field) }

    /// Hinweis-Karte: Titel und Satz in einer Ansage.
    static func noticeText(_ notice: QuietNotice) -> String {
        [notice.title, notice.body].filter { !$0.isEmpty }.joined(separator: ". ")
    }

    /// Einnahmen-Kurve als Satz: von wann bis wann, wie viele Verkäufe, Summe.
    static func curveSummary(_ points: [EarningPoint]) -> String {
        guard let first = points.first, let last = points.last else { return "" }
        let style = Date.FormatStyle.dateTime.day().month(.wide).year()
        return T("a11y.curve.summary", first.date.formatted(style), last.date.formatted(style), points.count, Money.format(last.total))
    }
}

/// Symbol-Knopf mit Wort (Leitfaden „kein Symbol ohne Wort“), in der neuen Oberfläche.
private struct WordedSymbol: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.labelStyle(.titleAndIcon)
        } else {
            content
        }
    }
}

/// Abschnittstitel als Überschrift für den VoiceOver-Rotor, in der neuen Oberfläche.
private struct SectionHeader: ViewModifier {
    func body(content: Content) -> some View {
        content.accessibilityAddTraits(NewSurface.isOn ? .isHeader : [])
    }
}

extension View {
    /// WW-0104: Symbol mit Wort.
    func wordedSymbol() -> some View { modifier(WordedSymbol()) }

    /// WW-0104: Abschnittstitel als Überschrift.
    func sectionHeader() -> some View { modifier(SectionHeader()) }
}
