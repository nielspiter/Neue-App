import Foundation
import SwiftData
import CryptoKit
import CommonCrypto
import Security
import UniformTypeIdentifiers

// Verschlüsselte Sicherung (Pflichtpunkt G-28): alles, was GainPlate auf dem iPhone speichert, in einer Datei, die nur
// mit dem eigenen Passwort lesbar ist. Gedacht für ein neues iPhone oder eine Neuinstallation, ohne Konto und ohne
// Server. Getrennt vom lesbaren Export (CSV in `Export.swift`). Rechenteile ohne Ansicht, damit Tests sie prüfen.

/// Alle gespeicherten Arten von Einträgen. Eine Liste für den Speicher der App (`GainPlateApp`) und die Sicherung:
/// Kommt eine Art dazu, prüft `BackupTests`, dass die Sicherung sie mitnimmt.
enum GainPlateStore {
    static let modelTypes: [any PersistentModel.Type] = [
        Meal.self, WeightEntry.self, BodyMeasure.self, ProgressPhoto.self, OwnDish.self, FavoriteMeal.self,
        BodyFatEntry.self, CycleDay.self, OwnFood.self, PlannedMeal.self, ReplacedMeal.self, ProductCorrection.self,
        // Paket P4: Bewegung (`Exercise.swift`).
        ExerciseEntry.self
    ]

    /// „Alle Daten löschen“: jede gespeicherte Art aus `modelTypes`, damit keine neue Art vergessen wird.
    /// Ganz oder gar nicht; `false`: Es ging nicht, alles ist noch da. `save` ist nur für Tests austauschbar.
    @discardableResult
    static func deleteAll(in context: ModelContext, save: (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        do {
            for type in modelTypes { try delete(type, in: context) }
            try save(context)
            return true
        } catch {
            context.rollback()
            return false
        }
    }

    private static func delete<M: PersistentModel>(_ type: M.Type, in context: ModelContext) throws {
        try context.deleteEach(type)
    }
}

extension UTType {
    /// Dateiart der Sicherung (`.gainplate-backup`), in `project.yml` angemeldet.
    static let gainplateBackup = UTType(exportedAs: "com.nielspiter.gainplate.backup", conformingTo: .data)
}

enum BackupError: Error, Equatable {
    /// Keine GainPlate-Sicherung (falsche Datei oder abgeschnitten).
    case notABackup
    /// Mit einer neueren GainPlate erstellt; diese Fassung kann sie nicht lesen.
    case newerVersion
    /// Passwort falsch oder Datei verändert (die Prüfsumme der Verschlüsselung passt nicht).
    case wrongPassword
    /// Entschlüsselt, aber der Inhalt ist unlesbar.
    case damaged
    /// Passwort zu kurz.
    case weakPassword
    /// Sicherung in Ordnung, aber auf diesem iPhone ließ sie sich nicht ablegen (Speicher voll).
    case notSaved
    /// Ein Teil der Daten ließ sich nicht lesen. Eine Sicherung mit Lücken würde beim Einlesen das Fehlende löschen.
    case notReadable

    var message: String {
        switch self {
        case .notABackup: return T("bk9.error.notBackup")
        case .newerVersion: return T("bk9.error.newer")
        case .wrongPassword: return T("bk9.error.password")
        case .damaged: return T("bk9.error.damaged")
        case .weakPassword: return T("bk9.error.weak", BackupCrypto.minPasswordLength)
        case .notSaved: return T(Z2SaveGuard.bodyKey)
        case .notReadable: return T("bk9.error.notReadable")
        }
    }
}

/// Dateiformat, Fassung 1:
/// `GPBACKUP` (8 Byte) · Fassung (1 Byte) · Merker (1 Byte, Bit 0 = gepackt) · Runden (4 Byte, groß zuerst) ·
/// Salz (16 Byte) · AES-GCM (Nonce 12 Byte, verschlüsselter Inhalt, Prüfsumme 16 Byte).
/// Der Schlüssel entsteht mit PBKDF2-SHA256 aus Passwort und zufälligem Salz; der Kopf ist mit der Prüfsumme
/// verbunden, eine Änderung daran fällt beim Entschlüsseln auf.
enum BackupCrypto {
    static let magic = Data("GPBACKUP".utf8)
    static let version: UInt8 = 1
    static let defaultRounds: UInt32 = 310_000
    static let saltLength = 16
    static let headerLength = 8 + 1 + 1 + 4 + 16
    static let minPasswordLength = 8

