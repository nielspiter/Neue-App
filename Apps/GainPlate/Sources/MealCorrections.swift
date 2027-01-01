import Foundation
import SwiftData
import PhotoCore

// Pflichtpunkte G-16 bis G-18: nur Gegessenes zählen, gespeicherte Einträge berichtigen oder zurücknehmen,
// und nach einer missglückten Auswertung ohne Doppeleintrag weiterkommen. Reine Regeln, damit Tests sie festhalten.

/// „Gegessen statt serviert“ (G-17): vor dem Speichern zählt nur, was gegessen wurde.
/// „Alles“ ist vorausgewählt (kein zusätzlicher Tipp), „Etwa die Hälfte“ halbiert, „Menge ändern“ führt zum Portionsregler.
enum EatenShare: String, CaseIterable, Identifiable {
    case all, threeQuarters, half, custom

    var id: String { rawValue }

    /// Anteil des Fotografierten, der gezählt wird. „Menge ändern“ zählt voll; die Menge steht dann im Portionsregler.
    var factor: Double {
        switch self {
        case .all, .custom: return 1
        case .threeQuarters: return 0.75
        case .half: return 0.5
        }
    }

    var title: String {
        switch self {
        case .all: return T("eaten.all")
        case .threeQuarters: return T("gp374.eaten.threeQuarters")
        case .half: return T("eaten.half")
        case .custom: return T("eaten.custom")
        }
    }

    /// Kurz für den Umschalter: Alles, ¾, ½, Andere.
    var short: String {
        switch self {
        case .all: return T("eaten.all")
        case .threeQuarters: return "¾"
        case .half: return "½"
        case .custom: return T("gp374.eaten.other")
        }
    }

    /// Ganze Wörter für VoiceOver und große Schrift.
    var spoken: String {
        switch self {
        case .half: return T("gp374.eaten.half")
        case .custom: return T("gp374.eaten.other")
        case .all, .threeQuarters: return title
        }
    }

    /// Nährwerte mal Anteil (kcal, Eiweiß, Kohlenhydrate, Fett, auch verstecktes Fett).
    static func scale(_ nutrients: Nutrients, by factor: Double) -> Nutrients {
        Nutrients(kcal: nutrients.kcal * factor, protein: nutrients.protein * factor,
                  carbs: nutrients.carbs * factor, fat: nutrients.fat * factor)
    }

    /// Posten mal Anteil (Gramm und alle Werte).
    static func scale(_ items: [MealItem], by factor: Double) -> [MealItem] {
        items.map { item in
            // Weitere Nährwerte der Zutat gehen anteilig mit (G-30).
            MealItem(name: item.name, grams: item.grams * factor, kcal: item.kcal * factor,
                     protein: item.protein * factor, carbs: item.carbs * factor, fat: item.fat * factor,
                     micros: item.micros.map { NutrientStorage.scale($0, factor) }, missing: item.missing)
        }
    }
}

extension Meal {
    /// Menge eines gespeicherten Eintrags berichtigen (G-18): alle Werte, beide Spannen und die Posten mal `factor`.
    /// Herkunft und Bestätigung bleiben; eine Schätzung bleibt eine Schätzung.
    func scaleAmount(by factor: Double) {
        guard factor > 0, factor.isFinite else { return }
        kcal *= factor
        protein *= factor
        carbs *= factor
        fat *= factor
        kcalLow *= factor
        kcalHigh *= factor
        proteinLow *= factor
        proteinHigh *= factor
        amount *= factor
        let scaled = EatenShare.scale(items, by: factor)
        itemsData = try? JSONEncoder().encode(scaled)
        // Weitere Nährwerte (Ballaststoffe, Vitamine …) rechnen mit (G-26, G-30); unbekannt bleibt unbekannt.
        if microsData != nil { micros = NutrientStorage.scale(micros, factor) }
    }

    /// Feste Stufen zum Berichtigen in der Einzelansicht, bezogen auf den gespeicherten Eintrag.
    static let correctionFactors: [Double] = [0.5, 0.75, 1.5, 2]
}

