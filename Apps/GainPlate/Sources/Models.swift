import Foundation
import SwiftData
import PhotoCore

/// Eine erfasste Mahlzeit. Liegt nur auf dem iPhone.
@Model
final class Meal {
    var id: UUID = UUID()
    var date: Date = Date()
    var name: String = ""
    var kcal: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    /// "low", "medium", "high" oder "manual"
    var confidence: String = "manual"
    @Attribute(.externalStorage) var photo: Data?
    var itemsData: Data?
    /// Herkunft der Zahl (`Meal.Origin`): "photo", "text", "package", "list", "own". Leer bei älteren Einträgen.
    var source: String = ""
    /// Spanne der KI-Schätzung, wie im Ergebnis gezeigt (0/0 = keine gespeichert, dann aus der Stufe berechnet).
    var kcalLow: Double = 0
    var kcalHigh: Double = 0
    /// Spanne des Eiweißes, gleich gebaut wie bei den Kalorien (0/0 = keine gespeichert, dann aus der Stufe berechnet).
    /// Hat der Nutzer das Eiweiß selbst eingetragen, sind beide Enden gleich: dann gilt seine Zahl ohne Spanne.
    var proteinLow: Double = 0
    var proteinHigh: Double = 0
    /// Eigene Sicherheitsstufe des Eiweißes ("low", "medium", "high"), wie im Ergebnis gezeigt. Leer = nicht gespeichert
    /// (ältere Einträge): dann gilt die Stufe der Kalorien (`proteinLevel`).
    var proteinConfidence: String = ""
    /// Der Nutzer hat die Kalorien selbst eingetragen oder geändert: dann gilt sein Wert, ohne Spanne.
    var confirmed: Bool = false
    /// Tag nachträglich als Summe eingetragen (Tagebuch, „Tag als Summe eintragen“): eine Zeile statt einzelner Mahlzeiten.
    /// Herkunft immer „eigener Wert“. Zählt im Wochen-Abgleich als eingetragener Tag; ob er vollständig ist, steht in
    /// `DayCompleteness` (wie bei der Frage „War gestern vollständig eingetragen?“).
    var isDaySummary: Bool = false
    /// Summe eines bewusst niedrigen Tags (Fastentag): bekannt und vollständig, im Tagebuch neutral ohne „unter Ziel“.
    var isFastingDay: Bool = false
    /// Weitere Nährwerte für die gegessene Menge als JSON (`[String: Double]`, Schlüssel wie `NutrientSpec.key`), nur aus
    /// der Datenbank, aus eigenen Gerichten mit solchen Zutaten oder eigener Eingabe. Leer = nicht bekannt (Foto, Text).
    /// Zugriff über `micros` (Nutrients.swift).
    var microsData: Data? = nil
    /// Buchungsvertrag (Navigationskarte 4.1, V1, G-25): gegessene Menge und Einheit („g“, „ml“, „portion“) beim Buchen.
    /// 0 = nicht gespeichert (ältere Einträge); dann gilt `amountGrams` aus den Posten.
    var amount: Double = 0
    var unit: String = ""
    /// Anteil der servierten Menge, der gegessen wurde (1 = alles, 0,5 = etwa die Hälfte). 0 = nicht bekannt (ältere
    /// Einträge). „Hälfte“ beim späteren Berichtigen bezieht sich immer hierauf.
    var servedShare: Double = 0
    /// Mahlzeitenplatz (`MealSlots`, E-38). Leer = aus der Uhrzeit (ältere Einträge).
    var slotID: String = ""
    /// Teller-Buchung (V1): alle Teile einer Buchung haben dieselbe Kennung; ein „Rückgängig“ nimmt sie zusammen zurück.
    var plateID: String = ""
    /// D245 (D55): Werte vor der ersten Änderung im Mahlzeit-Detail (Stufe 2), als JSON (`MealOriginValues`), nur lokal
    /// am Eintrag. Nil = nie geändert. Optional mit Standardwert, damit vorhandene Daten weiter laden (leichte Migration).
    var originValuesData: Data? = nil
    /// Nachprüfung 28.12. (K9): Zeitzone, in der `date` gilt (`TimeZone.identifier`). Nach einer Reise setzt `MealZones` die
    /// Uhrzeit um, damit Kalendertag und Uhrzeit bleiben. Leer = älterer Eintrag, wird beim nächsten Öffnen gestempelt.
    var zoneID: String = ""

