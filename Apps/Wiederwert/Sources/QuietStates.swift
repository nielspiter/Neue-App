import Foundation
import PhotoCore

/// Paket WW-0019: ruhige Hinweise der nahen Fassung für leere Zustände und Fehlerzustände.
/// Rein rechnend (Zuordnung Zustand → Text und nächster Schritt), damit ein Test sie ohne Oberfläche prüfen kann.
/// Kein Druck, keine Versprechen: Der Hinweis sagt, was los ist und was jetzt geht. Die Fehlerarten kommen aus dem Kern
/// (`AnalysisError`), der Kern wird nur gelesen. Die Fehlerseite des Kerns selbst bleibt unverändert.
struct QuietNotice: Equatable {
    /// Was der Knopf des Hinweises tut.
    enum Action: Equatable {
        /// Kamera öffnen (die faire Obergrenze prüft `RootView.openScan` wie immer).
        case scan
        /// Hinweis schließen, nichts weiter.
        case dismiss
        /// Zum Stapel wechseln (faire Grenze erreicht).
        case stack
        /// Das Teil öffnen, um das es im Hinweis geht (Ladenhüter).
        case openItem
        /// WW-0059: iPhone-Einstellungen der App öffnen (Fotozugriff).
        case openSettings
    }

    let title: String
    let body: String
    let actionTitle: String
    let action: Action
    /// WW-0170 (A19, Bewertung 23:38 Nr. 6): Hinweis erst ansagen, wenn die Person zur App zurückkommt (z. B. „App fehlt,
    /// Webseite geöffnet“: beim Erscheinen steht schon Safari vorn, eine Ansage ginge dort unter).
    var speaksOnReturn = false

    /// Erster Start ohne Teile: Der nächste Schritt ist das erste Foto.
    static func firstStart() -> QuietNotice {
        // WW-0044: Nur die neue Oberfläche zeigt diesen Hinweis (`StackView`); er nennt den ganzen ersten Weg statt eines
        // Knopfs, der unten auf der Ergebnisseite steht.
        QuietNotice(title: T("stack.empty.title"), body: NewSurface.isOn ? T("stack.empty.body.new") : T("stack.empty.body"),
                    actionTitle: T("quiet.first.action"), action: .scan)
    }

    /// WW-0106: Börsen-Assistent ohne Auswertung des Teils (nichts zu kopieren): sagt es und führt zurück.
    static func assistantNoFacts(boerse: String) -> QuietNotice {
        QuietNotice(title: T("boerse.assist.noFacts.title"), body: T("boerse.assist.noFacts.body", boerse),
                    actionTitle: T("boerse.assist.noFacts.back"), action: .dismiss)
    }

    /// WW-0106: Beim Hinzufügen konnten Fotos nicht geladen werden (z. B. iCloud-Foto ohne Netz).
    static func photosFailed(_ count: Int) -> QuietNotice? {
        guard count > 0 else { return nil }
        return QuietNotice(title: T("photos.failed.title"), body: T("photos.failed.body", count),
                           actionTitle: T("photos.failed.ok"), action: .dismiss)
    }

    /// Noch keine Verkäufe (Reiter „Verdienst“): sagt, wann hier etwas steht, und führt zum ersten Foto.
    static func noEarnings() -> QuietNotice {
        QuietNotice(title: T("quiet.earn.title"), body: T("quiet.earn.body"),
                    actionTitle: T("quiet.first.action"), action: .scan)
    }

    /// Paket WW-0042: faire Grenze erreicht (`FairCap`). Zahlen und Zeitpunkt nur aus `FairCap`; der Weg ist der Stapel.
    /// `nil`, wenn nichts gesperrt ist.
    static func capReached(_ start: AnalysisStart, inTrial: Bool, now: Date = .now,
                           calendar: Calendar = .app, locale: Locale = AppLanguage.locale) -> QuietNotice? {
        guard start != .allowed else { return nil }
        return QuietNotice(title: T("cap.title"),
                           body: FairCap.noticeText(start, inTrial: inTrial, now: now, calendar: calendar, locale: locale),
                           actionTitle: T("cap.toStack"), action: .stack)
    }

    /// Paket WW-0054: „liegt lange, Preis senken?“ in ruhiger Optik. Nur wenn die Erinnerung an Ladenhüter im Profil an ist
    /// (`wanted`), die Preisanzeige an ist und es einen Vorschlag gibt; die Zahl kommt allein aus `Selling.staleSuggestion`.
    /// `withAction`: Im Stapel führt ein Knopf zum Teil; im Teil selbst steht der Hinweis ohne Knopf.
    /// WW-0257 (N-1): `days` = echte Tage seit „online“ (nur Vorschau „Nach dem Übergeben“); `nil` = bisheriger Satz.
    static func stale(title: String, suggestion: Double?, currency: String, wanted: Bool, showPrice: Bool,
                      withAction: Bool, days: Int? = nil) -> QuietNotice? {
        guard wanted, showPrice, let suggestion else { return nil }
        let amount = Money.format(suggestion, currency: currency)
        let body = days.map { T("stale.body.days", title, $0, amount) } ?? T("stale.body", title, amount)
        return QuietNotice(title: T("stale.title"), body: body,
                           actionTitle: withAction ? T("stale.action") : "", action: .openItem)
    }

    static func stale(of item: ClosetItem, wanted: Bool, showPrice: Bool, withAction: Bool, now: Date = .now,
                      realDays: Bool = PreviewFlag.after.isOn) -> QuietNotice? {
        guard wanted, showPrice else { return nil }
        // WW-0257 (N-1): Der Hinweis gilt ab 14 Tagen; mit der Vorschau nennt er die echten Tage statt immer „14“.
        let days = realDays ? Selling.staleDaysOnline(listedAt: item.listedAt, now: now) : nil
        return stale(title: Selling.safeTitle(of: item), suggestion: Selling.staleSuggestion(of: item, now: now),
                     currency: item.analysis?.price.normalized.currency ?? "EUR", wanted: wanted, showPrice: showPrice,
                     withAction: withAction, days: days)
    }

    /// Hinweis nach einer fehlgeschlagenen Auswertung. `nil`, wo der Kern schon vorher fragt (fehlende Zustimmung).
    /// Kein Netz und kurze Störungen: noch einmal fotografieren. Pause, Tageslimit des Dienstes oder dauerhafter
    /// Dienstfehler: nichts, was die Person jetzt tun könnte, also nur schließen und später noch einmal.
    static func failure(_ error: AnalysisError) -> QuietNotice? {
        switch error {
        case .consentMissing:
            return nil
        case .offline:
            return QuietNotice(title: T("quiet.offline.title"), body: T("quiet.offline.body"),
                               actionTitle: T("quiet.again"), action: .scan)
        case .server(retryable: true), .unreadable, .notConfigured:
            return QuietNotice(title: T("quiet.failed.title"), body: T("quiet.failed.body"),
                               actionTitle: T("quiet.again"), action: .scan)
        case .server(retryable: false), .paused, .rateLimited:
            return QuietNotice(title: T("quiet.paused.title"), body: T("quiet.paused.body"),
                               actionTitle: T("quiet.ok"), action: .dismiss)
        }
    }
}