    static func deriveKey(password: String, salt: Data, rounds: UInt32) -> SymmetricKey {
        var derived = [UInt8](repeating: 0, count: 32)
        let length = derived.count
        let passwordLength = password.utf8.count
        _ = salt.withUnsafeBytes { (saltBuffer: UnsafeRawBufferPointer) -> Int32 in
            CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), password, passwordLength,
                                 saltBuffer.bindMemory(to: UInt8.self).baseAddress, salt.count,
                                 CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), rounds, &derived, length)
        }
        return SymmetricKey(data: Data(derived))
    }

    static func seal(_ plain: Data, password: String, rounds: UInt32 = defaultRounds) throws -> Data {
        guard password.count >= minPasswordLength else { throw BackupError.weakPassword }
        var salt = Data(count: saltLength)
        let status = salt.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, saltLength, $0.baseAddress!) }
        if status != errSecSuccess { salt = Data((0..<saltLength).map { _ in UInt8.random(in: 0...255) }) }
        let packed = (try? (plain as NSData).compressed(using: .lzfse) as Data)
        var header = magic
        header.append(version)
        header.append(packed == nil ? 0 : 1)
        header.append(contentsOf: withUnsafeBytes(of: rounds.bigEndian) { Array($0) })
        header.append(salt)
        let key = deriveKey(password: password, salt: salt, rounds: rounds)
        let box = try AES.GCM.seal(packed ?? plain, using: key, authenticating: header)
        guard let combined = box.combined else { throw BackupError.damaged }
        return header + combined
    }

    static func open(_ file: Data, password: String) throws -> Data {
        let bytes = [UInt8](file)
        guard bytes.count > headerLength + 28, Data(bytes[0..<8]) == magic else { throw BackupError.notABackup }
        guard bytes[8] <= version else { throw BackupError.newerVersion }
        guard bytes[8] >= 1 else { throw BackupError.notABackup }
        let packed = bytes[9] & 1 == 1
        let rounds = bytes[10..<14].reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        guard rounds > 0 else { throw BackupError.notABackup }
        let salt = Data(bytes[14..<headerLength])
        let header = Data(bytes[0..<headerLength])
        let key = deriveKey(password: password, salt: salt, rounds: rounds)
        let plain: Data
        do {
            let box = try AES.GCM.SealedBox(combined: Data(bytes[headerLength...]))
            plain = try AES.GCM.open(box, using: key, authenticating: header)
        } catch {
            throw BackupError.wrongPassword
        }
        guard packed else { return plain }
        guard let unpacked = try? (plain as NSData).decompressed(using: .lzfse) as Data else { throw BackupError.damaged }
        return unpacked
    }
}

// MARK: Inhalt

/// Alles, was in der Sicherung steht. Neue Felder immer optional bzw. mit Vorgabe, damit ältere Sicherungen lesbar bleiben.
struct BackupPayload: Codable {
    static let currentFormat = 1

    var format: Int = BackupPayload.currentFormat
    var created: Date = Date()
    var appVersion: String = ""
    var meals: [MealRecord] = []
    var weights: [WeightRecord] = []
    var measures: [BodyMeasureRecord] = []
    var progressPhotos: [ProgressPhotoRecord] = []
    var ownDishes: [OwnDishRecord] = []
    var favorites: [FavoriteRecord] = []
    var bodyFat: [BodyFatRecord] = []
    var cycleDays: [CycleDayRecord] = []
    var ownFoods: [OwnFoodRecord] = []
    var plannedMeals: [PlannedMealRecord] = []
    /// Von einer Tagessumme ersetzte Einträge (Navigationskarte 4.1, V2): zählen nicht, bleiben aber erhalten.
    var replacedMeals: [ReplacedMealRecord] = []
    /// Eigene Berichtigungen von Strichcode-Werten (Entscheidung 2.12.2026): nur lokal, kommen mit der Sicherung mit.
    var productCorrections: [ProductCorrectionRecord] = []
    /// Paket P4: Bewegung (selbst eingetragen und aus Apple Health übernommen).
    var exercises: [ExerciseRecord] = []
    /// Einstellungen, Plan, Zielverlauf, Notizen … (Eigenschaftsliste aus `UserDefaults`, siehe `BackupSettings`).
    var settings: Data = Data()

    init() {}

    private enum CodingKeys: String, CodingKey {
        case format, created, appVersion, meals, weights, measures, progressPhotos, ownDishes, favorites, bodyFat,
             cycleDays, ownFoods, plannedMeals, replacedMeals, productCorrections, exercises, settings
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // Ohne Feld: Vorabfassung 0, wird in `BackupMigration` hochgesetzt.
        format = try c.decodeIfPresent(Int.self, forKey: .format) ?? 0
        created = try c.decodeIfPresent(Date.self, forKey: .created) ?? Date()
        appVersion = try c.decodeIfPresent(String.self, forKey: .appVersion) ?? ""
        meals = try c.decodeIfPresent([MealRecord].self, forKey: .meals) ?? []
        weights = try c.decodeIfPresent([WeightRecord].self, forKey: .weights) ?? []
        measures = try c.decodeIfPresent([BodyMeasureRecord].self, forKey: .measures) ?? []
        progressPhotos = try c.decodeIfPresent([ProgressPhotoRecord].self, forKey: .progressPhotos) ?? []
        ownDishes = try c.decodeIfPresent([OwnDishRecord].self, forKey: .ownDishes) ?? []
        favorites = try c.decodeIfPresent([FavoriteRecord].self, forKey: .favorites) ?? []
        bodyFat = try c.decodeIfPresent([BodyFatRecord].self, forKey: .bodyFat) ?? []
        cycleDays = try c.decodeIfPresent([CycleDayRecord].self, forKey: .cycleDays) ?? []
        ownFoods = try c.decodeIfPresent([OwnFoodRecord].self, forKey: .ownFoods) ?? []
        plannedMeals = try c.decodeIfPresent([PlannedMealRecord].self, forKey: .plannedMeals) ?? []
        replacedMeals = try c.decodeIfPresent([ReplacedMealRecord].self, forKey: .replacedMeals) ?? []
        productCorrections = try c.decodeIfPresent([ProductCorrectionRecord].self, forKey: .productCorrections) ?? []
        exercises = try c.decodeIfPresent([ExerciseRecord].self, forKey: .exercises) ?? []
        settings = try c.decodeIfPresent(Data.self, forKey: .settings) ?? Data()
    }

