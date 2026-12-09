import SwiftUI
import UIKit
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
        sentences([notice.title, notice.body])
    }

    /// WW-0170: Sätze zu einer Ansage verbinden, ohne doppelten Punkt („….. “) und ohne leere Teile.
    /// WW-0173: Frage- und Ausrufezeichen bleiben stehen (sie ändern, wie VoiceOver betont).
    static func sentences(_ parts: [String?]) -> String {
        let clean = parts.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        guard let last = clean.last else { return "" }
        let soft = CharacterSet(charactersIn: ".:;").union(.whitespacesAndNewlines)
        let joined = clean.dropLast().map { part -> String in
            // WW-0174: auch hinter schließenden Anführungszeichen („…?“) und bei Auslassungspunkten kein Punkt dazu.
            let core = part.trimmingCharacters(in: CharacterSet(charactersIn: "“”\"'»«"))
            if core.hasSuffix("?") || core.hasSuffix("!") || core.hasSuffix("…") { return part + " " }
            return part.trimmingCharacters(in: soft) + ". "
        }.joined()
        return joined + last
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

/// WW-0170 (A19, Bewertung 23:38 Nr. 6): Ansage, die warten muss, bis die Person aus einer anderen App (Safari, Börse)
/// zurück ist. `RootView` holt sie ab, sobald die App wieder vorn ist. Ältere Ansagen verfallen.
enum ReturnSpeech {
    static let maxAge: TimeInterval = 5 * 60  // WW-0174: kürzer, damit nichts Altes viel später gesprochen wird
    private static var held: (text: String, at: Date)?

    static func hold(_ text: String, now: Date = .now) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        held = (text, now)
    }

    /// WW-0173 (Bewertung 01:11 Nr. 2): Wartezeit, nach der eine Karte, die erst nach der Rückkehr erschien, selbst spricht.
    static let stayDelay: TimeInterval = 1.5

    /// Ist die App nach `stayDelay` (noch oder wieder) vorn, spricht die wartende Ansage gleich; sonst bleibt sie für die
    /// Rückkehr liegen (`RootView`). So geht sie weder unter Safari verloren noch erst bei einer viel späteren Rückkehr.
    static func sayIfStillHere(isActive: @escaping () -> Bool = { UIApplication.shared.applicationState == .active }) {
        DispatchQueue.main.asyncAfter(deadline: .now() + stayDelay) {
            if let text = speakNow(appActive: isActive()) { Announce.say(text) }
        }
    }

    /// Reine Regel: bei aktiver App die wartende Ansage herausgeben, sonst liegen lassen.
    static func speakNow(appActive: Bool, now: Date = .now) -> String? {
        appActive ? take(now: now) : nil
    }

    /// Gibt die wartende Ansage einmal heraus (danach ist sie weg); zu alte oder keine: `nil`.
    static func take(now: Date = .now) -> String? {
        defer { held = nil }
        guard let held, now.timeIntervalSince(held.at) <= maxAge else { return nil }
        return held.text
    }
}

/// WW-0180: Wann eine Hinweis-Karte angesagt wird (reine Regel für `QuietNoticeCard`). Dauernde Karten (leerer Zustand,
/// Ladenhüter, Fehler, den schon die Fehlerseite ansagt) setzen `announces: false` und bleiben still (WW-0123/0135);
/// Hinweise, die beim Wechsel in eine andere App entstehen, warten auf die Rückkehr (WW-0170).
enum NoticeSpeech: Equatable {
    case silent
    case now(String)
    case onReturn(String)

    static func decide(notice: QuietNotice, announces: Bool) -> NoticeSpeech {
        guard announces else { return .silent }
        let text = Announce.noticeText(notice)
        guard !text.isEmpty else { return .silent }
        return notice.speaksOnReturn ? .onReturn(text) : .now(text)
    }
}

