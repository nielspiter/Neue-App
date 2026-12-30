import Foundation

/// Was iPhone und Apple Watch direkt miteinander austauschen (WatchConnectivity, Zeilen 188–193 des Abgleichs).
/// Kein Server: Die Werte gehen nur vom iPhone zur eigenen, gekoppelten Uhr und zurück.
/// Diese Datei gehört zur iPhone-App, zur Uhr-App und zu den Komplikationen; sie braucht nur Foundation.
///
/// Regeln wie im Widget: Schätzungen bleiben Spannen mit „≈“. Im Schutzfall (`calm`) schickt das iPhone kein Ziel und
/// keine Restzahl mit. GP-0164: Im Schutzfall und zahlenarm (`numberFree`) schickt es keine kcal, keine Tagessummen,
/// keine Gläserzahl, keine Mahlzeitnamen und keine Favoriten (`dataSparse()`); die Uhr zeigt dann nur, wie viele
/// Mahlzeiten heute eingetragen sind, und „Nochmal“ mit Uhrzeit.
struct WatchDaySnapshot: Codable, Equatable {
    static let contextKey = "gain.watch.snapshot"
    /// Ablage auf der Uhr (App-Gruppe der Uhr), damit die Komplikationen dieselben Werte lesen.
    static let appGroup = "group.com.nielspiter.gainplate"
    static let storageKey = "gain.watch.snapshot"

    var day: Date
    var kcal: Double
    var kcalLow: Double
    var kcalHigh: Double
    var estimated: Bool
    var protein: Double
    var proteinLow: Double
    var proteinHigh: Double
    /// 0 im Schutzfall: kein Ziel auf der Uhr.
    var kcalTarget: Double
    var proteinTarget: Double
    var calm: Bool
    /// „kg“ oder „lb“, wie im Profil gewählt.
    var massUnit: String
    /// „kcal“ oder „kJ“, wie im Profil gewählt.
    var energyUnit: String
    /// Letzte eigene Wiegung in kg (nicht im Schutzfall bei Essstörung).
    var lastWeightKg: Double?
    var meals: [WatchMeal]
    var favorites: [WatchFavorite]
    /// Zahlenarm oder Schutzfall (Schutzprüfung der App, V3): die Uhr zeigt keine Kalorien und kein Gewicht.
    var numberFree: Bool = false
    /// Paket P7: Wasser ist auf dem iPhone eingeschaltet und darf gezeigt werden (nie im Schutzfall).
    var waterOn: Bool = false
    /// Paket P7: heute eingetragene Gläser (Stand des iPhones).
    var glasses: Int = 0
    /// Paket P7: Kennungen der Uhr-Gläser, die das iPhone heute schon gezählt hat. Die Uhr zählt nur ihre übrigen
    /// gesendeten Gläser dazu, damit nichts doppelt erscheint.
    var countedWaterIDs: [String] = []
    /// GP-0163: Zahlen in den Komplikationen, nur nach Wahl wie auf dem Sperrbildschirm des iPhones (Schalter „Zahlen auf
    /// dem Sperrbildschirm“) und nie zahlenarm oder im Schutzfall. Fehlt der Wert (ältere iPhone-App): ohne Zahlen.
    var lockNumbers: Bool = false

    init(day: Date, kcal: Double, kcalLow: Double, kcalHigh: Double, estimated: Bool, protein: Double, proteinLow: Double,
         proteinHigh: Double, kcalTarget: Double, proteinTarget: Double, calm: Bool, massUnit: String = "kg",
         energyUnit: String = "kcal", lastWeightKg: Double? = nil, meals: [WatchMeal] = [], favorites: [WatchFavorite] = [],
         numberFree: Bool = false, waterOn: Bool = false, glasses: Int = 0, countedWaterIDs: [String] = [],
         lockNumbers: Bool = false) {
        self.day = day
        self.kcal = kcal
        self.kcalLow = kcalLow
        self.kcalHigh = kcalHigh
        self.estimated = estimated
        self.protein = protein
        self.proteinLow = proteinLow
        self.proteinHigh = proteinHigh
        self.kcalTarget = kcalTarget
        self.proteinTarget = proteinTarget
        self.calm = calm
        self.massUnit = massUnit
        self.energyUnit = energyUnit
        self.lastWeightKg = lastWeightKg
        self.meals = meals
        self.favorites = favorites
        self.numberFree = numberFree
        self.waterOn = waterOn
        self.glasses = glasses
        self.countedWaterIDs = countedWaterIDs
        self.lockNumbers = lockNumbers
    }

