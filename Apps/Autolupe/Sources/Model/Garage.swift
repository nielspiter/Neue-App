import Foundation
import Observation
import UIKit

/// Ein Auto, das man sich ansieht. Angaben aus dem Inserat, alles optional.
struct Car: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    /// „VW Golf VII 1.4 TSI“
    var name: String = ""
    var vin: String = ""
    /// Erstzulassung als Text „03/2016“.
    var firstRegistration: String = ""
    var mileageKm: Double?
    var askingPrice: Double?
    var place: String = ""
    /// Lackfarbe für die Zeichnung. Freiwillig, damit ältere Dateien lesbar bleiben.
    var paint: CarPaint?
    /// Angaben aus dem Inserat für den Abgleich mit der Fahrgestellnummer.
    var listingMake: String = ""
    var listingModel: String = ""
    var created = Date()
    /// Im Vergleich zeigen.
    var compare = true
    /// Verworfen (bleibt in „Alle“ sichtbar).
    var discarded = false

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? T("car.unnamed") : trimmed
    }

    /// „VW Golf VII 1.4 TSI“ → „Golf VII“: In schmalen Spalten reicht das Modell.
    var shortName: String {
        // „Auto ohne Namen“ ist kein Modell und bleibt ganz.
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return displayName }
        let words = displayName.split(separator: " ")
        return words.count > 2 ? words.dropFirst().prefix(2).joined(separator: " ") : displayName
    }

    /// Erstzulassung als Datum (Monatsanfang), aus „05.03.2016“ (Fahrzeugschein), „03/2016“, „03/16“, „2016-03“ oder „2016“.
    var firstRegistrationDate: Date? { Car.parseRegistration(firstRegistration) }

    var registrationYear: Int? {
        firstRegistrationDate.map { Car.utc.component(.year, from: $0) }
    }

    /// Das Datum steht in Weltzeit; mit der Zeitzone des iPhones würde aus dem 1.1.2016 westlich von London 2015.
    private static let utc: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    /// Steht etwas im Feld, das sich nicht als Datum lesen lässt? Dann sagt es das Formular, statt still nichts abzugleichen.
    var isRegistrationUnreadable: Bool { !firstRegistration.trimmed.isEmpty && firstRegistrationDate == nil }

    static func parseRegistration(_ input: String) -> Date? {
        let text = input.westernDigits
        var numbers = text.split(whereSeparator: { !$0.isNumber }).map(String.init)
        // Ohne Trennzeichen getippt: „05032016“, „032016“, „0316“.
        if numbers.count == 1, let only = numbers.first {
            let d = Array(only).map(String.init)
            switch d.count {
            case 8: numbers = [d[0...1].joined(), d[2...3].joined(), d[4...7].joined()]
            case 6: numbers = [d[0...1].joined(), d[2...5].joined()]
            case 4 where (Int(only) ?? 0) < 1950: numbers = [d[0...1].joined(), d[2...3].joined()]
            default: break
            }
        }
        // Monat als Wort („5. März 2016“): Das Jahr ist sicher, der Monat bleibt offen.
        if let first = text.firstIndex(where: \.isNumber), let last = text.lastIndex(where: \.isNumber),
           text[first...last].contains(where: \.isLetter) {
            numbers = numbers.filter { $0.count == 4 }
        }
        let parts = numbers.compactMap { Int($0) }
        let yearFirst = (parts.first ?? 0) >= 1000
        var day = 1
        var month = 1
        var year = 0
        switch parts.count {
        case 1:
            year = parts[0]
        case 2:
            (month, year) = yearFirst ? (parts[1], parts[0]) : (parts[0], parts[1])
        case 3:
            (day, month, year) = yearFirst ? (parts[2], parts[1], parts[0]) : (parts[0], parts[1], parts[2])
            // Amerikanisch „03/15/2016“: 15 kann nur der Tag sein.
            if !yearFirst, month > 12, day <= 12 { swap(&day, &month) }
        default:
            return nil
        }
        guard (1...12).contains(month), (1...31).contains(day), year >= 0 else { return nil }
        if year < 100 { year += year > 50 ? 1900 : 2000 }
        guard (1950...2100).contains(year) else { return nil }
        return utc.date(from: DateComponents(year: year, month: month, day: 1))
    }
}

/// Alles, was Autolupe speichert, als eine Datei auf dem iPhone (Fotos daneben als JPEG).
struct GarageData: Codable, Sendable {
    var cars: [Car] = []
    var inspections: [Inspection] = []
    var currentCarID: UUID?
    /// Die eine Gratis-Besichtigung (wird bei der ersten Auswertung festgelegt).
    var freeInspectionID: UUID?
    /// Abgehakte Punkte der Checklisten: „<Auto-ID>|<Schlüssel>“.
    var checked: Set<String> = []
    /// Auswertungen je Tag („2026-12-14“ → Zahl), für die faire Grenze im Abo.
    var dailyAnalyses: [String: Int] = [:]
}