    /// Anzahl je Art, für die Bestätigung vor dem Einlesen und für Tests.
    var counts: [String: Int] {
        ["Meal": meals.count, "WeightEntry": weights.count, "BodyMeasure": measures.count,
         "ProgressPhoto": progressPhotos.count, "OwnDish": ownDishes.count, "FavoriteMeal": favorites.count,
         "BodyFatEntry": bodyFat.count, "CycleDay": cycleDays.count, "OwnFood": ownFoods.count,
         "PlannedMeal": plannedMeals.count, "ReplacedMeal": replacedMeals.count,
         "ProductCorrection": productCorrections.count, "ExerciseEntry": exercises.count]
    }
}

// Je gespeicherter Art ein Abbild mit denselben Feldnamen wie im Modell. Alle Felder optional: fehlt eines in einer
// älteren Sicherung, gilt die Vorgabe des Modells. `BackupTests` vergleicht die Feldnamen mit dem Speicher-Schema.

struct MealRecord: Codable {
    var id: UUID?
    var date: Date?
    var name: String?
    var kcal: Double?
    var protein: Double?
    var carbs: Double?
    var fat: Double?
    var confidence: String?
    var photo: Data?
    var itemsData: Data?
    var source: String?
    var kcalLow: Double?
    var kcalHigh: Double?
    var proteinLow: Double?
    var proteinHigh: Double?
    var confirmed: Bool?
    var isDaySummary: Bool?
    var isFastingDay: Bool?
    var microsData: Data?
    var amount: Double?
    var unit: String?
    var servedShare: Double?
    var slotID: String?
    var plateID: String?
    var proteinConfidence: String?
    /// D245: gemerkte Ursprungswerte (Zurücksetzen im Mahlzeit-Detail); in älteren Sicherungen nicht vorhanden.
    var originValuesData: Data?
    /// K9: Zeitzone des Eintrags; in älteren Sicherungen nicht vorhanden.
    var zoneID: String?

    init() {}

    init(_ m: Meal) {
        id = m.id; date = m.date; name = m.name; kcal = m.kcal; protein = m.protein; carbs = m.carbs; fat = m.fat
        confidence = m.confidence; photo = m.photo; itemsData = m.itemsData; source = m.source
        kcalLow = m.kcalLow; kcalHigh = m.kcalHigh; proteinLow = m.proteinLow; proteinHigh = m.proteinHigh
        confirmed = m.confirmed; isDaySummary = m.isDaySummary; isFastingDay = m.isFastingDay; microsData = m.microsData
        amount = m.amount; unit = m.unit; servedShare = m.servedShare; slotID = m.slotID; plateID = m.plateID
        proteinConfidence = m.proteinConfidence
        originValuesData = m.originValuesData
        zoneID = m.zoneID
    }

    func model() -> Meal {
        let m = Meal(date: date ?? Date(), name: name ?? "", kcal: kcal ?? 0, protein: protein ?? 0)
        m.id = id ?? UUID()
        m.carbs = carbs ?? 0
        m.fat = fat ?? 0
        m.confidence = confidence ?? "manual"
        m.photo = photo
        m.itemsData = itemsData
        m.source = source ?? ""
        m.kcalLow = kcalLow ?? 0
        m.kcalHigh = kcalHigh ?? 0
        m.proteinLow = proteinLow ?? 0
        m.proteinHigh = proteinHigh ?? 0
        m.confirmed = confirmed ?? false
        m.isDaySummary = isDaySummary ?? false
        m.isFastingDay = isFastingDay ?? false
        m.microsData = microsData
        m.amount = amount ?? 0
        m.unit = unit ?? ""
        m.servedShare = servedShare ?? 0
        m.slotID = slotID ?? ""
        m.plateID = plateID ?? ""
        m.proteinConfidence = proteinConfidence ?? ""
        m.originValuesData = originValuesData
        m.zoneID = zoneID ?? ""
        return m
    }
}

struct WeightRecord: Codable {
    var date: Date?
    var kg: Double?
    var source: String?

    init() {}
    init(_ w: WeightEntry) { date = w.date; kg = w.kg; source = w.source }

    func model() -> WeightEntry {
        let w = WeightEntry(date: date ?? Date(), kg: kg ?? 0)
        w.source = source ?? ""
        return w
    }
}

struct BodyMeasureRecord: Codable {
    var date: Date?
    var arm: Double?
    var chest: Double?
    var waist: Double?
    var thigh: Double?
    var neck: Double?
    var shoulders: Double?
    var abdomen: Double?
    var hips: Double?
    var upperArmLeft: Double?
    var upperArmRight: Double?
    var forearmLeft: Double?
    var forearmRight: Double?
    var wrist: Double?
    var thighLeft: Double?
    var thighRight: Double?
    var calfLeft: Double?
    var calfRight: Double?
    // Paket P6 (Nr. 32): weitere Stellen; fehlen in älteren Sicherungen und gelten dann als „nicht gemessen“.
    var underChest: Double?
    var upperArmLeftFlexed: Double?
    var upperArmRightFlexed: Double?
    var upperAbdomen: Double?
    var lowerAbdomen: Double?
    var ankleLeft: Double?
    var ankleRight: Double?

    init() {}

