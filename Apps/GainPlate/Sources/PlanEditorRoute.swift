import Foundation
import SwiftData

// G-44 (Gegenlesen Aufgaben-2, Abschnitt 2): EIN Planungs-Editor (`PL-PLAN`) für alle Einstiege. Tagebuch („+“ an
// einem künftigen Tag, Planzeile ändern, Menü „Mahlzeit einplanen“), „Feste Mahlzeiten“ (`PL-FEST`), das Blatt
// „Eintragen“ und die Einstellungssuche bauen dieselbe Route und öffnen damit dieselbe Ansicht `PlanMealEditor`.
// Tag, Platz und Planposition kommen unverändert an, Abbrechen schreibt nichts, Speichern genau einmal, und der
// Rückweg folgt dem Einstieg. Reine Regeln, getestet (`PlanEditorRouteTests`).

/// Woher der Planungs-Editor geöffnet wurde.
enum PlanEditorEntry: String, CaseIterable, Equatable {
    /// Tagebuch: „+“ an einem künftigen Tag, Planzeile ändern oder Menü „Mahlzeit einplanen“.
    case diary
    /// Plan › Feste Mahlzeiten (auch aus dem Tagebuch-Menü geöffnet): neue Position oder Zeile der Liste.
    case fixedMeals
    /// Blatt „Eintragen“: „Für einen künftigen Tag planen“.
    case logSheet
    /// Einstellungssuche (App und Daten): „Mahlzeit einplanen“.
    case settings
}

/// Wohin es nach dem Speichern geht. Abbrechen führt immer ohne Änderung dorthin zurück, wo man herkam.
enum PlanEditorReturn: Equatable {
    /// Tagebuch am gespeicherten Tag, die Planzeile dieses Platzes sichtbar und kurz hervorgehoben.
    case diary(day: Date, slotID: String)
    /// Zurück zur Liste „Feste Mahlzeiten“, die gespeicherte Zeile hervorgehoben.
    case fixedMeals(itemID: UUID)
    /// Zurück ins Blatt „Eintragen“, wie es war.
    case logSheet
    /// Zurück zur Einstellungsseite.
    case settings
}

/// Die eine Route zum Planungs-Editor: Einstieg, Tag, Platz, Planposition und Vorkommen.
struct PlanEditorRoute: Identifiable, Equatable {
    /// Bildschirm aus dem Register C0: immer derselbe.
    static let screen: ScreenID = .planMeal

    let id = UUID()
    let entry: PlanEditorEntry
    let day: Date
    let slotID: String?
    /// Vorhandene Planposition (ändern) oder `nil` (neu).
    let existingID: UUID?
    /// Vorkommen, von dem aus geändert wird („Nur dieses Mal“).
    let occurrenceDay: Date?
    /// Vorbelegter Name (z. B. „Restaurant“ in den Bildfolgen).
    var name: String = ""

    /// Alles außer dem Einstieg: Was der Editor bekommt, muss für jeden Einstieg gleich sein.
    struct Target: Equatable {
        let day: Date
        let slotID: String?
        let existingID: UUID?
        let occurrenceDay: Date?
    }

    var target: Target {
        Target(day: day, slotID: slotID, existingID: existingID, occurrenceDay: occurrenceDay)
    }

    static func == (a: PlanEditorRoute, b: PlanEditorRoute) -> Bool {
        a.entry == b.entry && a.target == b.target && a.name == b.name
    }

    // MARK: Einstiege

    /// Neue Planposition an `day` (im Tagebuch „+“ an einem Platz eines künftigen Tags oder das Menü).
    static func new(from entry: PlanEditorEntry, day: Date, slotID: String?, name: String = "") -> PlanEditorRoute {
        PlanEditorRoute(entry: entry, day: day, slotID: slotID, existingID: nil, occurrenceDay: nil, name: name)
    }

