import Foundation
import PhotoCore

/// GP-0266 (SOLL „Hauptaufgabe mit Tippern“, G-23 „höchstens drei Aktionen“; gemessen 9.12.: Foto = 4 Tipps, GP-0263):
/// In der neuen Oberfläche landet das Foto-Ergebnis als Karte auf „Heute“ (`handOff`, P4). In Stufe 2 zeigt die fertige
/// Karte jetzt die geschätzten Werte selbst (Name, „ca.“-kcal, Eiweiß) und einen Knopf „Ins Tagebuch eintragen“: Mitte,
/// Auslöser, Eintragen = 3. Der Nutzer sieht die Werte also vor dem Speichern, kein blindes Eintragen. „Ansehen und
/// eintragen“ bleibt als zweiter Weg zum Ändern. Gebucht wird über die Ergebnis-Seite selbst (dieselbe `save()` wie beim
/// Tipp dort), nur ohne zweiten Tipp: Keine zweite Buchungslogik. Im Schutzfall bzw. ohne Zahlen zeigt die Karte nur den
/// Namen. Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`.
enum Z2CardBook {
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Zeile auf der fertigen Karte: „Haferflocken · ca. 650 kcal · ca. 20 g Eiweiß“; ohne Zahlen nur der Name.
    static func summary(name: String, total: Nutrients, showsNumbers: Bool) -> String {
        let clean: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard showsNumbers else { return clean }
        let parts: [String] = [clean, ApproxDisplay.kcalText(total.kcal), ApproxDisplay.proteinText(total.protein)]
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// GP-0270 (Bewertung 9.12., B-1): Direkt eintragen nur, wenn das Foto von heute ist, „Heute“ gerade heute zeigt und kein
    /// anderes Ziel (Tag/Mahlzeit aus „Eintragen für …“, `PhotoTarget`) wartet. Sonst bliebe unsichtbar, auf welchen Tag
    /// gebucht wird (eine Karte bleibt bis zu 7 Tage und steht auf jedem gewählten Tag). Dann nur „Ansehen und eintragen“;
    /// dort steht das Ziel im Kopf und lässt sich ändern.
    static func offersDirect(started: Date, viewingToday: Bool, targetPending: Bool, now: Date = .now,
                             calendar: Calendar = .current) -> Bool {
        viewingToday && !targetPending && calendar.isDate(started, inSameDayAs: now)
    }

    /// GP-0270: Wartet ein Ziel aus „Eintragen für …“?
    @MainActor static var targetPending: Bool { PhotoTarget.day != nil || PhotoTarget.slotID != nil }

    /// GP-0271 (B-2, Messlatte 38a): Unter den „ca.“-Werten derselbe Hinweis wie auf der Ergebnis-Seite
    /// (`ApproxDisplay.photoHint(kcal:)`), nur wenn Zahlen gezeigt werden.
    static func hint(total: Nutrients, showsNumbers: Bool) -> String? {
        showsNumbers ? ApproxDisplay.photoHint(kcal: total.kcal) : nil
    }

    /// GP-0273: Tipps des Foto-Hauptwegs nach den Regeln (Mitte, Auslöser, Eintragen). Eine Logik-Prüfung im normalen
    /// Test-Ziel hält die 3 fest; der UI-Test `FotoBisEintragUITests` misst sie im Simulator.
    static func photoTaps(middleOpensCamera: Bool, directOnCard: Bool) -> Int {
        (middleOpensCamera ? 1 : 2) + 1 + (directOnCard ? 1 : 2)
    }

    /// GP-0272 (B-3): Aufnahmezeit der Karte, die die Ergebnis-Seite als „Stand“ nimmt (statt des Öffnens).
    @MainActor private static var resumedStart: Date?

    @MainActor static func noteResumed(started: Date) { resumedStart = started }

    @MainActor static func takeResumedStart() -> Date? {
        defer { resumedStart = nil }
        return resumedStart
    }

    /// Einmal-Auftrag „gleich eintragen“ für die nächste Ergebnis-Seite, die sich aus einer Karte öffnet.
    @MainActor private static var bookNext = false

    @MainActor static func requestBooking() { bookNext = true }

    /// Liest und löscht den Auftrag (die Ergebnis-Seite fragt einmal beim Erscheinen).
    @MainActor static func takeBookingRequest() -> Bool {
        defer { bookNext = false }
        return bookNext
    }
}