    init(date: Date = .now, name: String, kcal: Double, protein: Double, carbs: Double = 0, fat: Double = 0, confidence: String = "manual", photo: Data? = nil, items: [MealItem] = [],
         origin: Origin? = nil, kcalLow: Double = 0, kcalHigh: Double = 0, proteinLow: Double = 0, proteinHigh: Double = 0) {
        self.source = origin?.rawValue ?? ""
        self.kcalLow = kcalLow
        self.kcalHigh = kcalHigh
        self.proteinLow = proteinLow
        self.proteinHigh = proteinHigh
        self.date = date
        self.name = name
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.confidence = confidence
        self.photo = photo
        self.itemsData = try? JSONEncoder().encode(items)
        self.zoneID = TimeZone.current.identifier
    }

    var items: [MealItem] {
        guard let itemsData else { return [] }
        return (try? JSONDecoder().decode([MealItem].self, from: itemsData)) ?? []
    }
}

/// Woher eine Zahl kommt und wie sicher sie ist. Dieselbe Regel gilt im Ergebnis, auf „Heute“, im Tagebuch,
/// im Wochenrückblick und in der Tabelle (Lehre aus den Prüfungen von Wiederwert und Rotstift: ein unsicherer
/// Wert darf in keiner Folgeansicht wie ein sicherer aussehen).
extension Meal {
    enum Origin: String, CaseIterable {
        /// KI-Schätzung aus dem Foto.
        case photo
        /// KI-Schätzung aus einer Beschreibung.
        case text
        /// Nährwerte von der Packung (Open Food Facts), mit der Menge auf dem iPhone gerechnet.
        case package
        /// Feste GainPlate-Liste (Extras, Auffüll-Ideen, Wochenplan).
        case list
        /// Eigene Zahl des Nutzers.
        case own
        /// Eigenes Gericht aus Zutaten (Packungswerte oder eigene Zahlen), auf dem iPhone gerechnet.
        case recipe
        /// Vom Nährwert-Etikett per Texterkennung gelesen (auf dem iPhone); Lesefehler möglich, daher eigene Herkunft.
        case label
    }

    var origin: Origin {
        if let o = Origin(rawValue: source) { return o }
        // Ältere Einträge ohne Herkunft: aus Stufe und Foto ableiten.
        guard confidence != "manual" else { return .list }
        return photo != nil ? .photo : .text
    }

    /// Schätzung der KI, die der Nutzer nicht selbst bestätigt hat: wird überall mit „ca.“ gezeigt (Spanne nur intern).
    var isEstimate: Bool { (origin == .photo || origin == .text) && !confirmed }

    /// Spanne in kcal; bei sicheren Werten beide Enden gleich.
    var kcalSpan: (low: Double, high: Double) {
        guard isEstimate else { return (kcal, kcal) }
        if kcalHigh > kcalLow, kcalLow > 0 { return (kcalLow, kcalHigh) }
        return MealEstimate.range(kcal: kcal, confidence: Confidence(confidence), mixedDish: false)
    }

    /// „ca. 750 kcal“ bei einer Schätzung, sonst „750 kcal“ (Entscheidung Niels 2.12.2026: eine Zahl mit
    /// Circa-Hinweis). Die Spanne bleibt gespeichert (`kcalSpan`) und zählt weiter für „erreicht“.
    var kcalText: String {
        ApproxDisplay.kcalText(kcal, estimate: isEstimate)
    }

    /// Spanne des Eiweißes in g, gleiche Regel wie bei den Kalorien; bei sicheren Werten beide Enden gleich.
    /// Ältere Einträge ohne gespeicherte Spanne: aus der Stufe berechnet, wie `kcalSpan`.
    var proteinSpan: (low: Double, high: Double) {
        guard isEstimate else { return (protein, protein) }
        if proteinHigh > 0, proteinHigh >= proteinLow { return (proteinLow, proteinHigh) }
        return MealEstimate.proteinRange(protein: protein, confidence: Confidence(confidence), mixedDish: false)
    }