/// Speicher der App: eine JSON-Datei im Ordner „Application Support/Autolupe“, Fotos im Unterordner je Besichtigung.
/// Nichts davon verlässt das iPhone (zur Auswertung gehen nur die Fotos einer Station, siehe Datenblatt).
@MainActor
@Observable
final class GarageStore {
    private(set) var data = GarageData()
    private let directory: URL
    /// Schon gelesene Fotos, damit Garage und Vergleich beim Rollen nicht jedes Mal neu laden.
    @ObservationIgnored private let imageCache = NSCache<NSString, UIImage>()
    /// Letzter Fehler beim Speichern (wird im Profil gezeigt).
    private(set) var lastError: String?
    /// Fotos, die sich nicht ablegen ließen: Die Meldung soll das nächste gelungene Speichern überstehen.
    private var photoError: String?
    /// Die Datei ist da, lässt sich aber gerade nicht lesen (z. B. iPhone noch gesperrt). Dann wird nichts darüber geschrieben.
    private(set) var isLocked = false

    init(directory: URL? = nil) {
        if let directory {
            self.directory = directory
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            self.directory = base.appendingPathComponent("Autolupe", isDirectory: true)
        }
        load()
    }

    private var fileURL: URL { directory.appendingPathComponent("garage.json") }
    private var photoRoot: URL { directory.appendingPathComponent("Fotos", isDirectory: true) }

    // MARK: Lesen

    var cars: [Car] { data.cars.sorted { $0.created > $1.created } }
    var activeCars: [Car] { cars.filter { !$0.discarded } }

    var currentCar: Car? {
        if let id = data.currentCarID, let car = data.cars.first(where: { $0.id == id }) { return car }
        return activeCars.first
    }

    func car(_ id: UUID) -> Car? { data.cars.first { $0.id == id } }

    func inspection(_ id: UUID) -> Inspection? { data.inspections.first { $0.id == id } }

    /// Neueste Besichtigung eines Autos mit Inhalt; ein gerade erst angelegter, leerer Rundgang verdeckt keinen Bericht.
    func latestInspection(for carID: UUID) -> Inspection? {
        let own = data.inspections.filter { $0.carID == carID }
        return own.filter { $0.doneCount > 0 }.max { $0.started < $1.started } ?? own.max { $0.started < $1.started }
    }

    /// Verworfene Autos: bleiben über die Autowahl erreichbar.
    var discardedCars: [Car] { cars.filter(\.discarded) }

    /// Autowahl zeigen: bei mehreren Autos und immer, wenn eines verworfen ist (sonst wäre das einzige Auto unerreichbar).
    var showsCarChooser: Bool { data.cars.count > 1 || !discardedCars.isEmpty }

    /// Alle Rundgänge, neueste zuerst.
    var inspections: [Inspection] { data.inspections.sorted { $0.started > $1.started } }
    /// Berichte: Rundgänge mit mindestens einer ausgewerteten Station.
    var reports: [Inspection] { inspections.filter { $0.doneCount > 0 } }

    /// Angefangener Rundgang (noch nicht alle Stationen fertig oder übersprungen, nicht abgeschlossen, Auto nicht verworfen).
    var runningInspection: Inspection? {
        inspections.first {
            $0.finished == nil && $0.nextOpen(after: nil) != nil && $0.doneCount > 0 && car($0.carID)?.discarded != true
        }
    }

    /// Autos im Vergleich (höchstens drei, mit Bericht).
    var compared: [(car: Car, inspection: Inspection)] {
        activeCars.filter(\.compare).compactMap { car -> (car: Car, inspection: Inspection)? in
            guard let latest = latestInspection(for: car.id), latest.doneCount > 0 else { return nil }
            return (car: car, inspection: latest)
        }.prefix(3).map { $0 }
    }

    var photoCount: Int { data.inspections.reduce(0) { $0 + $1.photoCount } }

    func isChecked(_ key: String, car: UUID?) -> Bool { data.checked.contains(Self.checkKey(key, car: car)) }

    static func checkKey(_ key: String, car: UUID?) -> String { "\(car?.uuidString ?? "all")|\(key)" }

    // MARK: Gratis und faire Grenze

    /// Darf diese Station ohne Abo ausgewertet werden? Nur in der einen Gratis-Besichtigung, je Station begrenzt.
    func isFree(_ inspectionID: UUID, station: StationID) -> Bool {
        guard data.freeInspectionID == nil || data.freeInspectionID == inspectionID else { return false }
        let analyses = inspection(inspectionID)?.record(station).analyses ?? 0
        return analyses < Rules.freeAnalysesPerStation
    }

    var freeInspectionUsed: Bool { data.freeInspectionID != nil }