    init(_ m: BodyMeasure) {
        date = m.date
        arm = m.arm; chest = m.chest; waist = m.waist; thigh = m.thigh; neck = m.neck; shoulders = m.shoulders
        abdomen = m.abdomen; hips = m.hips; upperArmLeft = m.upperArmLeft; upperArmRight = m.upperArmRight
        forearmLeft = m.forearmLeft; forearmRight = m.forearmRight; wrist = m.wrist; thighLeft = m.thighLeft
        thighRight = m.thighRight; calfLeft = m.calfLeft; calfRight = m.calfRight
        underChest = m.underChest; upperArmLeftFlexed = m.upperArmLeftFlexed; upperArmRightFlexed = m.upperArmRightFlexed
        upperAbdomen = m.upperAbdomen; lowerAbdomen = m.lowerAbdomen; ankleLeft = m.ankleLeft; ankleRight = m.ankleRight
    }

    func model() -> BodyMeasure {
        let m = BodyMeasure(date: date ?? Date())
        m.arm = arm ?? 0; m.chest = chest ?? 0; m.waist = waist ?? 0; m.thigh = thigh ?? 0; m.neck = neck ?? 0
        m.shoulders = shoulders ?? 0; m.abdomen = abdomen ?? 0; m.hips = hips ?? 0
        m.upperArmLeft = upperArmLeft ?? 0; m.upperArmRight = upperArmRight ?? 0
        m.forearmLeft = forearmLeft ?? 0; m.forearmRight = forearmRight ?? 0; m.wrist = wrist ?? 0
        m.thighLeft = thighLeft ?? 0; m.thighRight = thighRight ?? 0; m.calfLeft = calfLeft ?? 0; m.calfRight = calfRight ?? 0
        m.underChest = underChest ?? 0; m.upperArmLeftFlexed = upperArmLeftFlexed ?? 0
        m.upperArmRightFlexed = upperArmRightFlexed ?? 0; m.upperAbdomen = upperAbdomen ?? 0
        m.lowerAbdomen = lowerAbdomen ?? 0; m.ankleLeft = ankleLeft ?? 0; m.ankleRight = ankleRight ?? 0
        return m
    }
}

/// Fortschrittsfoto mit der Bilddatei selbst (`fileData`), damit es auf dem neuen iPhone wieder da ist.
struct ProgressPhotoRecord: Codable {
    var date: Date?
    var fileName: String?
    var fileData: Data?
    /// Paket P6 (Nr. 31): Winkel; fehlt in älteren Sicherungen und gilt dann als vorne.
    var angle: String?

    init() {}
    init(_ p: ProgressPhoto, files: ProgressPhotoFiles) {
        date = p.date; fileName = p.fileName; fileData = files.load(p.fileName); angle = p.angle
    }

    func model() -> ProgressPhoto {
        ProgressPhoto(date: date ?? Date(), fileName: fileName ?? "", angle: ProgressPhotoAngle(stored: angle))
    }
}

struct OwnDishRecord: Codable {
    var name: String?
    var portions: Int?
    var created: Date?
    var itemsData: Data?
    var cookedGrams: Double?
    var symbol: String?
    var link: String?
    var tolerable: Bool?
    /// Zubereitungsschritte (P3 Nr. 16); fehlt in älteren Sicherungen.
    var stepsData: Data?

    init() {}

    init(_ d: OwnDish) {
        name = d.name; portions = d.portions; created = d.created; itemsData = d.itemsData; cookedGrams = d.cookedGrams
        symbol = d.symbol; link = d.link; tolerable = d.tolerable; stepsData = d.stepsData
    }

    func model() -> OwnDish {
        let d = OwnDish(name: name ?? "", portions: portions ?? 1, items: [], created: created ?? Date())
        d.itemsData = itemsData ?? Data()
        d.cookedGrams = cookedGrams ?? 0
        d.symbol = symbol ?? ""
        d.link = link ?? ""
        d.tolerable = tolerable ?? false
        d.stepsData = stepsData ?? Data()
        return d
    }
}

struct FavoriteRecord: Codable {
    var key: String?
    var name: String?
    var created: Date?
    var kcal: Double?
    var protein: Double?
    var carbs: Double?
    var fat: Double?
    var confidence: String?
    var source: String?
    var kcalLow: Double?
    var kcalHigh: Double?
    var proteinLow: Double?
    var proteinHigh: Double?
    var confirmed: Bool?
    var photo: Data?
    var itemsData: Data?
    var microsData: Data?
    var sortOrder: Int?
    var tolerable: Bool?
    var proteinConfidence: String?

    init() {}

    init(_ f: FavoriteMeal) {
        key = f.key; name = f.name; created = f.created; kcal = f.kcal; protein = f.protein; carbs = f.carbs; fat = f.fat
        confidence = f.confidence; source = f.source; kcalLow = f.kcalLow; kcalHigh = f.kcalHigh
        proteinLow = f.proteinLow; proteinHigh = f.proteinHigh; confirmed = f.confirmed; photo = f.photo
        itemsData = f.itemsData; microsData = f.microsData; sortOrder = f.sortOrder; tolerable = f.tolerable
        proteinConfidence = f.proteinConfidence
    }