    /// Eiweiß ist geschätzt (Spanne hat zwei verschiedene Enden). Eigene Zahl des Nutzers: nein.
    var proteinIsEstimate: Bool {
        let span = proteinSpan
        return span.high > span.low
    }

    /// „ca. 50 g“ bei einer Schätzung, sonst „52 g“ (für Einzelansicht und Teilen).
    var proteinText: String {
        if missingMacros.contains(.protein) { return T("gp408.na.short") }
        return ApproxDisplay.gramsText(protein, estimate: proteinIsEstimate)
    }

    /// Sicherheit des geschätzten Eiweißes: die gespeicherte eigene Stufe, nie höher als die der Kalorien; ohne
    /// gespeicherte Stufe die der Kalorien (wie vor Rezept-Fassung 6).
    var proteinLevel: Confidence {
        let kcalLevel = Confidence(confidence)
        guard !proteinConfidence.isEmpty else { return kcalLevel }
        let own = Confidence(proteinConfidence)
        return own.level <= kcalLevel.level ? own : kcalLevel
    }

    /// Für Zeilen: gleiche Form wie die Kalorien daneben, also „ca. 50 g“ bei einer Schätzung, sonst „52 g“.
    var proteinCompact: String { proteinText }

    /// Kurze Herkunft für Zeilen und Tabelle, z. B. „KI-Schätzung vom Foto · mittel“.
    var originText: String {
        if confirmed { return T("origin.confirmed") }
        switch origin {
        // Ohne Sicherheitsstufe (Prüfer 2.12.2026): nur „Sehr grobe Schätzung“ steht dabei, wenn sie zutrifft.
        case .photo:
            return T("gp2.origin.photo")
        case .text:
            if let note = estimateLevelNote { return T("origin.text", note) }
            return T("gp2.origin.text")
        case .package: return T("origin.package")
        case .list: return T("origin.list")
        case .own: return T("origin.own")
        case .recipe: return T("origin.recipe")
        case .label: return T("origin.label")
        }
    }

    /// Herkunft eines einzelnen Werts (G-A7): Kalorien und Eiweiß können verschieden herkommen, z. B. Kalorien
    /// selbst eingetragen, Eiweiß noch vom Foto geschätzt.
    enum ValueOrigin: String {
        case photoEstimate, textEstimate, package, label, list, own, confirmed, recipe

        /// Kurz für Zeilen: „Foto-Schätzung“, „Etikett“, „Liste“, „eigener Wert“ …
        var short: String { T("origin.short.\(rawValue)") }
    }

    private var baseValueOrigin: ValueOrigin {
        switch origin {
        case .photo: return .photoEstimate
        case .text: return .textEstimate
        case .package: return .package
        case .label: return .label
        case .list: return .list
        case .own: return .own
        case .recipe: return .recipe
        }
    }

    /// Woher die Kalorienzahl kommt. Selbst geändert: bestätigt.
    var kcalOrigin: ValueOrigin { confirmed ? .confirmed : baseValueOrigin }

    /// Woher die Eiweißzahl kommt. Bestätigte Kalorien machen die ganze Mahlzeit fest (bestätigt); bei einer Schätzung
    /// mit gleichen Enden der gespeicherten Spanne hat der Nutzer das Eiweiß selbst eingetragen (eigener Wert).
    var proteinOrigin: ValueOrigin {
        if confirmed { return .confirmed }
        if (origin == .photo || origin == .text) && proteinHigh > 0 && proteinLow == proteinHigh { return .own }
        return baseValueOrigin
    }

    /// Kurze Herkunft je Wert für Zeilen im Tagebuch und auf „Heute“: „Foto-Schätzung · mittel“, „Etikett“,
    /// oder bei verschiedener Herkunft „kcal: eigener Wert · Eiweiß: Foto-Schätzung“.
    var originShort: String {
        let kcal = kcalOrigin
        let protein = proteinOrigin
        guard kcal == protein else { return T("origin.short.split", kcal.short, protein.short) }
        if isEstimate, let note = estimateLevelNote { return T("origin.short.withLevel", kcal.short, note) }
        return kcal.short
    }

