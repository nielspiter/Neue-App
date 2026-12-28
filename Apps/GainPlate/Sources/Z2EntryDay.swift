import SwiftUI

/// GP-0371 (P12): Der auf „Heute“ gewählte Tag gilt für jeden Weg zum Eintragen (Suche, Strichcode, „Oft/Zuletzt“, Foto, Text).
/// `nil` heißt „heute, jetzt“. Ein künftiger Tag ist kein Ziel (dort wird geplant, nicht eingetragen, `BookingDraft.allows`).
enum Z2EntryDay {
    /// Zieltag für die Eintragen-Wege: nur ein vergangener Tag, sonst `nil`.
    static func target(chosen: Date?, now: Date = .now, calendar: Calendar = .current) -> Date? {
        guard let chosen else { return nil }
        let day: Date = calendar.startOfDay(for: chosen)
        return day < calendar.startOfDay(for: now) ? day : nil
    }

    /// Entwurf für einen Weg ohne eigenen Kopf: Tag, Mahlzeitenplatz und Uhrzeit kommen aus einer Stelle.
    static func draft(day: Date?, slotID: String? = nil, now: Date = .now, slots: [MealSlotDef] = MealSlots.load(),
                      calendar: Calendar = .current) -> BookingDraft {
        BookingDraft(day: target(chosen: day, now: now, calendar: calendar), slotID: slotID, now: now, slots: slots,
                     calendar: calendar)
    }

    /// Nachprüfung 28.12. (N2): Entwurf eines Foto-Ergebnisses. Es zählt der Zeitpunkt der Aufnahme (Tag, Mahlzeit, Uhrzeit),
    /// nicht der des Öffnens; ohne Aufnahmezeit (Ergebnis direkt nach dem Foto) wie bisher jetzt. Nie in der Zukunft.
    /// `fromLibrary` (K13): Mediathek-Foto ohne gewählten Tag: Die Zeit ist unbekannt, die App fragt vor dem Eintragen.
    static func photoDraft(day: Date?, slotID: String?, fromLibrary: Bool = false, captured: Date?, now: Date = .now,
                           slots: [MealSlotDef] = MealSlots.load(), calendar: Calendar = .current) -> BookingDraft {
        guard let captured else {
            let fresh = BookingDraft(day: day, slotID: slotID, now: now, slots: slots, calendar: calendar)
            fresh.asksWhen = fromLibrary && day == nil
            return fresh
        }
        let slot: String = slotID ?? MealSlots.slot(for: captured, in: slots, calendar: calendar).id
        let draft = BookingDraft(day: day, slotID: slot, now: min(captured, now), slots: slots, calendar: calendar)
        draft.showsTime = isEarlier(captured: captured, now: now) || day != nil
        draft.asksWhen = fromLibrary && day == nil
        return draft
    }

    /// Ab dieser Zeit seit dem Foto nennt die Karte Tag, Mahlzeit und Uhrzeit vor dem Eintragen.
    static let earlierAfter: TimeInterval = 10 * 60

    static func isEarlier(captured: Date, now: Date = .now) -> Bool { abs(now.timeIntervalSince(captured)) >= earlierAfter }

    /// Zeile auf der fertigen Karte: „Eintrag für: Gestern · Abendessen, 19:30“; bei einem Foto von eben keine.
    static func photoNote(day: Date?, slotID: String?, captured: Date?, now: Date = .now,
                          slots: [MealSlotDef] = MealSlots.load(), calendar: Calendar = .current) -> String? {
        let draft = photoDraft(day: day, slotID: slotID, captured: captured, now: now, slots: slots, calendar: calendar)
        guard draft.showsTime else { return nil }
        let target: String = T("astra2.res.receipt.target", BookingDraft.dayText(draft.day, now: now, calendar: calendar),
                               MealSlots.title(forID: draft.slotID, in: slots))
        return T("gp371.entry.day", target + draft.timeSuffix)
    }

    /// „Eintrag für: Gestern“; für heute kein Hinweis.
    static func note(day: Date?, now: Date = .now, calendar: Calendar = .current) -> String? {
        guard let day = target(chosen: day, now: now, calendar: calendar) else { return nil }
        return T("gp371.entry.day", BookingDraft.dayText(day, now: now, calendar: calendar))
    }
}

/// Zeile oben im Eintragen-, Such- und Strichcode-Blatt, wenn nicht für heute eingetragen wird.
struct Z2EntryDayNote: View {
    let day: Date?
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        if let text = Z2EntryDay.note(day: day) {
            Label(text, systemImage: "calendar")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
    }
}