    func model() -> FavoriteMeal {
        let f = FavoriteMeal(from: Meal(name: name ?? "", kcal: kcal ?? 0, protein: protein ?? 0), created: created ?? Date())
        f.key = key ?? Favorites.key(name ?? "")
        f.name = name ?? ""
        f.carbs = carbs ?? 0
        f.fat = fat ?? 0
        f.confidence = confidence ?? "manual"
        f.source = source ?? ""
        f.kcalLow = kcalLow ?? 0
        f.kcalHigh = kcalHigh ?? 0
        f.proteinLow = proteinLow ?? 0
        f.proteinHigh = proteinHigh ?? 0
        f.confirmed = confirmed ?? false
        f.photo = photo
        f.itemsData = itemsData
        f.microsData = microsData
        f.sortOrder = sortOrder ?? 0
        f.tolerable = tolerable ?? false
        f.proteinConfidence = proteinConfidence ?? ""
        return f
    }
}

struct BodyFatRecord: Codable {
    var date: Date?
    var percent: Double?
    var method: String?
    var source: String?

    init() {}
    init(_ e: BodyFatEntry) { date = e.date; percent = e.percent; method = e.method; source = e.source }

    func model() -> BodyFatEntry {
        let e = BodyFatEntry(date: date ?? Date(), percent: percent ?? 0, source: source ?? "")
        e.method = method ?? "scale"
        return e
    }
}

struct CycleDayRecord: Codable {
    var day: Date?

    init() {}
    init(_ c: CycleDay) { day = c.day }

    func model() -> CycleDay { CycleDay(day: day ?? Date()) }
}

struct OwnFoodRecord: Codable {
    var name: String?
    var brand: String?
    var kcal100: Double?
    var protein100: Double?
    var carbs100: Double?
    var fat100: Double?
    var servingGrams: Double?
    var servingName: String?
    var isLiquid: Bool?
    var source: String?
    var created: Date?
    var barcode: String?
    var tolerable: Bool?

    init() {}

    init(_ f: OwnFood) {
        name = f.name; brand = f.brand; kcal100 = f.kcal100; protein100 = f.protein100; carbs100 = f.carbs100
        fat100 = f.fat100; servingGrams = f.servingGrams; servingName = f.servingName; isLiquid = f.isLiquid
        source = f.source; created = f.created; barcode = f.barcode; tolerable = f.tolerable
    }

    func model() -> OwnFood {
        let food = OwnFood(name: name ?? "", brand: brand ?? "",
                           per100: Nutrients(kcal: kcal100 ?? 0, protein: protein100 ?? 0, carbs: carbs100 ?? 0, fat: fat100 ?? 0),
                           servingGrams: servingGrams ?? 0, servingName: servingName ?? "", isLiquid: isLiquid ?? false,
                           source: source ?? "own", created: created ?? Date())
        food.barcode = barcode ?? ""
        food.tolerable = tolerable ?? false
        return food
    }
}

struct ProductCorrectionRecord: Codable {
    var barcode: String?
    var kcal100: Double?
    var protein100: Double?
    var carbs100: Double?
    var fat100: Double?
    var changedAt: Date?

    /// In der Datei heißt das Feld weiter `updated`, damit ältere Sicherungen lesbar bleiben.
    private enum CodingKeys: String, CodingKey {
        case barcode, kcal100, protein100, carbs100, fat100
        case changedAt = "updated"
    }

    init() {}

    init(_ c: ProductCorrection) {
        barcode = c.barcode; kcal100 = c.kcal100; protein100 = c.protein100; carbs100 = c.carbs100; fat100 = c.fat100
        changedAt = c.changedAt
    }

    func model() -> ProductCorrection {
        let values = Nutrients(kcal: kcal100 ?? 0, protein: protein100 ?? 0, carbs: carbs100 ?? 0, fat: fat100 ?? 0)
        return ProductCorrection(barcode: barcode ?? "", per100: values, changedAt: changedAt ?? Date())
    }
}

struct PlannedMealRecord: Codable {
    var id: UUID?
    var date: Date?
    var created: Date?
    var name: String?
    var kcal: Double?
    var protein: Double?
    var carbs: Double?
    var fat: Double?
    var confidence: String?
    var photo: Data?
    var itemsData: Data?
    var source: String?
    var kcalLow: Double?
    var kcalHigh: Double?
    var proteinLow: Double?
    var proteinHigh: Double?
    var confirmed: Bool?
    var microsData: Data?
    var slotID: String?
    var hasValues: Bool?
    var repeatsWeekly: Bool?
    var seriesEnd: Date?
    var occurrenceData: Data?
    var amount: Double?
    var unit: String?

    init() {}

    init(_ p: PlannedMeal) {
        id = p.id; date = p.date; created = p.created; name = p.name; kcal = p.kcal; protein = p.protein
        carbs = p.carbs; fat = p.fat; confidence = p.confidence; photo = p.photo; itemsData = p.itemsData
        source = p.source; kcalLow = p.kcalLow; kcalHigh = p.kcalHigh; proteinLow = p.proteinLow
        proteinHigh = p.proteinHigh; confirmed = p.confirmed; microsData = p.microsData
        slotID = p.slotID; hasValues = p.hasValues; repeatsWeekly = p.repeatsWeekly; seriesEnd = p.seriesEnd
        occurrenceData = p.occurrenceData; amount = p.amount; unit = p.unit
    }