    /// Fotos tragen den Zusatz nicht mehr (Entscheidung des Inhabers 28.12.2026: eine klare Zahl); die Herkunft „Foto“ bleibt.
    /// Zusatz zur Herkunft einer Schätzung: nur „Sehr grobe Schätzung“ bei niedriger Stufe, sonst nichts. „Recht
    /// sicher“ und „Mittel sicher“ stehen an reinen Schätzungen nicht mehr (Prüfer 2.12.2026, Punkt 1).
    var estimateLevelNote: String? {
        guard isEstimate, origin != .photo else { return nil }
        return ApproxDisplay.levelNote(Confidence(confidence))
    }

    /// Eiweiß einer Schätzung ist sehr grob, die Kalorien aber nicht: eigene Zeile in der Einzelansicht.
    var proteinVeryRoughAlone: Bool {
        guard isEstimate, origin != .photo, proteinIsEstimate else { return false }
        return ApproxDisplay.isVeryRough(proteinLevel) && !ApproxDisplay.isVeryRough(Confidence(confidence))
    }

    var originSymbol: String {
        if confirmed { return "person.fill.checkmark" }
        switch origin {
        case .photo: return "camera"
        case .text: return "text.bubble"
        case .package: return "barcode"
        case .list: return "function"
        case .own: return "person.fill"
        case .recipe: return "frying.pan"
        case .label: return "text.viewfinder"
        }
    }
}

/// Ein Gewichtseintrag.
@Model
final class WeightEntry {
    var date: Date = Date()
    var kg: Double = 0
    /// Herkunft: leer = selbst eingetragen, „health“ = aus Apple Health übernommen (`HealthSync`). Eigene Einträge
    /// gehen vor: An einem Tag mit eigener Wiegung wird nichts übernommen.
    var source: String = ""

    init(date: Date = .now, kg: Double) {
        self.date = date
        self.kg = kg
    }
}

/// Antwort der KI (Format ist im Proxy unter recipes/gainplate.ts festgelegt).
struct MealAnalysis: Codable, Equatable {
    var isFood: Bool
    var mealName: String
    var items: [MealItem]
    var total: Nutrients
    var confidence: String
    var gainTip: String
    var note: String
    /// Gemischtes Gericht (Eintopf, Auflauf, Soße darüber): Zutaten schwer zu trennen, Spanne wird breiter.
    var mixedDish: Bool
    /// Wie wahrscheinlich unsichtbares Fett (Öl, Butter, Soße) dabei ist: "unlikely", "possible", "likely".
    var hiddenFat: String
    /// Ein kurzer Grund für die Sicherheitsstufe ("Portion gut erkennbar, Soße verdeckt den Reis").
    var confidenceReason: String
    /// Die eine Rückfrage laut KI: "portion", "plate", "fat" oder "none"; fehlt bei älteren Antworten (dann `nil`).
    var mainUncertainty: String?
    /// Größenbezug, an dem die KI die Menge gemessen hat (Gabel, Hand, Tellerrand, Verpackung); leer, wenn keiner.
    var sizeAnchor: String?
    /// Portionen eines Rezepts (80, Art „recipe“); beim Teller 1. Fehlt bei älteren Antworten (dann `nil`).
    var servings: Double?
    /// Eigene Sicherheit fürs Eiweiß (Rezept-Fassung 6), nie höher als `confidence`. Fehlt bei älteren Antworten.
    var proteinConfidence: String?
    /// Ist die Menge auf dem Foto zu sehen (Rezept-Fassung 6)? `false`: verdeckt, tiefe Schüssel, Tellergröße unklar.
    var amountVisible: Bool?

    enum CodingKeys: String, CodingKey {
        case isFood = "is_food", mealName = "meal_name", items, total, confidence, gainTip = "gain_tip", note
        case mixedDish = "mixed_dish", hiddenFat = "hidden_fat", confidenceReason = "confidence_reason"
        case mainUncertainty = "main_uncertainty", sizeAnchor = "size_anchor", servings
        case proteinConfidence = "protein_confidence", amountVisible = "amount_visible"
    }