    private enum CodingKeys: String, CodingKey {
        case day, kcal, kcalLow, kcalHigh, estimated, protein, proteinLow, proteinHigh, kcalTarget, proteinTarget, calm,
             massUnit, energyUnit, lastWeightKg, meals, favorites, numberFree, waterOn, glasses, countedWaterIDs,
             lockNumbers
    }

    /// Fehlende Felder (andere App-Version auf iPhone oder Uhr) mit sicheren Werten füllen; im Zweifel Schutzfall.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        day = try c.decode(Date.self, forKey: .day)
        kcal = try c.decodeIfPresent(Double.self, forKey: .kcal) ?? 0
        kcalLow = try c.decodeIfPresent(Double.self, forKey: .kcalLow) ?? kcal
        kcalHigh = try c.decodeIfPresent(Double.self, forKey: .kcalHigh) ?? kcal
        estimated = try c.decodeIfPresent(Bool.self, forKey: .estimated) ?? false
        protein = try c.decodeIfPresent(Double.self, forKey: .protein) ?? 0
        proteinLow = try c.decodeIfPresent(Double.self, forKey: .proteinLow) ?? protein
        proteinHigh = try c.decodeIfPresent(Double.self, forKey: .proteinHigh) ?? protein
        calm = try c.decodeIfPresent(Bool.self, forKey: .calm) ?? true
        let storedKcalTarget = try c.decodeIfPresent(Double.self, forKey: .kcalTarget) ?? 0
        let storedProteinTarget = try c.decodeIfPresent(Double.self, forKey: .proteinTarget) ?? 0
        kcalTarget = calm ? 0 : storedKcalTarget
        proteinTarget = calm ? 0 : storedProteinTarget
        massUnit = try c.decodeIfPresent(String.self, forKey: .massUnit) ?? "kg"
        energyUnit = try c.decodeIfPresent(String.self, forKey: .energyUnit) ?? "kcal"
        lastWeightKg = try c.decodeIfPresent(Double.self, forKey: .lastWeightKg)
        meals = (try? c.decodeIfPresent([WatchMeal].self, forKey: .meals)) ?? []
        favorites = (try? c.decodeIfPresent([WatchFavorite].self, forKey: .favorites)) ?? []
        // GP-0166: Ältere iPhone-App ohne Merker: im Zweifel Schutz, also ohne Zahlen, Namen und Zahleneingabe.
        numberFree = try c.decodeIfPresent(Bool.self, forKey: .numberFree) ?? true
        // Paket P7: ältere iPhone-App ohne Wasser-Angaben → kein Wasser auf der Uhr.
        waterOn = try c.decodeIfPresent(Bool.self, forKey: .waterOn) ?? false
        glasses = max(try c.decodeIfPresent(Int.self, forKey: .glasses) ?? 0, 0)
        countedWaterIDs = (try? c.decodeIfPresent([String].self, forKey: .countedWaterIDs)) ?? []
        lockNumbers = try c.decodeIfPresent(Bool.self, forKey: .lockNumbers) ?? false
    }

    /// GP-0163: Zeigen die Komplikationen Zahlen? Das Zifferblatt ist wie ein Sperrbildschirm immer mitlesbar: nur mit
    /// dem Schalter „Zahlen auf dem Sperrbildschirm“, nie zahlenarm oder im Schutzfall. GP-0166: auch nie bei `calm`.
    var complicationShowsNumbers: Bool { lockNumbers && !isGuarded }

    /// GP-0166: Tageskarte der Uhr mit kcal und Eiweiß nur ohne Schutz (zahlenarm, Schutzfall, `calm`).
    var showsDayNumbers: Bool { !isGuarded }

    /// GP-0166: Schutz auf der Uhr: zahlenarm, Schutzfall oder ruhiger Zustand (`calm`). Fehlt ein Merker (ältere
    /// iPhone-App), gilt er beim Lesen als gesetzt; im Zweifel also Schutz.
    var isGuarded: Bool { numberFree || calm }

    /// GP-0164: Mahlzeitnamen („Nochmal“, Favoriten) auf der Uhr. Im Schutzfall und zahlenarm vorerst ausgeblendet,
    /// wie bei den Widgets (GP-0163); die Uhr prüft das selbst, auch wenn eine ältere iPhone-App noch Namen schickt.
    /// GP-0166: auch bei `calm`.
    var showsMealNames: Bool { !isGuarded }
    /// GP-0164: Favoriten nur mit Namen, sonst wären sie nicht zu unterscheiden.
    var showsFavorites: Bool { !isGuarded }
    /// GP-0164: Gläserzahl („Heute 3 Gläser“) nie zahlenarm oder im Schutzfall; „+1 Glas“ bleibt. GP-0166: auch bei `calm`.
    var showsGlassCount: Bool { !isGuarded }
    /// GP-0166: Eigene Zahlen eingeben (kcal-Schnellwert, Gewicht) nur ohne Schutz; im Schutzfall gar nicht erst anbieten.
    var showsNumberEntry: Bool { !isGuarded }

    /// GP-0164: Was die Uhr im Schutzfall und zahlenarm nicht zeigt, gar nicht erst schicken. Es bleiben Tag, Einheiten,
    /// Schutz-Merker und je heutige Mahlzeit nur Kennung und Uhrzeit (für die Zahl der Mahlzeiten und „Nochmal“).
    /// Ohne Schutz unverändert. Alle Felder bleiben im Format, damit ältere Uhr-Versionen weiter lesen können.
    func dataSparse() -> WatchDaySnapshot {
        guard numberFree else { return self }
        var out: WatchDaySnapshot = self
        out.kcal = 0; out.kcalLow = 0; out.kcalHigh = 0; out.estimated = false
        out.protein = 0; out.proteinLow = 0; out.proteinHigh = 0
        out.kcalTarget = 0; out.proteinTarget = 0
        out.lastWeightKg = nil
        out.meals = meals.map { WatchMeal(id: $0.id, name: "", date: $0.date, kcal: 0, low: 0, high: 0) }
        out.favorites = []
        out.glasses = 0
        out.countedWaterIDs = []
        out.lockNumbers = false
        return out
    }

    var hasRange: Bool { estimated && kcalHigh > kcalLow }
    var proteinHasRange: Bool { estimated && proteinHigh > proteinLow }
    /// Ziel gilt erst als erreicht, wenn auch das untere Ende reicht (gleiche Regel wie im Widget). Nie im Schutzfall.
    var reached: Bool { !calm && kcalTarget > 0 && (hasRange ? kcalLow : kcal) >= kcalTarget }
    var remaining: Double { calm ? 0 : max(kcalTarget - kcal, 0) }

    /// Werte von gestern: Gegessenes beginnt bei null, das Ziel bleibt.
    func current(now: Date = Date(), calendar: Calendar = WatchDays.calendar) -> WatchDaySnapshot {
        guard !calendar.isDate(day, inSameDayAs: now) else { return self }
        var fresh = self
        fresh.day = calendar.startOfDay(for: now)
        fresh.kcal = 0; fresh.kcalLow = 0; fresh.kcalHigh = 0; fresh.estimated = false
        fresh.protein = 0; fresh.proteinLow = 0; fresh.proteinHigh = 0
        fresh.meals = []
        fresh.glasses = 0
        fresh.countedWaterIDs = []
        return fresh
    }

    // MARK: Übertragen und Ablegen

    func encoded() -> Data? { try? JSONEncoder().encode(self) }

    static func decode(_ data: Data?) -> WatchDaySnapshot? {
        guard let data else { return nil }
        return try? JSONDecoder().decode(WatchDaySnapshot.self, from: data)
    }

    /// Für `updateApplicationContext` (nur Eigenschaftslisten-Werte: hier ein Datenblock).
    var context: [String: Any] { encoded().map { [Self.contextKey: $0] } ?? [:] }

    static func from(context: [String: Any]) -> WatchDaySnapshot? { decode(context[contextKey] as? Data) }
}