    func model() -> PlannedMeal {
        let p = PlannedMeal(values: MealValues(MealRecord().model()), date: date ?? Date())
        p.id = id ?? UUID()
        p.created = created ?? Date()
        p.name = name ?? ""
        p.kcal = kcal ?? 0
        p.protein = protein ?? 0
        p.carbs = carbs ?? 0
        p.fat = fat ?? 0
        p.confidence = confidence ?? "manual"
        p.photo = photo
        p.itemsData = itemsData
        p.source = source ?? ""
        p.kcalLow = kcalLow ?? 0
        p.kcalHigh = kcalHigh ?? 0
        p.proteinLow = proteinLow ?? 0
        p.proteinHigh = proteinHigh ?? 0
        p.confirmed = confirmed ?? false
        p.microsData = microsData
        p.slotID = slotID ?? ""
        p.hasValues = hasValues ?? true
        p.repeatsWeekly = repeatsWeekly ?? false
        p.seriesEnd = seriesEnd
        p.occurrenceData = occurrenceData
        p.amount = amount ?? 0
        p.unit = unit ?? ""
        return p
    }
}

/// Abbild eines von einer Tagessumme ersetzten Eintrags (`ReplacedMeal`).
struct ReplacedMealRecord: Codable {
    var id: UUID?
    var date: Date?
    var name: String?
    var kcal: Double?
    var protein: Double?
    var carbs: Double?
    var fat: Double?
    var confidence: String?
    var photo: Data?
    var itemsData: Data?
    var source: String?
    var kcalLow: Double?
    var kcalHigh: Double?
    var proteinLow: Double?
    var proteinHigh: Double?
    var confirmed: Bool?
    var microsData: Data?
    var amount: Double?
    var unit: String?
    var servedShare: Double?
    var slotID: String?
    var plateID: String?
    var summaryID: UUID?
    var replacedAt: Date?
    var proteinConfidence: String?

    init() {}

    init(_ r: ReplacedMeal) {
        id = r.id; date = r.date; name = r.name; kcal = r.kcal; protein = r.protein; carbs = r.carbs; fat = r.fat
        confidence = r.confidence; photo = r.photo; itemsData = r.itemsData; source = r.source
        kcalLow = r.kcalLow; kcalHigh = r.kcalHigh; proteinLow = r.proteinLow; proteinHigh = r.proteinHigh
        confirmed = r.confirmed; microsData = r.microsData; amount = r.amount; unit = r.unit; servedShare = r.servedShare
        slotID = r.slotID; plateID = r.plateID; summaryID = r.summaryID; replacedAt = r.replacedAt
        proteinConfidence = r.proteinConfidence
    }

    func model() -> ReplacedMeal {
        var base = MealRecord()
        base.id = id; base.date = date; base.name = name; base.kcal = kcal; base.protein = protein; base.carbs = carbs
        base.fat = fat; base.confidence = confidence; base.photo = photo; base.itemsData = itemsData; base.source = source
        base.kcalLow = kcalLow; base.kcalHigh = kcalHigh; base.proteinLow = proteinLow; base.proteinHigh = proteinHigh
        base.confirmed = confirmed; base.microsData = microsData; base.amount = amount; base.unit = unit
        base.servedShare = servedShare; base.slotID = slotID; base.plateID = plateID
        base.proteinConfidence = proteinConfidence
        return ReplacedMeal(meal: base.model(), summaryID: summaryID, at: replacedAt ?? Date())
    }
}

// MARK: Fassungen

/// Speicherformat mit Fassungsnummer (G-25/G-30, Fassung 2 der Stellungnahme). Zwei Ebenen:
/// - Datei: Kopf `GPBACKUP` mit Fassung (`BackupCrypto.version`), danach verschlüsselt.
/// - Inhalt: `BackupPayload.format`. Jede Fassung, die Felder umdeutet, bekommt hier einen Schritt; neue Felder allein
///   brauchen keinen (sie sind optional und fehlen in älteren Sicherungen).
/// Menge, Einheit, Umrechnung, Quelle und alle am Produkt bekannten Nährwerte eines Eintrags stecken in `source`,
/// `itemsData` (`MealItem`: Gramm, Haushaltsmaß, Nährwerte je Teil) und `microsData`; sie werden unverändert als Bytes
/// übernommen, also auch Felder, die eine spätere Fassung in `MealItem` ergänzt. Fehlende alte Werte werden nie erfunden.
enum BackupMigration {
    static func migrate(_ payload: BackupPayload) throws -> BackupPayload {
        guard payload.format <= BackupPayload.currentFormat else { throw BackupError.newerVersion }
        var p = payload
        if p.format < 1 {
            // Fassung 0 (Vorabstand ohne Feld „format“): gleicher Inhalt, nur die Nummer fehlt.
            p.format = 1
        }
        return p
    }
}

// MARK: Einstellungen