    static func dayKey(_ date: Date) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04ld-%02ld-%02ld", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    func analysesToday(now: Date = .now) -> Int { data.dailyAnalyses[Self.dayKey(now)] ?? 0 }

    var isOverDailyCap: Bool { analysesToday() >= Rules.dailyAnalysisCap }

    // MARK: Schreiben

    @discardableResult
    func save(_ car: Car) -> Car {
        if let index = data.cars.firstIndex(where: { $0.id == car.id }) {
            data.cars[index] = car
        } else {
            data.cars.append(car)
        }
        data.currentCarID = car.id
        persist()
        return car
    }

    func select(_ carID: UUID) {
        data.currentCarID = carID
        persist()
    }

    func setDiscarded(_ carID: UUID, _ discarded: Bool) {
        guard let index = data.cars.firstIndex(where: { $0.id == carID }) else { return }
        data.cars[index].discarded = discarded
        if discarded, data.currentCarID == carID { data.currentCarID = activeCars.first { $0.id != carID }?.id }
        persist()
    }

    func setCompared(_ carID: UUID, _ on: Bool) {
        guard let index = data.cars.firstIndex(where: { $0.id == carID }) else { return }
        data.cars[index].compare = on
        persist()
    }

    /// Rundgang eines Autos weiterführen, auch wenn der Bericht schon angesehen wurde oder Stationen übersprungen sind.
    /// Erst wenn alle zwölf Stationen ausgewertet sind (oder es noch keinen gibt), entsteht ein neuer.
    func startInspection(for carID: UUID, now: Date = .now) -> Inspection {
        guard let latest = latestInspection(for: carID), !latest.isComplete else { return newInspection(for: carID, now: now) }
        if latest.finished != nil { change(latest.id) { $0.finished = nil } }
        return inspection(latest.id) ?? latest
    }

    /// Genau diesen Rundgang wieder öffnen (Station oder „Fortsetzen“ antippen). Legt nie einen neuen an und springt nie zu
    /// einem anderen Rundgang desselben Autos. Ein fertiger bleibt fertig.
    @discardableResult
    func resumeInspection(_ id: UUID) -> Inspection? {
        guard let found = inspection(id) else { return nil }
        if found.finished != nil, !found.isComplete { change(id) { $0.finished = nil } }
        return inspection(id)
    }

    /// Fahrgestellnummer sichern: beim genannten Auto (auch als Berichtigung), ohne Auto als neues.
    func saveVin(_ vin: VIN, for car: Car?) -> Car {
        var target = car ?? Car()
        target.vin = vin.text
        if target.name.trimmed.isEmpty, let name = vin.suggestedName { target.name = name }
        return save(target)
    }

    /// Warnleuchte ging bei laufendem Motor aus (oder leuchtet doch weiter). Gleichlautende Funde der KI zählen mit.
    func setWarningLightsCleared(_ cleared: Bool, in inspectionID: UUID) {
        change(inspectionID) { inspection in
            inspection.update(.interior) {
                $0.warningLightsCleared = cleared
                $0.clearedLights = nil
                $0.confirmedLights = nil
                $0.calmLights = nil
                $0.steadyLights = nil
            }
            for i in inspection.findings.indices where inspection.findings[i].station == .interior && inspection.findings[i].kind == "warning_light" {
                inspection.findings[i].dismissed = cleared
            }
        }
    }

    /// Nur diese eine Leuchte ging aus (oder leuchtet doch weiter); die anderen bleiben, wie sie sind.
    func setWarningLight(_ name: String, cleared: Bool, in inspectionID: UUID) {
        change(inspectionID) { inspection in
            let record = inspection.record(.interior)
            var off = Set(record.warningLightsCleared == true ? record.warningLights : record.clearedLights ?? [])
            if cleared { off.insert(name) } else { off.remove(name) }
            let isAllOff = record.warningLights.allSatisfy(off.contains)
            inspection.update(.interior) {
                $0.clearedLights = off.sorted()
                $0.confirmedLights = $0.confirmedLights?.filter { $0 != name }
                $0.calmLights = $0.calmLights?.filter { $0 != name }
                $0.steadyLights = $0.steadyLights?.filter { $0 != name }
                $0.warningLightsCleared = isAllOff
            }
            for i in inspection.findings.indices where inspection.findings[i].station == .interior && inspection.findings[i].kind == "warning_light" {
                if WarningLamp.isNamed(name, in: inspection.findings[i]) { inspection.findings[i].dismissed = cleared }
            }
        }
    }

    /// „Ja, leuchtet auch bei gelöster Handbremse“ oder „Handbuch: nicht weiterfahren“: Jetzt gilt der Stopp.
    func confirmLight(_ name: String, in inspectionID: UUID) {
        setWarningLight(name, cleared: false, in: inspectionID)
        change(inspectionID) { $0.update(.interior) { $0.confirmedLights = Set($0.confirmedLights ?? []).union([name]).sorted() } }
    }