/// Alles, was einen Eintrag ausmacht, ohne das SwiftData-Objekt: damit „Rückgängig“ nach dem Löschen denselben
/// Eintrag wieder anlegen kann (gleiche Kennung, Zeit, Werte, Herkunft, Spanne, Foto).
struct MealSnapshot: Equatable {
    let id: UUID
    let date: Date
    let name: String
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let confidence: String
    let photo: Data?
    let itemsData: Data?
    let source: String
    let kcalLow: Double
    let kcalHigh: Double
    let proteinLow: Double
    let proteinHigh: Double
    let confirmed: Bool
    let isDaySummary: Bool
    let isFastingDay: Bool
    /// Weitere Nährwerte (G-30): „Rückgängig“ nach dem Löschen bringt sie mit zurück.
    let microsData: Data?
    /// Buchungsvertrag (V1): Menge, Einheit, Anteil, Platz und Teller kommen mit zurück.
    let amount: Double
    let unit: String
    let servedShare: Double
    let slotID: String
    let plateID: String
    /// Eigene Eiweiß-Stufe (Rezept-Fassung 6) kommt mit zurück.
    let proteinConfidence: String
    /// Ursprungswerte für „Zurücksetzen“ kommen mit zurück.
    let originValuesData: Data?

    init(_ meal: Meal) {
        id = meal.id
        date = meal.date
        name = meal.name
        kcal = meal.kcal
        protein = meal.protein
        carbs = meal.carbs
        fat = meal.fat
        confidence = meal.confidence
        photo = meal.photo
        itemsData = meal.itemsData
        source = meal.source
        kcalLow = meal.kcalLow
        kcalHigh = meal.kcalHigh
        proteinLow = meal.proteinLow
        proteinHigh = meal.proteinHigh
        confirmed = meal.confirmed
        isDaySummary = meal.isDaySummary
        isFastingDay = meal.isFastingDay
        microsData = meal.microsData
        amount = meal.amount
        unit = meal.unit
        servedShare = meal.servedShare
        slotID = meal.slotID
        plateID = meal.plateID
        proteinConfidence = meal.proteinConfidence
        originValuesData = meal.originValuesData
    }

    /// Derselbe Eintrag als neues Objekt.
    func makeMeal() -> Meal {
        let meal = Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: carbs, fat: fat,
                        confidence: confidence, photo: photo, origin: Meal.Origin(rawValue: source),
                        kcalLow: kcalLow, kcalHigh: kcalHigh, proteinLow: proteinLow, proteinHigh: proteinHigh)
        meal.id = id
        meal.source = source
        meal.itemsData = itemsData
        meal.confirmed = confirmed
        meal.isDaySummary = isDaySummary
        meal.isFastingDay = isFastingDay
        meal.microsData = microsData
        meal.amount = amount
        meal.unit = unit
        meal.servedShare = servedShare
        meal.slotID = slotID
        meal.plateID = plateID
        meal.proteinConfidence = proteinConfidence
        meal.originValuesData = originValuesData
        return meal
    }
}

/// Eine Leiste „Eingetragen · Rückgängig“ bzw. „Gelöscht · Rückgängig“ für einige Sekunden nach dem Speichern eines
/// Fotos und nach dem Löschen im Tagebuch (G-18). Gezeigt wird sie in `RootView` über allen Reitern.
/// Buchungsvertrag (Navigationskarte 4.1, V1): Ein „Rückgängig“ nimmt die ganze Buchung zurück – alle Teile eines
/// Tellers, einen dabei entfernten Tagesstand („nichts gegessen“, Tagessumme) und eine erledigte Planposition.
@Observable
final class MealUndo {
    static let shared = MealUndo()

    enum Kind: Equatable { case saved, deleted, planSkipped }

    /// Planposition, die bei „Rückgängig“ wieder „offen“ wird (Vorkommen an `dayKey`).
    struct PlanReopen: Equatable {
        let planID: UUID
        let dayKey: String
    }

    struct Pending: Equatable {
        let token = UUID()
        let kind: Kind
        let text: String
        /// Eben gespeicherte Einträge (werden bei „Rückgängig“ gelöscht).
        let savedIDs: [UUID]
        /// Eben gelöschte Einträge (werden bei „Rückgängig“ wieder angelegt).
        let deleted: [MealSnapshot]
        /// Tagesstand vorher (`DayCompleteness`): Tag → Wert; `nil` = keine Angabe.
        var marks: [String: Bool?] = [:]
        /// Planpositionen, die wieder „offen“ werden.
        var reopen: [PlanReopen] = []
        /// Ersetzte Einträge (Tagessumme), deren Ablage bei „Rückgängig“ geleert wird.
        var replacedIDs: [UUID] = []
        /// Einträge von Uhr oder Widget, die vorher gewartet haben: Nach „Rückgängig“ warten sie wieder (`HeldMeals`).
        var held: [MealSnapshot] = []
        /// Tag des ersten gespeicherten Eintrags, für „Ansehen“.
        var day: Date? = nil

