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

    /// Erstzulassung als Datum (Monatsanfang), aus „03/2016“, „3.2016“ oder „2016“.
    var firstRegistrationDate: Date? { Car.parseRegistration(firstRegistration) }

    var registrationYear: Int? {
        firstRegistrationDate.map { Calendar(identifier: .gregorian).component(.year, from: $0) }
    }

    static func parseRegistration(_ text: String) -> Date? {
        let parts = text.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        var month = 1
        var year: Int?
        if parts.count >= 2 {
            month = parts[0]
            year = parts[1]
        } else if parts.count == 1 {
            year = parts[0]
        }
        guard var y = year, (1...12).contains(month) else { return nil }
        if y < 100 { y += y > 50 ? 1900 : 2000 }
        guard (1950...2100).contains(y) else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal.date(from: DateComponents(year: y, month: month, day: 1))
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
    /// Letzter Fehler beim Speichern (wird im Profil gezeigt).
    private(set) var lastError: String?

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

    /// Alle Rundgänge, neueste zuerst.
    var inspections: [Inspection] { data.inspections.sorted { $0.started > $1.started } }
    /// Berichte: Rundgänge mit mindestens einer ausgewerteten Station.
    var reports: [Inspection] { inspections.filter { $0.doneCount > 0 } }

    /// Angefangener Rundgang (noch nicht alle Stationen fertig oder übersprungen, nicht abgeschlossen).
    var runningInspection: Inspection? {
        inspections.first { $0.finished == nil && $0.nextOpen(after: nil) != nil && $0.doneCount > 0 }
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

    /// Ergebnis einer Station übernehmen. Ersetzt frühere Befunde dieser Station (neues Foto, neu ausgewertet).
    /// `countsAnalysis`: zählt als Auswertung (Gratis-Grenze, faire Grenze) – bei Neu-Auswertungen derselben Fotos nicht.
    /// Ein Beispiel-Ergebnis zählt nie und verbraucht die Gratis-Besichtigung nicht.
    func apply(_ analysis: StationAnalysis, station: StationID, images: [UIImage], to inspectionID: UUID,
               isDemo: Bool, countsAnalysis: Bool, now: Date = .now) {
        let files = storePhotos(images, inspectionID: inspectionID, station: station)
        let counts = countsAnalysis && !isDemo
        let unclear = analysis.isInconclusive
        if counts {
            if data.freeInspectionID == nil { data.freeInspectionID = inspectionID }
            data.dailyAnalyses[Self.dayKey(now), default: 0] += 1
        }
        let old = inspection(inspectionID)?.record(station).photos ?? []
        change(inspectionID) { inspection in
            inspection.findings.removeAll { $0.station == station }
            let photos = files.isEmpty ? old : files
            inspection.findings.append(contentsOf: analysis.findings(for: station, photoCount: photos.count))
            inspection.update(station) { record in
                record.done = !unclear
                record.skipped = false
                record.photos = photos
                record.retakeTip = unclear ? analysis.retakeTip : nil
                record.summary = analysis.summary
                if counts { record.analyses += 1 }
                record.treadFrontMm = analysis.treadFront
                record.treadRearMm = analysis.treadRear
                record.odometerKm = analysis.odometer
                record.warningLights = analysis.warningLights
                record.analyzedAt = now
                record.isDemo = isDemo
            }
        }
        if !files.isEmpty { removePhotos(old.filter { !files.contains($0) }, inspectionID: inspectionID) }
    }

    /// Befund als „stimmt nicht“ markieren oder zurücknehmen.
    func setDismissed(_ findingID: UUID, in inspectionID: UUID, _ dismissed: Bool) {
        change(inspectionID) { inspection in
            if let i = inspection.findings.firstIndex(where: { $0.id == findingID }) { inspection.findings[i].dismissed = dismissed }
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
        let free = data.freeInspectionID
        data = GarageData()
        data.freeInspectionID = free
        try? FileManager.default.removeItem(at: directory)
        CarDraft.clear()
        ReportExport.cleanUp()
        persist()
    }

    func photoURL(_ name: String, inspectionID: UUID) -> URL {
        photoRoot.appendingPathComponent(inspectionID.uuidString, isDirectory: true).appendingPathComponent(name)
    }

    func image(_ name: String, inspectionID: UUID) -> UIImage? {
        UIImage(contentsOfFile: photoURL(name, inspectionID: inspectionID).path)
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): Beispiel-Autos und -Berichte ohne Fotos.
    func importDemo(cars: [Car], inspections: [Inspection]) {
        // Nur für Bildschirmfotos (`-seedDemo YES`): jedes Mal derselbe Stand, auch wenn ein früheres Foto
        // (z. B. „6-ergebnis“) im selben Simulator schon einen Rundgang angefangen hat.
        data.inspections.removeAll()
        data.cars = cars
        data.inspections = inspections
        data.currentCarID = cars.first?.id
        // Beispielfoto beim ersten Befund mit Fundstelle, damit der Bericht zeigt, wie er mit Fotos aussieht.
        if let sample = SamplePhoto.image {
            for inspection in inspections {
                for finding in inspection.findings where finding.spot != nil {
                    let files = storePhotos([sample], inspectionID: inspection.id, station: finding.station)
                    change(inspection.id) { $0.update(finding.station) { $0.photos = files } }
                    break
                }
            }
        }
        persist()
    }

    // MARK: Datei

    private func change(_ inspectionID: UUID, _ body: (inout Inspection) -> Void) {
        guard let index = data.inspections.firstIndex(where: { $0.id == inspectionID }) else { return }
        body(&data.inspections[index])
        persist()
    }

    private func storePhotos(_ images: [UIImage], inspectionID: UUID, station: StationID) -> [String] {
        guard !images.isEmpty else { return [] }
        let folder = photoRoot.appendingPathComponent(inspectionID.uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let stamp = Int(Date().timeIntervalSince1970)
        var names: [String] = []
        for (index, image) in images.prefix(4).enumerated() {
            let name = "\(station.rawValue)-\(stamp)-\(index).jpg"
            guard let jpeg = Self.downscaled(image).jpegData(compressionQuality: 0.7) else { continue }
            do {
                try jpeg.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
                names.append(name)
            } catch {
                lastError = error.localizedDescription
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

    private func load() {
        guard let raw = try? Data(contentsOf: fileURL) else { return }
        do {
            data = try JSONDecoder().decode(GarageData.self, from: raw)
        } catch {
            // Unlesbare Datei nicht überschreiben: beiseitelegen, leer weitermachen.
            let backup = directory.appendingPathComponent("garage-unlesbar-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: fileURL, to: backup)
            lastError = error.localizedDescription
        }
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let raw = try JSONEncoder().encode(data)
            try raw.write(to: fileURL, options: [.atomic, .completeFileProtection])
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }
}