    /// „Handbuch: Weiterfahren erlaubt“: Die Leuchte bleibt stehen, ist aber kein möglicher Stopp mehr.
    func calmLight(_ name: String, in inspectionID: UUID) {
        setWarningLight(name, cleared: false, in: inspectionID)
        change(inspectionID) { $0.update(.interior) { $0.calmLights = Set($0.calmLights ?? []).union([name]).sorted() } }
    }

    /// Antwort auf „Blinkt sie?“ bei der Motorleuchte: Ja ist ein Stopp, Nein nimmt nur die Frage weg.
    func setBlinking(_ name: String, _ isBlinking: Bool, in inspectionID: UUID) {
        if isBlinking { return confirmLight(name, in: inspectionID) }
        setWarningLight(name, cleared: false, in: inspectionID)
        change(inspectionID) { $0.update(.interior) { $0.steadyLights = Set($0.steadyLights ?? []).union([name]).sorted() } }
    }

    /// Der Nutzer hat eine Achse nachgemessen (oder nimmt das zurück).
    func setTreadChecked(front: Bool, _ checked: Bool, in inspectionID: UUID) {
        change(inspectionID) { $0.update(.tires) { if front { $0.treadFrontChecked = checked } else { $0.treadRearChecked = checked } } }
    }

    /// Antwort auf „Ist das derselbe Schaden?“.
    func setSameDamage(_ link: Damage.Link, _ isSame: Bool, in inspectionID: UUID) {
        change(inspectionID) { $0.sameDamage = ($0.sameDamage ?? [:]).merging([link.id: isSame]) { $1 } }
    }

    /// Ausdrücklich ein neuer Rundgang; der alte Bericht bleibt. Ein noch leerer Rundgang wird wiederverwendet.
    func newInspection(for carID: UUID, now: Date = .now) -> Inspection {
        if let empty = data.inspections.first(where: { $0.carID == carID && $0.doneCount == 0 }) {
            change(empty.id) {
                $0.started = now
                $0.finished = nil
            }
            return self.inspection(empty.id) ?? empty
        }
        let fresh = Inspection(carID: carID, started: now)
        data.inspections.append(fresh)
        persist()
        return fresh
    }

    func skip(_ station: StationID, in inspectionID: UUID) {
        change(inspectionID) { $0.update(station) { $0.skipped = true } }
    }

    func finish(_ inspectionID: UUID, now: Date = .now) {
        change(inspectionID) { $0.finished = now }
    }