/// Eine heutige Mahlzeit für den Tagesverlauf auf der Uhr.
struct WatchMeal: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var date: Date
    var kcal: Double
    var low: Double
    var high: Double

    var hasRange: Bool { high > low }
}

/// Ein Favorit zum Eintragen auf der Uhr (Portion wählbar).
struct WatchFavorite: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var kcal: Double
    var low: Double
    var high: Double
    var protein: Double

    var hasRange: Bool { high > low }
}

/// Was die Uhr ans iPhone schickt (`transferUserInfo`, kommt auch an, wenn das iPhone gerade nicht erreichbar ist).
/// Das iPhone legt daraus eine Mahlzeit oder eine Wiegung an. Kein Server.
struct WatchEntry: Codable, Equatable, Identifiable {
    static let userInfoKey = "gain.watch.entry"

    enum Kind: String, Codable {
        /// Eigene Zahl in kcal (Schnellwert).
        case quickKcal
        /// Wiegung in kg.
        case weight
        /// Favorit mit Portionsfaktor (`refID` = Favoriten-Schlüssel).
        case favorite
        /// Heutige Mahlzeit noch einmal, mit Portionsfaktor (`refID` = Kennung der Mahlzeit).
        case repeatMeal
        /// Paket P7: ein Glas Wasser (`value` = Zahl der Gläser, 1).
        case water
        /// Paket P7: auf der Uhr diktierte Beschreibung einer Mahlzeit (`text`). Das iPhone schätzt sie wie eine
        /// getippte Beschreibung, erst wenn GainPlate dort offen ist; die Uhr sendet nichts ins Netz.
        case voiceText
    }