    init(isFood: Bool, mealName: String, items: [MealItem], total: Nutrients, confidence: String,
         gainTip: String, note: String, mixedDish: Bool = false, hiddenFat: String = "possible", confidenceReason: String = "",
         mainUncertainty: String? = nil, sizeAnchor: String? = nil, servings: Double? = nil,
         proteinConfidence: String? = nil, amountVisible: Bool? = nil) {
        self.isFood = isFood
        self.mealName = mealName
        self.items = items
        self.total = total
        self.confidence = confidence
        self.gainTip = gainTip
        self.note = note
        self.mixedDish = mixedDish
        self.hiddenFat = hiddenFat
        self.confidenceReason = confidenceReason
        self.mainUncertainty = mainUncertainty
        self.sizeAnchor = sizeAnchor
        self.servings = servings
        self.proteinConfidence = proteinConfidence
        self.amountVisible = amountVisible
    }

    /// Neue Felder sind optional, damit ältere gespeicherte Antworten und das Demo-Ergebnis weiter lesbar sind.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isFood = try c.decode(Bool.self, forKey: .isFood)
        mealName = try c.decodeIfPresent(String.self, forKey: .mealName) ?? ""
        items = try c.decodeIfPresent([MealItem].self, forKey: .items) ?? []
        total = try c.decodeIfPresent(Nutrients.self, forKey: .total) ?? .zero
        confidence = try c.decodeIfPresent(String.self, forKey: .confidence) ?? "low"
        gainTip = try c.decodeIfPresent(String.self, forKey: .gainTip) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        mixedDish = try c.decodeIfPresent(Bool.self, forKey: .mixedDish) ?? false
        hiddenFat = try c.decodeIfPresent(String.self, forKey: .hiddenFat) ?? "possible"
        confidenceReason = try c.decodeIfPresent(String.self, forKey: .confidenceReason) ?? ""
        mainUncertainty = try c.decodeIfPresent(String.self, forKey: .mainUncertainty)
        sizeAnchor = try c.decodeIfPresent(String.self, forKey: .sizeAnchor)
        servings = try c.decodeIfPresent(Double.self, forKey: .servings)
        proteinConfidence = try c.decodeIfPresent(String.self, forKey: .proteinConfidence)
        amountVisible = try c.decodeIfPresent(Bool.self, forKey: .amountVisible)
    }
}

struct MealItem: Codable, Equatable, Identifiable {
    var id: String { name + String(grams) }
    var name: String
    var grams: Double
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    /// Angenommene Menge in Alltagsworten („ca. 1 Tasse gekocht“); fehlt bei älteren Antworten und eigenen Einträgen.
    var household: String? = nil
    /// Weitere Nährwerte dieser Zutat für ihre Menge (nur aus der Datenbank); fehlt bei KI-Antworten und eigenen Zahlen.
    var micros: [String: Double]? = nil
    /// Nachprüfung 28.12. (K4): Nährwerte ohne Angabe (`SurfaceMacro.rawValue`); nil = alle bekannt.
    var missing: [String]? = nil

    enum CodingKeys: String, CodingKey {
        case name, grams, kcal, protein = "protein_g", carbs = "carbs_g", fat = "fat_g", household = "household_measure"
        case micros, missing
    }
}

struct Nutrients: Codable, Equatable {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    enum CodingKeys: String, CodingKey {
        case kcal, protein = "protein_g", carbs = "carbs_g", fat = "fat_g"
    }

    static let zero = Nutrients(kcal: 0, protein: 0, carbs: 0, fat: 0)
}

extension Array where Element == Meal {
    var totals: Nutrients {
        reduce(into: Nutrients.zero) { sum, meal in
            sum.kcal += meal.kcal
            sum.protein += meal.protein
            sum.carbs += meal.carbs
            sum.fat += meal.fat
        }
    }

    /// Summe der Spannen: Wie viel ist sicher gezählt, wie weit kann der Tag danebenliegen?
    var kcalSpan: (low: Double, high: Double) {
        reduce(into: (low: 0.0, high: 0.0)) { sum, meal in
            let s = meal.kcalSpan
            sum.low += s.low
            sum.high += s.high
        }
    }