        static func == (a: Pending, b: Pending) -> Bool { a.token == b.token }
    }

    /// Sekunden, die die Leiste stehen bleibt.
    static let seconds: Double = 8

    var pending: Pending?

    /// Nach dem Speichern: Rückgängig löscht genau diese Einträge (falls es sie noch gibt).
    func registerSaved(_ meals: [Meal]) {
        guard let first = meals.first else { return }
        publish(Pending(kind: .saved, text: T("undo.saved", first.name), savedIDs: meals.map(\.id), deleted: [],
                        day: first.date))
    }

    /// Nach einer Buchung nach dem Buchungsvertrag: „Eingetragen in Mittag“ und alles, was dabei mit geändert wurde.
    func registerBooking(_ meals: [Meal], slotName: String, removed: [MealSnapshot] = [], marks: [String: Bool?] = [:],
                         reopen: [PlanReopen] = [], replacedIDs: [UUID] = [], held: [MealSnapshot] = [],
                         text ownText: String? = nil) {
        guard let first = meals.first else { return }
        let text = ownText ?? (slotName.isEmpty ? T("undo.saved", first.name) : T("book4.undo.savedIn", slotName))
        publish(Pending(kind: .saved, text: text, savedIDs: meals.map(\.id), deleted: removed, marks: marks,
                        reopen: reopen, replacedIDs: replacedIDs, held: held, day: first.date))
    }

    /// „Entfällt“ an einer Planposition: Rückgängig setzt sie wieder auf „offen“.
    func registerSkipped(_ name: String, reopen: PlanReopen) {
        publish(Pending(kind: .planSkipped, text: T("book4.undo.skipped", name), savedIDs: [], deleted: [],
                        reopen: [reopen]))
    }

    /// Löscht einen Eintrag und merkt ihn sich für „Rückgängig“.
    func delete(_ meals: [Meal], in context: ModelContext, defaults: UserDefaults = .standard, bar: UndoBar = .shared,
                fallback: Bool = SurfaceStyle.stage2Default) {
        guard let first = meals.first else { return }
        let snapshots = meals.map(MealSnapshot.init)
        let text = meals.count == 1 ? T("undo.deleted", first.name) : T("undo.deletedMany", meals.count)
        for meal in meals { context.delete(meal) }
        SaveTrouble.save(context)
        publish(Pending(kind: .deleted, text: text, savedIDs: [], deleted: snapshots), defaults: defaults, bar: bar,
                fallback: fallback)
    }

    func delete(_ meal: Meal, in context: ModelContext) { delete([meal], in: context) }

    /// Neue Aktion merken. Stufe 2 (D199): dieselbe Aktion erscheint in der einen Rückgängig-Leiste (`UndoBar`);
    /// schließt die Leiste ohne Rückgängig, ist auch hier nichts mehr offen. Stufe 1: nur `pending` wie bisher.
    private func publish(_ new: Pending, defaults: UserDefaults = .standard, bar: UndoBar = .shared,
                         fallback: Bool = SurfaceStyle.stage2Default) {
        pending = new
        guard UndoBar.isActive(defaults: defaults, fallback: fallback) else { return }
        let token: UUID = new.token
        let kind: UndoBar.Kind
        switch new.kind {
        case .saved: kind = .added
        case .deleted: kind = .deleted
        case .planSkipped: kind = .changed
        }
        var secondaryTitle: String? = nil
        var secondary: (@MainActor () -> Void)? = nil
        // „Ansehen“ wie in der alten Leiste (V1): Tagebuch an diesem Tag, Eintrag hervorgehoben.
        if new.kind == .saved, !new.savedIDs.isEmpty, let day = new.day {
            let ids: [UUID] = new.savedIDs
            secondaryTitle = T("book4.undo.show")
            secondary = {
                DiaryFocus.shared.show(day: day, highlight: ids)
                TabRouter.shared.requestedTab = TabRouter.diaryTab
            }
        }
        bar.show(kind, text: new.text, secondaryTitle: secondaryTitle, secondary: secondary, undo: { [weak self] context in
            guard let self, self.pending?.token == token else { return }
            self.undo(in: context, defaults: defaults)
        }, commit: { [weak self] in
            guard let self, self.pending?.token == token else { return }
            self.pending = nil
        })
    }