/// Welche Einstellungen mitkommen: alles, was GainPlate unter „gain.“ ablegt (Plan, Zielverlauf, Notizen,
/// Tagebuch-Darstellung, Wochen-Abgleich, Einheiten …), dazu Fragebogen-Stand und Abzeichen. Nicht dabei: die
/// Warteschlange der Uhr (gehört zum alten Gerät) und die Zustimmung zur KI-Auswertung (wird auf jedem Gerät neu gegeben).
/// Käufe kommen nicht aus der Datei, sondern über „Käufe wiederherstellen“ von Apple.
/// GP-0344 (Liste „gespeicherte Werte“ 10.12.2026): dazu die persönlichen Werte außerhalb von „gain.“ (`extraKeys`:
/// Sollbereich und Neu-Berechnung, Stufe-2-Einstellungen). Nicht dabei: `gain.premium.` (Tageszähler der Gratis-Grenze und
/// Probe-Abo-Merker kommen vom Gerät bzw. von StoreKit), Test- und Vorschau-Schalter, einmalige Meldungen und Einweisungen.
enum BackupSettings {
    static let prefix = "gain."
    static let excludedPrefixes = ["gain.watch.", "gain.widget.", "gain.premium."]
    static let coreKeys = ["core.stage", "core.onboarding.answers", "core.onboarding.index", "core.badges"]
    /// Persönliche Werte ohne „gain.“-Präfix, die mitkommen (je Schlüssel entschieden in der Liste vom 10.12.2026,
    /// Abschnitt 7). Weil `restore` vorher alles löscht, was `includes` erfüllt, räumt das Einlesen auch veraltete
    /// Sollbereich-Werte des Zielgeräts ab (z. B. eigene Grenzen eines früheren Plans).
    static let extraKeys: Set<String> = Set(Z2TargetRange.userKeys + [
        Z2RangeIntro.seenKey, Z2StreakSwitch.hiddenKey, Z2Appearance.defaultsKey, Z2LiveActivity.defaultsKey,
        NewSurfacePrefs.kcalShowsEatenKey, Z2EntryAmount.unitStorageKey, Z2SearchExtras.modeStorageKey,
        // GP-0345b: gehört zur gesicherten Fragebogen-Seite (`core.onboarding.index`), damit nach dem Einlesen keine Seite
        // (z. B. Geburtsjahr) verrutscht.
        Z2StartWelcome.decisionKey,
    ])
    /// Gerätebezogene Merker, die nach dem Einlesen nicht mehr stimmen und darum entfernt, aber nie gesichert werden:
    /// die Meldung „Tagesziel angepasst“ gehört zum Plan, der gerade ersetzt wird.
    static let clearedOnRestoreKeys: [String] = [Z2TargetRange.syncNoteKey]

    /// GP-0350 (Bündel 9, Punkt 5): nie gesichert und nie eingelesen, obwohl unter „gain.“: die Schutztage des alten
    /// Schlüssels (empfindlich, bleiben auf dem iPhone; der neue Schlüssel liegt außerhalb von „gain.“).
    static let excludedKeys: Set<String> = [Z2OneCount.legacyProtectionDaysKey]

    static func includes(_ key: String) -> Bool {
        if excludedKeys.contains(key) { return false }
        if coreKeys.contains(key) || extraKeys.contains(key) { return true }
        guard key.hasPrefix(prefix) else { return false }
        return !excludedPrefixes.contains { key.hasPrefix($0) }
    }

    static func collect(_ defaults: UserDefaults) -> Data {
        let values = defaults.dictionaryRepresentation().filter { includes($0.key) }
        return (try? PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)) ?? Data()
    }

    static func restore(_ data: Data, into defaults: UserDefaults) {
        for key in defaults.dictionaryRepresentation().keys where includes(key) { defaults.removeObject(forKey: key) }
        // Ausdrücklich: auch jeder Zusatz-Schlüssel und die gerätebezogenen Merker (s. o.).
        for key in extraKeys.sorted() + clearedOnRestoreKeys { defaults.removeObject(forKey: key) }
        guard !data.isEmpty,
              let values = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any]
        else { return }
        for (key, value) in values where includes(key) { defaults.set(value, forKey: key) }
    }
}

// MARK: Erstellen und Einlesen

@MainActor
enum BackupArchive {
    /// Feldnamen je gespeicherter Art (Name wie im Schema), für den Vollständigkeits-Test.
    static var recordFields: [String: Set<String>] {
        func labels(_ value: Any) -> Set<String> { Set(Mirror(reflecting: value).children.compactMap(\.label)) }
        return ["Meal": labels(MealRecord()), "WeightEntry": labels(WeightRecord()), "BodyMeasure": labels(BodyMeasureRecord()),
                "ProgressPhoto": labels(ProgressPhotoRecord()), "OwnDish": labels(OwnDishRecord()),
                "FavoriteMeal": labels(FavoriteRecord()), "BodyFatEntry": labels(BodyFatRecord()),
                "CycleDay": labels(CycleDayRecord()), "OwnFood": labels(OwnFoodRecord()),
                "PlannedMeal": labels(PlannedMealRecord()), "ReplacedMeal": labels(ReplacedMealRecord()),
                "ProductCorrection": labels(ProductCorrectionRecord()), "ExerciseEntry": labels(ExerciseRecord())]
    }