    /// Summe der Eiweiß-Spannen, gleiche Rechnung wie bei den Kalorien.
    var proteinSpan: (low: Double, high: Double) {
        reduce(into: (low: 0.0, high: 0.0)) { sum, meal in
            let s = meal.proteinSpan
            sum.low += s.low
            sum.high += s.high
        }
    }

    /// Mindestens ein geschätzter Eiweißwert dabei: Eiweiß-Summen mit „ca.“ zeigen.
    var hasProteinEstimates: Bool { contains(where: \.proteinIsEstimate) }

    /// Mindestens eine unbestätigte KI-Schätzung dabei: Summen werden mit „ca.“ gezeigt.
    var hasEstimates: Bool { contains(where: \.isEstimate) }

    /// Summe der Kalorien als Text: mit einer Schätzung darin „ca. 1.850 kcal“ (gerundet), sonst die feste Zahl.
    var kcalTotalText: String {
        ApproxDisplay.kcalText(totals.kcal, estimate: hasEstimates)
    }

    /// Summe des Eiweißes als Text: mit einem geschätzten Eiweißwert darin „ca. 95 g“, sonst die feste Zahl.
    var proteinTotalText: String {
        ApproxDisplay.gramsText(totals.protein, estimate: hasProteinEstimates)
    }

    func on(_ day: Date, calendar: Calendar = .current) -> [Meal] {
        filter { calendar.isDate($0.date, inSameDayAs: day) }
    }
}

/// „Oft gegessen“: Mahlzeiten, die in den letzten 30 Tagen mindestens zweimal eingetragen wurden,
/// zum Eintragen mit einem Tipp (Vorlage MacroFactor/Yazio „Zuletzt und häufig“). Rechnet nur auf dem Gerät.
enum FrequentMeals {
    static let windowDays = 30
    static let minCount = 2

    /// Gibt je Gericht den Index des jüngsten Eintrags zurück, häufigste zuerst.
    static func pick(names: [String], dates: [Date], limit: Int = 6, now: Date = .now) -> [Int] {
        let start = now.addingTimeInterval(-Double(windowDays) * 86_400)
        var groups: [String: (count: Int, latest: Int)] = [:]
        for i in names.indices where dates[i] >= start && dates[i] <= now {
            let key = names[i].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !key.isEmpty else { continue }
            if let g = groups[key] {
                groups[key] = (g.count + 1, dates[i] > dates[g.latest] ? i : g.latest)
            } else {
                groups[key] = (1, i)
            }
        }
        return groups.values
            .filter { $0.count >= minCount }
            .sorted { $0.count != $1.count ? $0.count > $1.count : dates[$0.latest] > dates[$1.latest] }
            .prefix(limit)
            .map(\.latest)
    }
}

extension Array where Element == Meal {
    var frequent: [Meal] {
        // Nachgetragene Tagessummen sind keine Gerichte zum Wiederholen.
        let dishes = filter { !$0.isDaySummary }
        return FrequentMeals.pick(names: dishes.map(\.name), dates: dishes.map(\.date)).map { dishes[$0] }
    }
}

/// Körpermaße in cm (Vorlage BULKR „Measurements“, MacroFactor): zeigt, wo das Zunehmen ankommt. 0 = nicht gemessen.
/// Bleibt nur auf dem iPhone, geht nie an die KI. Die ersten vier Felder gab es von Anfang an; die weiteren Stellen
/// (Zeile 158 des Abgleichs) kamen am 30.11. dazu, alle mit 0 vorbelegt, damit ältere Messungen lesbar bleiben.
@Model
final class BodyMeasure {
    var date: Date = Date()
    /// Oberarm ohne Seite (ältere Messungen und wer nur einen Arm misst).
    var arm: Double = 0
    var chest: Double = 0
    var waist: Double = 0
    /// Oberschenkel ohne Seite (wie `arm`).
    var thigh: Double = 0
    var neck: Double = 0
    var shoulders: Double = 0
    var abdomen: Double = 0
    var hips: Double = 0
    var upperArmLeft: Double = 0
    var upperArmRight: Double = 0
    var forearmLeft: Double = 0
    var forearmRight: Double = 0
    var wrist: Double = 0
    var thighLeft: Double = 0
    var thighRight: Double = 0
    var calfLeft: Double = 0
    var calfRight: Double = 0
    // Paket P6 (Nr. 32): sieben weitere Stellen (zusammen 24, wie MacroFactor), mit 0 vorbelegt wie oben.
    var underChest: Double = 0
    var upperArmLeftFlexed: Double = 0
    var upperArmRightFlexed: Double = 0
    var upperAbdomen: Double = 0
    var lowerAbdomen: Double = 0
    var ankleLeft: Double = 0
    var ankleRight: Double = 0

