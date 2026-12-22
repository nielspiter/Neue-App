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