    /// Ein Vorkommen ändern: im Tagebuch die Planzeile, unter „Feste Mahlzeiten“ die Zeile der Liste.
    static func edit(from entry: PlanEditorEntry, occurrence: PlanOccurrence) -> PlanEditorRoute {
        PlanEditorRoute(entry: entry, day: occurrence.day, slotID: nil, existingID: occurrence.item.id,
                        occurrenceDay: occurrence.day)
    }

    /// Neue Position aus „Feste Mahlzeiten“ oder dem Blatt „Eintragen“: ab morgen.
    static func tomorrow(now: Date = .now, calendar: Calendar = .current) -> Date {
        let today: Date = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    // MARK: Start im Editor

    /// Tag und Platz, mit denen der Editor startet: vorhandene Position mit ihrem Platz, sonst der übergebene Platz
    /// (oder der zur Uhrzeit). Nie vor heute.
    static func start(day: Date, slotID: String?, existing: PlannedMeal?, slots: [MealSlotDef], now: Date = .now,
                      calendar: Calendar = .current) -> (day: Date, slotID: String) {
        let today: Date = calendar.startOfDay(for: now)
        let base: Date = existing?.date ?? day
        let startDay: Date = max(calendar.startOfDay(for: base), today)
        let fallback: String = MealSlots.slot(for: existing?.date ?? now, in: slots, calendar: calendar).id
        let chosen: String
        if let existing {
            chosen = MealSlots.resolvedID(slotID: existing.slotID, date: existing.date, in: slots, calendar: calendar)
        } else {
            chosen = slotID ?? fallback
        }
        return (startDay, chosen)
    }

    // MARK: Rückweg

    /// Wohin „Speichern“ führt, je Einstieg. `savedDay` und `savedSlotID` sind die gespeicherte Planposition.
    func returnPath(savedDay: Date, savedSlotID: String, itemID: UUID, calendar: Calendar = .current) -> PlanEditorReturn {
        switch entry {
        case .diary: return .diary(day: calendar.startOfDay(for: savedDay), slotID: savedSlotID)
        case .fixedMeals: return .fixedMeals(itemID: itemID)
        case .logSheet: return .logSheet
        case .settings: return .settings
        }
    }
}

/// Speichern im Planungs-Editor: genau einmal je geöffnetem Editor (Doppeltipp schreibt nichts zweites).
/// Abbrechen ruft nichts hiervon auf und schreibt darum nichts.
struct PlanEditorWrite {
    private(set) var saved = false

    /// Legt die Planposition an oder ändert die vorhandene. `nil`, wenn schon gespeichert wurde oder nichts da ist.
    mutating func save(existing: PlannedMeal?, name: String, values: MealValues?, day: Date, slot: MealSlotDef,
                       weekly: Bool, context: ModelContext, calendar: Calendar = .current) -> PlannedMeal? {
        guard !saved else { return nil }
        let trimmed: String = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || values != nil else { return nil }
        let label: String = trimmed.isEmpty ? (values?.name ?? "") : trimmed
        let fresh: PlannedMeal = DiaryPlanning.makeItem(name: label, values: values, day: day, slot: slot, weekly: weekly,
                                                        calendar: calendar)
        let result: PlannedMeal
        if let existing {
            existing.date = fresh.date
            existing.slotID = fresh.slotID
            existing.repeatsWeekly = weekly
            existing.apply(values: values, name: label)
            result = existing
        } else {
            context.insert(fresh)
            result = fresh
        }
        try? context.save()
        saved = true
        return result
    }
}

/// Favorit antippen (G-44, „Favorit → Portion“): öffnet die Portion zum Bestätigen, bucht nichts. Gepflegt werden
/// Favoriten unter Plan › Eigene Lebensmittel; hier wird nur gewählt.
enum FavoriteTap {
    static func portion(for favorite: FavoriteMeal, date: Date) -> PortionDraft {
        PortionDraft(meal: favorite.booking(date: date))
    }
}