    /// Ergebnis einer Station übernehmen. Ersetzt frühere Funde dieser Station (neues Foto, neu ausgewertet).
    /// `countsAnalysis`: zählt als Auswertung (Gratis-Grenze, faire Grenze) – bei Neu-Auswertungen derselben Fotos nicht.
    /// Ein Beispiel-Ergebnis zählt nie und verbraucht die Gratis-Besichtigung nicht. Ein unklares Foto auch nicht, und es
    /// ersetzt kein früheres Ergebnis. Rückgabe: Wurde das Ergebnis übernommen?
    @discardableResult
    func apply(_ analysis: StationAnalysis, station: StationID, images: [UIImage], to inspectionID: UUID,
               isDemo: Bool, countsAnalysis: Bool, now: Date = .now) -> Bool {
        let unclear = analysis.isInconclusive
        // Kosten entstehen auch bei unklaren Fotos, darum zählen sie für die faire Grenze am Tag.
        if countsAnalysis, !isDemo { data.dailyAnalyses[Self.dayKey(now), default: 0] += 1 }
        let counts = countsAnalysis && !isDemo && !unclear
        let before = inspection(inspectionID)?.record(station)
        if unclear, before?.done == true {
            persist()
            return false
        }
        if counts, data.freeInspectionID == nil { data.freeInspectionID = inspectionID }
        let files = storePhotos(images, inspectionID: inspectionID, station: station)
        let old = before?.photos ?? []
        // Beispiel und echte Auswertung werden nie gemischt.
        let last = before.flatMap { $0.done && $0.isDemo == isDemo ? $0 : nil }
        var unused: [String] = []
        let isSaved = change(inspectionID) { inspection in
            let earlier = inspection.findings.filter { $0.station == station }
            inspection.findings.removeAll { $0.station == station }
            let found = analysis.findings(for: station, photoCount: images.isEmpty ? old.count : files.count)
            let merged: Merged
            if images.isEmpty {
                // Dieselben Fotos, neu ausgewertet: „Stimmt nicht“ und die Antwort zu doppelten Schäden gelten weiter.
                let kept = earlier.filter { $0.isCarried == true }
                merged = Merged(findings: Self.carried(from: earlier.filter { $0.isCarried != true }, to: found) + kept, photos: old)
            } else {
                merged = Self.merged(earlier: last == nil ? [] : earlier, found: found, station: station,
                                     sawFront: analysis.treadFront != nil, sawRear: analysis.treadRear != nil,
                                     keepsTread: Self.isLowTreadKept(last, analysis), old: old, new: files)
            }
            let photos = merged.photos
            unused = old.filter { !photos.contains($0) }
            inspection.findings.append(contentsOf: merged.findings)
            let active = inspection.warningLights
            // Eine rote Leuchte bleibt, bis der Nutzer antwortet; nur derselbe Hinweis unter anderem Namen ersetzt sie.
            let stops = station == .interior && last != nil ? active.filter { inspection.isStopLight($0) || inspection.lampLevel($0) == .look } : []
            let confirmed = Set(last?.confirmedLights ?? []).intersection(stops)
            var colors = analysis.lightColors, kinds = analysis.lightKinds
            func sign(_ light: String) -> LampSign { LampSign(name: light, color: colors[light], kind: kinds[light].flatMap(LampKind.init(rawValue:))) }
            // Neue Namen kommen in der Sprache von jetzt, eine behaltene Leuchte behält ihre.
            let spoken: String = LupeLanguage.answerCode
            let earlierLanguages: [String: String] = inspection.record(station).lightLanguages ?? [:]
            var languages: [String: String] = [:]
            for light in analysis.warningLights { languages[light] = spoken }
            var kept: [String] = [], stillConfirmed: Set<String> = []
            for light in stops {
                let old = inspection.sign(light), isConfirmed = confirmed.contains(light)
                let twins = analysis.warningLights.filter { old.isReplaced(by: sign($0), isConfirmed: isConfirmed) }
                if twins.isEmpty {
                    kept.append(light)
                    languages[light] = earlierLanguages[light]
                }
                // Was beim ersten Foto ernster aussah, bleibt so.
                for name in twins.isEmpty ? [light] : twins where twins.isEmpty || sign(name).level.rawValue < old.level.rawValue {
                    colors[name] = old.color
                    kinds[name] = old.kind?.rawValue
                }
                if isConfirmed {
                    let isBlinking = inspection.isBlinkAnswer(light)
                    stillConfirmed.formUnion(twins.isEmpty ? [light] : twins.filter { isBlinking || sign($0).isLitByHandbrake || sign($0).level == .look })
                }
            }
            let lights = analysis.warningLights + kept
            inspection.update(station) { record in
                record.done = !unclear
                record.skipped = false
                record.photos = photos
                // Ob der Tipp etwas nachzuholen verlangt oder nur ein Extra-Wunsch ist, entscheidet `Inspection.gaps`.
                record.retakeTip = analysis.retakeTip.trimmed.isEmpty ? nil : analysis.retakeTip
                record.summary = analysis.summary
                if counts { record.analyses += 1 }
                // Je Achse der niedrigste gesehene Wert: Das Foto der Hinterreifen sagt nichts über die vorderen.
                record.treadFrontMm = [last?.treadFrontMm, analysis.treadFront].compactMap { $0 }.min()
                record.treadRearMm = [last?.treadRearMm, analysis.treadRear].compactMap { $0 }.min()
                record.odometerKm = analysis.odometer ?? last?.odometerKm
                // „Ging aus“ gilt weiter, wenn dieselben Leuchten nur neu ausgewertet wurden.
                if Set(record.warningLights) != Set(lights) || !images.isEmpty {
                    record.warningLightsCleared = nil
                    record.clearedLights = nil
                }
                record.confirmedLights = stillConfirmed.isEmpty ? nil : stillConfirmed.sorted()
                record.warningLights = lights
                record.lightColors = colors.isEmpty ? nil : colors
                record.lightKinds = kinds.isEmpty ? nil : kinds
                record.lightLanguages = languages.isEmpty ? nil : languages
                // Im Handbuch steht nach dem nächsten Foto noch dasselbe.
                record.calmLights = record.calmLights?.filter(lights.contains)
                // Ob sie blinkt, kann beim nächsten Foto anders sein.
                record.steadyLights = images.isEmpty ? record.steadyLights?.filter(lights.contains) : nil
                record.analyzedAt = now
                record.isDemo = isDemo
            }
        }
        if !isDemo { notePaint(analysis.paintColor, station: station, inspectionID: inspectionID) }
        // Erst wenn der neue Stand gesichert ist: Bis dahin verweist die Datei noch auf die alten Fotos.
        if !images.isEmpty, isSaved { removePhotos(unused, inspectionID: inspectionID) }
        return !unclear
    }

    struct Merged {
        var findings: [Finding]
        var photos: [String]
    }