    /// Längste Beschreibung, wie beim Beschreiben auf dem iPhone.
    static let maxTextLength = 200

    var id: String
    var kind: Kind
    /// kcal bei `quickKcal`, kg bei `weight`, sonst 0.
    var value: Double
    var refID: String?
    /// Portion: 1 = wie gemerkt, 0,5 = halbe, 2 = doppelte.
    var factor: Double
    var date: Date
    /// Paket P7: diktierter Text bei `voiceText`, sonst nil.
    var text: String?

    init(id: String = UUID().uuidString, kind: Kind, value: Double = 0, refID: String? = nil, factor: Double = 1, date: Date = Date(),
         text: String? = nil) {
        self.id = id
        self.kind = kind
        self.value = value
        self.refID = refID
        self.factor = factor
        self.date = date
        self.text = text
    }

    /// Paket P7: Beschreibung von der Uhr, gekürzt und ohne Leerraum an den Enden. Leer bei zu kurzem Text.
    static func cleanedText(_ raw: String) -> String {
        let trimmed: String = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else { return "" }
        return String(trimmed.prefix(maxTextLength))
    }

    /// Paket P7: Eintrag „Essen per Sprache“; nil, wenn der Text zu kurz ist.
    static func voice(_ raw: String, date: Date = Date()) -> WatchEntry? {
        let text: String = cleanedText(raw)
        guard !text.isEmpty else { return nil }
        return WatchEntry(kind: .voiceText, date: date, text: text)
    }

    var userInfo: [String: Any] { (try? JSONEncoder().encode(self)).map { [Self.userInfoKey: $0] } ?? [:] }

    static func from(userInfo: [String: Any]) -> WatchEntry? {
        guard let data = userInfo[userInfoKey] as? Data else { return nil }
        return try? JSONDecoder().decode(WatchEntry.self, from: data)
    }

    /// Plausible Werte: keine Null, keine Tippfehler mit fünf Stellen, Portion zwischen ¼ und 4.
    var isPlausible: Bool {
        guard factor >= 0.25, factor <= 4 else { return false }
        switch kind {
        case .quickKcal: return value > 0 && value <= 5000
        case .weight: return value >= 25 && value <= 350
        case .favorite, .repeatMeal: return !(refID ?? "").isEmpty
        case .water: return value >= 1 && value <= 5
        case .voiceText:
            let raw: String = text ?? ""
            return !Self.cleanedText(raw).isEmpty && raw.count <= Self.maxTextLength * 2
        }
    }
}

/// Zahlen für Uhr und Komplikationen: „ca. 2.100“ bei Schätzungen, sonst „2.100“ (Entscheidung Niels 2.12.2026: eine
/// Zahl mit Circa-Hinweis statt einer Spanne). kJ, wenn im Profil gewählt.
enum WatchFormat {
    static let kJPerKcal = 4.184
    static let poundsPerKg = 2.204_622_621_8
    /// „ca.“ vor einer geschätzten Zahl (auf der Uhr ohne eigene Übersetzung, in DE und EN verständlich).
    static let approxPrefix = "ca. "