    init(date: Date = .now, arm: Double = 0, chest: Double = 0, waist: Double = 0, thigh: Double = 0) {
        self.date = date
        self.arm = arm
        self.chest = chest
        self.waist = waist
        self.thigh = thigh
    }

    /// Wert einer Stelle in cm (0 = nicht gemessen).
    func value(_ part: MeasureChange.Part) -> Double {
        switch part {
        case .arm: return arm
        case .chest: return chest
        case .waist: return waist
        case .thigh: return thigh
        case .neck: return neck
        case .shoulders: return shoulders
        case .abdomen: return abdomen
        case .hips: return hips
        case .upperArmLeft: return upperArmLeft
        case .upperArmRight: return upperArmRight
        case .forearmLeft: return forearmLeft
        case .forearmRight: return forearmRight
        case .wrist: return wrist
        case .thighLeft: return thighLeft
        case .thighRight: return thighRight
        case .calfLeft: return calfLeft
        case .calfRight: return calfRight
        case .underChest: return underChest
        case .upperArmLeftFlexed: return upperArmLeftFlexed
        case .upperArmRightFlexed: return upperArmRightFlexed
        case .upperAbdomen: return upperAbdomen
        case .lowerAbdomen: return lowerAbdomen
        case .ankleLeft: return ankleLeft
        case .ankleRight: return ankleRight
        }
    }

    func set(_ part: MeasureChange.Part, _ cm: Double) {
        switch part {
        case .arm: arm = cm
        case .chest: chest = cm
        case .waist: waist = cm
        case .thigh: thigh = cm
        case .neck: neck = cm
        case .shoulders: shoulders = cm
        case .abdomen: abdomen = cm
        case .hips: hips = cm
        case .upperArmLeft: upperArmLeft = cm
        case .upperArmRight: upperArmRight = cm
        case .forearmLeft: forearmLeft = cm
        case .forearmRight: forearmRight = cm
        case .wrist: wrist = cm
        case .thighLeft: thighLeft = cm
        case .thighRight: thighRight = cm
        case .calfLeft: calfLeft = cm
        case .calfRight: calfRight = cm
        case .underChest: underChest = cm
        case .upperArmLeftFlexed: upperArmLeftFlexed = cm
        case .upperArmRightFlexed: upperArmRightFlexed = cm
        case .upperAbdomen: upperAbdomen = cm
        case .lowerAbdomen: lowerAbdomen = cm
        case .ankleLeft: ankleLeft = cm
        case .ankleRight: ankleRight = cm
        }
    }
}

/// Veränderung eines Maßes zwischen zwei Messungen, auf 0,5 cm gerundet. Nil, wenn eines fehlt.
enum MeasureChange {
    /// Alle Messstellen, von oben nach unten und nach Gruppe (`BodyData.swift`). Rohwerte sind fest (gespeichert in der
    /// Auswahl „verfolgte Maße“); Paket P6 (Nr. 32) hat sieben Stellen eingereiht, zusammen 24.
    enum Part: String, CaseIterable, Identifiable {
        case neck, shoulders, chest, underChest,
             arm, upperArmLeft, upperArmLeftFlexed, upperArmRight, upperArmRightFlexed, forearmLeft, forearmRight, wrist,
             upperAbdomen, waist, abdomen, lowerAbdomen, hips,
             thigh, thighLeft, thighRight, calfLeft, calfRight, ankleLeft, ankleRight

        var id: String { rawValue }
    }

    static func value(_ m: BodyMeasure, _ part: Part) -> Double { m.value(part) }

    static func diff(first: Double, last: Double) -> Double? {
        guard first > 0, last > 0 else { return nil }
        return ((last - first) * 2).rounded() / 2
    }
}