    /// Gilt ein früher gesehenes, zu niedriges Profil weiter, bleibt auch das Foto dazu.
    private static func isLowTreadKept(_ last: StationRecord?, _ new: StationAnalysis) -> Bool {
        [(last?.treadFrontMm, new.treadFront), (last?.treadRearMm, new.treadRear)].contains { old, new in
            guard let old, old < Rules.legalTreadMm else { return false }
            return new.map { $0 > old } ?? true
        }
    }

    /// Weiteres Foto derselben Station. Es bleiben: jede gesehene Gefahr und bei den Reifen alles zur Achse, die das neue Foto nicht zeigt.
    /// Sieht die KI dieselbe Stelle wieder, gilt der ernstere der beiden Funde. Was nicht stimmt, nimmt „Stimmt nicht“ heraus.
    nonisolated static func merged(earlier: [Finding], found: [Finding], station: StationID, sawFront: Bool, sawRear: Bool,
                                   keepsTread: Bool, old: [String], new: [String]) -> Merged {
        func isWheel(_ f: Finding) -> Bool { f.kind == "tire" || f.kind == "brake" }
        func isMatch(_ a: Finding, _ b: Finding) -> Bool {
            func agree(_ x: String?, _ y: String?) -> Bool {
                let vague: Set<String> = ["", "other", "unknown"]
                guard let x, let y, !vague.contains(x), !vague.contains(y) else { return true }
                return x == y
            }
            // Ein Stopp verschwindet nur hinter demselben Stopp.
            if a.kind == "warning_light", b.kind == "warning_light" { return LampSign(name: b.title).isReplaced(by: LampSign(name: a.title)) }
            if b.severity == .critical, WarningLamp.isBrakeDefect(b) != WarningLamp.isBrakeDefect(a) { return false }
            return a.kind == b.kind && (a.title == b.title || (agree(a.part, b.part) && agree(a.side, b.side)))
        }
        let sees = (front: sawFront || found.contains { CarPart.of($0) == .frontWheel }, rear: sawRear || found.contains { CarPart.of($0) == .rearWheel })
        func isUnseenAxle(_ f: Finding) -> Bool {
            guard station == .tires else { return false }
            switch CarPart.of(f) {
            case .frontWheel: return !sees.front
            case .rearWheel: return !sees.rear
            default: return !(sees.front && sees.rear)
            }
        }
        /// Ohne Fundstelle gilt das erste Foto, wie bei `image(of:)`.
        func photo(_ f: Finding) -> String? { old.indices.contains(f.photoIndex ?? 0) ? old[f.photoIndex ?? 0] : nil }
        var result = found
        var kept: [Finding] = []
        for finding in earlier where !finding.dismissed {
            let isRedLamp = finding.kind == "warning_light" && WarningLamp.level(finding.title) == .stop
            let isDanger = finding.severity == .critical || isRedLamp || (isWheel(finding) && finding.isFlag)
            guard isDanger || isUnseenAxle(finding) else { continue }
            let twins = result.filter { isMatch($0, finding) }
            if twins.contains(where: { $0.severity.rank >= finding.severity.rank }) { continue }
            result.removeAll { twin in twins.contains { $0.id == twin.id } }
            kept.append(finding)
        }
        let needed = Set(kept.compactMap { photo($0) })
        // Höchstens vier frühere Fotos ohne eigenen Fund; die mit Fund bleiben immer.
        let spare = station == .tires && (keepsTread || !(sees.front && sees.rear)) ? Set(old.filter { !needed.contains($0) }.prefix(4)) : []
        let photos = new + old.filter { (needed.contains($0) || spare.contains($0)) && !new.contains($0) }
        for i in kept.indices {
            kept[i].isCarried = true
            kept[i].photoIndex = photo(kept[i]).flatMap { photos.firstIndex(of: $0) }
        }
        return Merged(findings: result + kept, photos: photos)
    }

    /// Neue Funde derselben Fotos den früheren zuordnen: gleicher Titel und gleiche Art, sonst Art, Bauteil und Seite, wenn es je genau
    /// einen gibt. Zugeordnete behalten Kennung und „Stimmt nicht“; wird ein Fund ernster, zählt er wieder.
    nonisolated static func carried(from earlier: [Finding], to found: [Finding]) -> [Finding] {
        func spot(_ f: Finding) -> String { [f.kind, f.part ?? "", f.side ?? ""].joined(separator: "|") }
        var rest = earlier
        var result = found
        var open: [Int] = []
        for i in found.indices {
            if let j = rest.firstIndex(where: { $0.title == found[i].title && $0.kind == found[i].kind }) {
                result[i] = keeping(rest.remove(at: j), in: found[i])
            } else {
                open.append(i)
            }
        }
        for i in open {
            let old = rest.filter { spot($0) == spot(found[i]) }
            guard old.count == 1, open.filter({ spot(found[$0]) == spot(found[i]) }).count == 1 else { continue }
            result[i] = keeping(old[0], in: found[i])
        }
        return result
    }