    static func whole(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0))) }

    static func energy(_ kcal: Double, unit: String) -> Double { unit == "kJ" ? kcal * kJPerKcal : kcal }

    /// Gleiche Rundung wie `ApproxDisplay` in der App (die Uhr hat die Datei nicht): ab 300 kcal auf 50, darunter
    /// auf 25; Eiweiß auf 5 g.
    static func roundedKcal(_ kcal: Double) -> Double {
        let v: Double = max(kcal, 0)
        let step: Double = v >= 300 ? 50 : 25
        return (v / step).rounded() * step
    }

    static func roundedProtein(_ grams: Double) -> Double {
        let g: Double = max(grams, 0)
        return (g / 5).rounded() * 5
    }

    /// Geschätzte Energie: „ca. 2.100“ (in kJ umgerechnet, wenn gewählt).
    static func approxEnergy(_ kcal: Double, unit: String) -> String {
        approxPrefix + whole(energy(roundedKcal(kcal), unit: unit))
    }

    /// Gegessen: „ca. 2.100“ bei Schätzungen, sonst die gezählte Zahl.
    static func eaten(_ s: WatchDaySnapshot) -> String {
        guard s.hasRange else { return whole(energy(s.kcal, unit: s.energyUnit)) }
        return approxEnergy(s.kcal, unit: s.energyUnit)
    }

    /// Kurz für kleine Flächen, gleich wie `eaten`.
    static func eatenShort(_ s: WatchDaySnapshot) -> String {
        eaten(s)
    }

    static func protein(_ s: WatchDaySnapshot) -> String {
        guard s.proteinHasRange else { return whole(s.protein) }
        return approxPrefix + whole(roundedProtein(s.protein))
    }

    static func remaining(_ s: WatchDaySnapshot) -> String {
        guard s.hasRange else { return whole(energy(s.remaining, unit: s.energyUnit)) }
        return approxEnergy(s.remaining, unit: s.energyUnit)
    }

    static func meal(_ m: WatchMeal, unit: String) -> String {
        guard m.hasRange else { return whole(energy(m.kcal, unit: unit)) }
        return approxEnergy(m.kcal, unit: unit)
    }

    static func favorite(_ f: WatchFavorite, factor: Double, unit: String) -> String {
        guard f.hasRange else { return whole(energy(f.kcal * factor, unit: unit)) }
        return approxEnergy(f.kcal * factor, unit: unit)
    }

    static func mass(_ kg: Double, unit: String) -> String {
        let value = unit == "lb" ? kg * poundsPerKg : kg
        return value.formatted(.number.precision(.fractionLength(1)))
    }

    /// Eingetippte Zahl in kcal bzw. kg zurückrechnen.
    static func kcal(fromDisplay value: Double, unit: String) -> Double { unit == "kJ" ? value / kJPerKcal : value }
    static func kg(fromDisplay value: Double, unit: String) -> Double {
        let rounded = (value * 10).rounded() / 10
        return unit == "lb" ? rounded / poundsPerKg : rounded
    }
}

// MARK: - Paket P7: Wasser auf der Uhr

extension WatchDaySnapshot {
    /// Höchstens so viele Gläser je Tag (gleiche Grenze wie auf dem iPhone).
    static let maxGlasses = 40

    /// Gläser, wie die Uhr sie zeigt: Stand des iPhones plus die heute von der Uhr gesendeten Gläser, die das iPhone
    /// noch nicht gezählt hat (`countedWaterIDs`). So steht das Glas sofort da, auch wenn das iPhone gerade weit weg ist,
    /// und nichts zählt doppelt.
    func shownGlasses(sent: [WatchEntry], now: Date = Date(), calendar: Calendar = WatchDays.calendar) -> Int {
        let base: WatchDaySnapshot = current(now: now, calendar: calendar)
        let counted: Set<String> = Set(base.countedWaterIDs)
        let open: Int = sent.filter { entry in
            entry.kind == .water && calendar.isDate(entry.date, inSameDayAs: now) && !counted.contains(entry.id)
        }
        .reduce(0) { $0 + max(Int($1.value.rounded()), 0) }
        return min(base.glasses + open, Self.maxGlasses)
    }
}

/// GP-0388: Die Uhr rechnet Tage wie die iPhone-App (`Calendar.app`) immer im gregorianischen Kalender.
enum WatchDays {
    static var calendar: Calendar {
        let device: Calendar = .current
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }
}