    static func collect(context: ModelContext, photos: ProgressPhotoFiles = .standard,
                        defaults: UserDefaults = .standard, now: Date = .now) throws -> BackupPayload {
        func all<M: PersistentModel>(_ type: M.Type) throws -> [M] {
            do { return try context.fetch(FetchDescriptor<M>()) } catch { throw BackupError.notReadable }
        }
        var p = BackupPayload()
        p.created = now
        p.appVersion = HelpCenter.appVersion
        p.meals = try all(Meal.self).map { MealRecord($0) }
        p.weights = try all(WeightEntry.self).map { WeightRecord($0) }
        p.measures = try all(BodyMeasure.self).map { BodyMeasureRecord($0) }
        p.progressPhotos = try all(ProgressPhoto.self).map { ProgressPhotoRecord($0, files: photos) }
        p.ownDishes = try all(OwnDish.self).map { OwnDishRecord($0) }
        p.favorites = try all(FavoriteMeal.self).map { FavoriteRecord($0) }
        p.bodyFat = try all(BodyFatEntry.self).map { BodyFatRecord($0) }
        p.cycleDays = try all(CycleDay.self).map { CycleDayRecord($0) }
        p.ownFoods = try all(OwnFood.self).map { OwnFoodRecord($0) }
        p.plannedMeals = try all(PlannedMeal.self).map { PlannedMealRecord($0) }
        p.replacedMeals = try all(ReplacedMeal.self).map { ReplacedMealRecord($0) }
        p.productCorrections = try all(ProductCorrection.self).map { ProductCorrectionRecord($0) }
        p.exercises = try all(ExerciseEntry.self).map { ExerciseRecord($0) }
        // Liegt das Foto da, ist aber nicht lesbar, gibt es keine Sicherung statt einer mit Lücken.
        let present: Set<String> = photos.names()
        let unread: Bool = p.progressPhotos.contains { $0.fileData == nil && present.contains($0.fileName ?? "") }
        if unread { throw BackupError.notReadable }
        p.settings = BackupSettings.collect(defaults)
        return p
    }

    /// Verschlüsselte Datei aus allem, was auf diesem iPhone liegt.
    static func make(context: ModelContext, password: String, rounds: UInt32 = BackupCrypto.defaultRounds,
                     photos: ProgressPhotoFiles = .standard, defaults: UserDefaults = .standard) throws -> Data {
        guard password.count >= BackupCrypto.minPasswordLength else { throw BackupError.weakPassword }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        let json = try encoder.encode(collect(context: context, photos: photos, defaults: defaults))
        return try BackupCrypto.seal(json, password: password, rounds: rounds)
    }

    /// Datei prüfen und entschlüsseln, ohne etwas zu ändern (für die Rückfrage „Ersetzen?“).
    static func read(_ file: Data, password: String) throws -> BackupPayload {
        let json = try BackupCrypto.open(file, password: password)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        guard let payload = try? decoder.decode(BackupPayload.self, from: json) else { throw BackupError.damaged }
        return try BackupMigration.migrate(payload)
    }

    /// Ersetzt alles auf diesem iPhone durch den Inhalt der Sicherung. Die Sicherung ist zu diesem Zeitpunkt schon
    /// entschlüsselt und gelesen (`read`); eine kaputte Datei kommt nie bis hierher. Scheitert das Speichern, wird
    /// alles zurückgerollt, Fotos und Einstellungen bleiben dann unberührt. Darum zuerst die neuen Fotos, dann die Einträge,
    /// und erst danach gehen die alten Fotos.
    static func restore(_ p: BackupPayload, into context: ModelContext, photos: ProgressPhotoFiles = .standard,
                        defaults: UserDefaults = .standard) throws {
        let oldPhotos: Set<String> = photos.names()
        var newPhotos: Set<String> = []
        do {
            for record in p.progressPhotos {
                guard let name = record.fileName, let data = record.fileData, ProgressPhotoFiles.isPlain(name) else { continue }
                guard photos.write(data, named: name) else { throw BackupError.notSaved }
                newPhotos.insert(name)
            }
            try context.deleteEach(Meal.self)
            try context.deleteEach(WeightEntry.self)
            try context.deleteEach(BodyMeasure.self)
            try context.deleteEach(ProgressPhoto.self)
            try context.deleteEach(OwnDish.self)
            try context.deleteEach(FavoriteMeal.self)
            try context.deleteEach(BodyFatEntry.self)
            try context.deleteEach(CycleDay.self)
            try context.deleteEach(OwnFood.self)
            try context.deleteEach(PlannedMeal.self)
            try context.deleteEach(ReplacedMeal.self)
            try context.deleteEach(ProductCorrection.self)
            try context.deleteEach(ExerciseEntry.self)
            p.meals.forEach { context.insert($0.model()) }
            p.weights.forEach { context.insert($0.model()) }
            p.measures.forEach { context.insert($0.model()) }
            p.progressPhotos.filter { $0.fileData != nil && !($0.fileName ?? "").isEmpty }.forEach { context.insert($0.model()) }
            p.ownDishes.forEach { context.insert($0.model()) }
            p.favorites.forEach { context.insert($0.model()) }
            p.bodyFat.forEach { context.insert($0.model()) }
            p.cycleDays.forEach { context.insert($0.model()) }
            p.ownFoods.forEach { context.insert($0.model()) }
            p.plannedMeals.forEach { context.insert($0.model()) }
            p.replacedMeals.forEach { context.insert($0.model()) }
            p.productCorrections.filter { !($0.barcode ?? "").isEmpty }.forEach { context.insert($0.model()) }
            p.exercises.forEach { context.insert($0.model()) }
            try context.save()
        } catch {
            context.rollback()
            newPhotos.subtracting(oldPhotos).forEach(photos.remove)
            throw BackupError.notSaved
        }
        oldPhotos.subtracting(newPhotos).forEach(photos.remove)
        BackupSettings.restore(p.settings, into: defaults)
    }

    /// Dateiname mit Datum, z. B. „GainPlate-2026-11-30.gainplate-backup“.
    static func fileName(now: Date = .now) -> String {
        let f = DateFormatter()
        f.calendar = Calendar.app
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return "\(AppName.display)-\(f.string(from: now)).gainplate-backup"
    }
}