    nonisolated private static func keeping(_ old: Finding, in new: Finding) -> Finding {
        var result = new
        result.id = old.id
        result.dismissed = old.dismissed && new.severity.rank <= old.severity.rank
        return result
    }

    /// Lackfarbe vom Foto übernehmen, solange keine feststeht. Was im Formular gewählt ist, bleibt.
    private func notePaint(_ raw: String, station: StationID, inspectionID: UUID) {
        guard station.showsPaint, let paint = CarPaint.detected(raw), let carID = inspection(inspectionID)?.carID,
              let index = data.cars.firstIndex(where: { $0.id == carID }), data.cars[index].paint == nil else { return }
        data.cars[index].paint = paint
        persist()
    }

    /// Fund als „stimmt nicht“ markieren oder zurücknehmen.
    func setDismissed(_ findingID: UUID, in inspectionID: UUID, _ dismissed: Bool) {
        change(inspectionID) { inspection in
            guard let i = inspection.findings.firstIndex(where: { $0.id == findingID }) else { return }
            // „Stimmt nicht“ gilt dem Schaden: auch für denselben Fund von der Nachbarstation, sonst rückte der nach.
            let twins = dismissed ? inspection.damageLinks.filter { $0.isMerged && !$0.asks && [$0.first.id, $0.second.id].contains(findingID) }
                .flatMap { [$0.first.id, $0.second.id] } : []
            inspection.findings[i].dismissed = dismissed
            for j in inspection.findings.indices where twins.contains(inspection.findings[j].id) { inspection.findings[j].dismissed = true }
        }
    }

    func toggle(_ key: String, car: UUID?) {
        let k = Self.checkKey(key, car: car)
        if data.checked.contains(k) { data.checked.remove(k) } else { data.checked.insert(k) }
        persist()
    }

    func deleteInspection(_ id: UUID) {
        data.inspections.removeAll { $0.id == id }
        try? FileManager.default.removeItem(at: photoRoot.appendingPathComponent(id.uuidString, isDirectory: true))
        persist()
    }

    /// Ein Auto mit allen Rundgängen, Fotos und Häkchen löschen.
    func deleteCar(_ id: UUID) {
        for inspection in data.inspections where inspection.carID == id {
            try? FileManager.default.removeItem(at: photoRoot.appendingPathComponent(inspection.id.uuidString, isDirectory: true))
        }
        data.inspections.removeAll { $0.carID == id }
        data.checked = data.checked.filter { !$0.hasPrefix(id.uuidString + "|") }
        data.cars.removeAll { $0.id == id }
        if data.currentCarID == id { data.currentCarID = activeCars.first?.id }
        persist()
    }

    /// Alles löschen (Profil): Autos, Berichte, Fotos, Häkchen, angefangene Eingaben, geteilte PDF-Dateien und beiseitegelegte
    /// Sicherungen. Es bleibt nur, dass die Gratis-Besichtigung verbraucht ist.
    func deleteAll() {
        reloadIfLocked()
        imageCache.removeAllObjects()
        let free = data.freeInspectionID
        data = GarageData()
        data.freeInspectionID = free
        try? FileManager.default.removeItem(at: directory)
        isLocked = false
        photoError = nil
        CarDraft.clear()
        ReportExport.cleanUp()
        UserDefaults.standard.removeObject(forKey: LookVariant.storageKey)
        persist()
    }

    func photoURL(_ name: String, inspectionID: UUID) -> URL {
        photoRoot.appendingPathComponent(inspectionID.uuidString, isDirectory: true).appendingPathComponent(name)
    }

    func image(_ name: String, inspectionID: UUID) -> UIImage? {
        let url = photoURL(name, inspectionID: inspectionID)
        if let known = imageCache.object(forKey: url.path as NSString) { return known }
        guard let image = UIImage(contentsOfFile: url.path) else { return nil }
        imageCache.setObject(image, forKey: url.path as NSString)
        return image
    }