    /// Macht die letzte Aktion rückgängig und schließt die Leiste.
    func undo(in context: ModelContext, defaults: UserDefaults = .standard) {
        guard let pending else { return }
        let ids = pending.savedIDs
        if !ids.isEmpty {
            let all = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
            for meal in all where ids.contains(meal.id) { context.delete(meal) }
        }
        for snapshot in pending.deleted { context.insert(snapshot.makeMeal()) }
        if !pending.replacedIDs.isEmpty {
            let stored = (try? context.fetch(FetchDescriptor<ReplacedMeal>())) ?? []
            for item in stored where pending.replacedIDs.contains(item.id) { context.delete(item) }
        }
        if !pending.reopen.isEmpty {
            let plans = (try? context.fetch(FetchDescriptor<PlannedMeal>())) ?? []
            for entry in pending.reopen {
                for item in plans where item.id == entry.planID { item.clearMark(dayKey: entry.dayKey) }
            }
        }
        for snapshot in pending.held { context.insert(ReplacedMeal(meal: snapshot.makeMeal(), summaryID: nil)) }
        HeldMeals.remember(pending.held.map { $0.id.uuidString }, defaults: defaults)
        for (key, value) in pending.marks { DayCompleteness.set(key: key, value, defaults: defaults) }
        SaveTrouble.save(context)
        self.pending = nil
    }
}

/// Entwurf eines Foto-Eintrags (G-16): Wann die Auswertung begann, ob ein Ergebnis kam und ob gespeichert wurde.
/// Schließt jemand den Foto-Ablauf, nachdem eine Auswertung begonnen, aber kein Ergebnis gebracht hat (Netzfehler,
/// Zeitüberschreitung, Abbruch, unbrauchbares Foto), bietet GainPlate sofort „Ohne Foto eintragen“ mit dieser Uhrzeit an.
/// Wurde schon gespeichert, nie (kein Doppeleintrag).
struct ScanDraft: Equatable {
    /// Eine Kennung je Entwurf (G-24): bleibt bei „Erneut versuchen“ und beim späten Ergebnis gleich, damit Foto,
    /// Wiederholung und Ersatzweg zusammen genau einmal gebucht werden (`BookingGuard`).
    private(set) var id = UUID()
    private(set) var startedAt: Date?
    private(set) var hadResult = false
    private(set) var saved = false

    /// Der Kern beginnt eine Auswertung (auch „Erneut versuchen“ und „neu auswerten“). Die erste Uhrzeit bleibt.
    mutating func analysisStarted(at date: Date = .now) {
        if startedAt == nil { startedAt = date }
        hadResult = false
    }

    mutating func resultShown() { hadResult = true }

    mutating func mealSaved() { saved = true }

    var bookingKey: String { "draft:" + id.uuidString }

    /// Ablauf geschlossen: Uhrzeit für den Rettungsweg oder `nil`. Danach ist der Entwurf leer.
    mutating func closed() -> Date? {
        closedRescue()?.date
    }

    /// Wie `closed()`, dazu der Buchungsschlüssel des Entwurfs: Der Ersatzweg bucht unter demselben Schlüssel.
    mutating func closedRescue() -> (date: Date, key: String)? {
        defer { self = ScanDraft() }
        guard let startedAt, !hadResult, !saved else { return nil }
        return (startedAt, bookingKey)
    }
}

/// Ablage für den Entwurf zwischen Kern-Ablauf (`ScanFlowView`) und GainPlate. Kein Bild: Das Foto bleibt im Kern,
/// der es bei einem Fehler nicht weitergibt (Grenze im SOLL unter „Pflichtpunkte G-16 bis G-23“).
final class ScanRescue {
    static let shared = ScanRescue()
    var draft = ScanDraft()
    /// Schlüssel des geschlossenen Entwurfs, solange „Ohne Foto eintragen“ offen ist (G-24, ein Entwurf).
    var rescueKey: String?
}