    /// Foto, auf dem ein Fund zu sehen ist: das mit der Fundstelle, sonst das erste der Station.
    func image(of finding: Finding, in inspection: Inspection) -> UIImage? {
        let names = inspection.record(finding.station).photos
        let index = finding.photoIndex ?? 0
        return names.indices.contains(index) ? image(names[index], inspectionID: inspection.id) : nil
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Beispiel-Autos und -Berichte. Jedes Mal derselbe Stand, auch wenn ein früheres
    /// Foto im selben Simulator schon einen Rundgang angefangen hat. `photos`: Beispielbild je Besichtigung und Station.
    func importDemo(cars: [Car], inspections: [Inspection], photos: [UUID: [StationID: UIImage]] = [:]) {
        data.cars = cars
        data.inspections = inspections
        data.currentCarID = cars.first?.id
        for (id, stations) in photos {
            for (station, image) in stations {
                let files = storePhotos([image], inspectionID: id, station: station)
                change(id) { $0.update(station) { $0.photos = files } }
            }
        }
        persist()
    }

    // MARK: Datei

    /// `false`: nicht gesichert.
    @discardableResult
    private func change(_ inspectionID: UUID, _ body: (inout Inspection) -> Void) -> Bool {
        guard let index = data.inspections.firstIndex(where: { $0.id == inspectionID }) else { return false }
        body(&data.inspections[index])
        return persist()
    }

    private func storePhotos(_ images: [UIImage], inspectionID: UUID, station: StationID) -> [String] {
        guard !images.isEmpty else { return [] }
        photoError = nil
        imageCache.removeAllObjects()
        let folder = photoRoot.appendingPathComponent(inspectionID.uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let stamp = Int(Date().timeIntervalSince1970)
        var names: [String] = []
        for (index, image) in images.prefix(4).enumerated() {
            // Mit Zufallsteil: Zwei Aufnahmen in derselben Sekunde dürfen sich nicht überschreiben.
            let name = "\(station.rawValue)-\(stamp)-\(index)-\(UUID().uuidString.prefix(6)).jpg"
            guard let jpeg = Self.downscaled(image).jpegData(compressionQuality: 0.7) else { continue }
            do {
                try jpeg.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
                names.append(name)
            } catch {
                photoError = error.localizedDescription
            }
        }
        return names
    }

    private func removePhotos(_ names: [String], inspectionID: UUID) {
        for name in names { try? FileManager.default.removeItem(at: photoURL(name, inspectionID: inspectionID)) }
    }

    /// Fotos verkleinert ablegen (längste Seite 1600 px), damit der Speicher nicht vollläuft.
    private static func downscaled(_ image: UIImage) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        guard longest > 1600 else { return image }
        let scale = 1600 / longest
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    /// Noch einmal lesen, wenn die Datei beim Start gesperrt war (App im Vordergrund, vor dem Speichern).
    func reloadIfLocked() {
        guard isLocked else { return }
        load()
        // Was inzwischen dazugekommen ist, war bis hierhin nur im Arbeitsspeicher.
        if !isLocked { persist() }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            isLocked = false
            return
        }
        let raw: Data
        do {
            raw = try Data(contentsOf: fileURL)
        } catch {
            // Da, aber gerade nicht lesbar: weder leer überschreiben noch beiseitelegen, sondern später erneut lesen.
            isLocked = true
            lastError = error.localizedDescription
            return
        }
        isLocked = false
        do {
            let stored = try JSONDecoder().decode(GarageData.self, from: raw)
            data = Self.merged(stored: stored, unsaved: data)
            syncListedKm()
            lastError = nil
        } catch {
            // Unlesbare Datei nicht überschreiben: beiseitelegen, leer weitermachen.
            let backup = directory.appendingPathComponent("garage-unlesbar-\(Int(Date().timeIntervalSince1970)).json")
            lastError = error.localizedDescription
            // Ließ sie sich nicht beiseitelegen, darf auch nichts darüber geschrieben werden.
            do { try FileManager.default.moveItem(at: fileURL, to: backup) } catch { isLocked = true }
        }
    }

    /// Gelesener Stand plus alles, was bei gesperrter Datei schon angelegt wurde. Reine Rechnung (getestet).
    nonisolated static func merged(stored: GarageData, unsaved: GarageData) -> GarageData {
        var all = stored
        all.cars += unsaved.cars.filter { car in !stored.cars.contains { $0.id == car.id } }
        all.inspections += unsaved.inspections.filter { inspection in !stored.inspections.contains { $0.id == inspection.id } }
        all.checked.formUnion(unsaved.checked)
        all.currentCarID = unsaved.currentCarID ?? stored.currentCarID
        all.freeInspectionID = stored.freeInspectionID ?? unsaved.freeInspectionID
        all.dailyAnalyses.merge(unsaved.dailyAnalyses) { $0 + $1 }
        return all
    }

    /// Kilometer laut Inserat an jeden Rundgang heften, damit Station, Karte, Bericht und Vergleich dasselbe sagen.
    private func syncListedKm() {
        for i in data.inspections.indices {
            let km = car(data.inspections[i].carID)?.mileageKm
            if data.inspections[i].listedKm != km { data.inspections[i].listedKm = km }
        }
    }

    /// `false`: nicht gesichert, der Grund steht in `lastError`.
    @discardableResult
    private func persist() -> Bool {
        if isLocked {
            load()
            guard !isLocked else { return false }
        }
        syncListedKm()
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let raw = try JSONEncoder().encode(data)
            try raw.write(to: fileURL, options: [.atomic, .completeFileProtection])
            lastError = photoError
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }
}
