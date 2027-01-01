import Foundation
import Observation
import PhotoCore

/// Fahrtenbuch auf dem Gerät: das unveränderliche Buch (Kern `SealedBook`) plus Einstellungen.
/// Jede Änderung einer Fahrt ist eine Korrekturzeile mit Grund; nichts wird überschrieben (A4).
@MainActor
@Observable
final class LogbookStore {
    private var book: SealedBook
    private let bookName: String
    private let directory: URL?
    private let defaults: UserDefaults

    /// Gültiger Stand je ursprünglicher Zeile (Schlüssel = Nummer der Zeile im Buch).
    private(set) var items: [Int: BookItem] = [:]
    private(set) var vehicles: [Vehicle] = []
    private(set) var places: [Place] = []
    private(set) var workHours = WorkHours()
    private(set) var activeVehicleID: String
    /// Laufende Aufzeichnung („Fahrt starten“): Startzeit und Tachostand.
    private(set) var running: Trip?
    /// Letzter Fehler beim Speichern (z. B. Kette gebrochen).
    private(set) var lastError: String?
    /// Zählt jeden Fehler. Damit zeigt eine Seite nur, was seit ihrem Öffnen geschah (`error(since:)`).
    private(set) var errorCount = 0
    /// „Alle Daten löschen“ ist gescheitert. Der Kern wechselt danach zur Begrüßung, darum meldet es `WegbuchApp`.
    var deleteFailed = false
    /// Zeitpunkt der letzten exportierten Datensicherung (nur hier vermerkt; wo die Datei liegt, weiß die App nicht).
    private(set) var lastBackup: Date?
    /// Einordnungen, die noch zurückgenommen werden können (5 Sekunden, `PendingSorts`). Erst danach stehen sie im Buch.
    private(set) var pending = PendingSorts()
    @ObservationIgnored private var pendingTask: Task<Void, Never>?
    /// Planung der Erinnerungen läuft nacheinander, damit sich zwei Aufrufe nicht überholen.
    @ObservationIgnored private var reminderTask: Task<Void, Never>?
    /// Zählt bei Tageswechsel und beim Öffnen der App hoch; Ansichten mit Fristen und Datum lesen ihn und zeichnen neu.
    private(set) var dayStamp = 0
    /// Datei ist beim letzten Lesen gesperrt gewesen bzw. war beschädigt (Hinweis im Eingang).
    private(set) var fileState: SealedBook.FileState = .ready

    private enum Keys {
        static let vehicles = "wb.vehicles"
        static let places = "wb.places"
        static let workHours = "wb.workHours"
        static let activeVehicle = "wb.activeVehicle"
        static let running = "wb.running"
        static let lastBackup = "wb.lastBackup"
    }

    init(bookName: String = "wegbuch", directory: URL? = nil, defaults: UserDefaults = .standard) {
        let book = Self.makeBook(bookName, directory)
        self.book = book
        self.bookName = bookName
        self.directory = directory
        self.defaults = defaults
        self.activeVehicleID = defaults.string(forKey: Keys.activeVehicle) ?? ""
        fileState = book.fileState
        loadSettings()
        reload()
    }

    /// Dateischutz „bis zum ersten Entsperren“: Die Fahrterkennung schreibt auch, während das iPhone gesperrt ist.
    private static func makeBook(_ name: String, _ directory: URL?) -> SealedBook {
        SealedBook(name: name, directory: directory, protection: .completeFileProtectionUntilFirstUserAuthentication)
    }

    /// Fahrzeuge, Orte und Zeiten lesen. Ist das iPhone seit dem Einschalten noch gesperrt, werden keine Vorgaben
    /// gespeichert, sonst würden sie die echten Einstellungen ersetzen.
    private func loadSettings() {
        activeVehicleID = defaults.string(forKey: Keys.activeVehicle) ?? ""
        vehicles = Self.load([Vehicle].self, defaults, Keys.vehicles) ?? []
        places = Self.load([Place].self, defaults, Keys.places) ?? []
        workHours = Self.load(WorkHours.self, defaults, Keys.workHours) ?? WorkHours()
        running = Self.load(Trip.self, defaults, Keys.running)
        let backupTime = defaults.double(forKey: Keys.lastBackup)
        lastBackup = backupTime > 0 ? Date(timeIntervalSince1970: backupTime) : nil
        let locked = book.fileState == .locked
        if vehicles.isEmpty {
            vehicles = [Vehicle(name: T("vehicle.default"), plate: "")]
            if !locked { save(vehicles, Keys.vehicles) }
        }
        if !locked { localizeDefaultNames() }
        if !vehicles.contains(where: { $0.id == activeVehicleID }) { activeVehicleID = vehicles[0].id }
    }

    /// Beim Öffnen der App, bei Tageswechsel und nach einem Sprachwechsel: gesperrtes Buch neu lesen,
    /// Fristen und Datum auffrischen, Erinnerungen neu planen.
    func refresh() {
        if book.fileState == .locked, book.reload() {
            loadSettings()
            lastError = nil
            reload()
        }
        fileState = book.fileState
        localizeDefaultNames()
        dayStamp += 1
        planReminders()
    }

    /// Voreingestellte Fahrzeugnamen („Mein Auto“, „My car“ …) folgen der aktuellen Sprache; selbst vergebene Namen bleiben.
    private func localizeDefaultNames() {
        guard book.fileState != .locked else { return }
        let current = T("vehicle.default")
        var changed = false
        for i in vehicles.indices where Self.defaultVehicleNames.contains(vehicles[i].name) && vehicles[i].name != current {
            vehicles[i].name = current
            changed = true
        }
        if changed { save(vehicles, Keys.vehicles) }
    }

    /// Wert von „vehicle.default“ in allen 8 Sprachen (werkzeuge/texte.py).
    static let defaultVehicleNames: Set<String> = ["Mein Auto", "My car", "Ma voiture", "Mi coche", "La mia auto", "O meu carro", "Mijn auto", "Mój samochód"]

    func selectVehicle(_ id: String) {
        activeVehicleID = id
        defaults.set(id, forKey: Keys.activeVehicle)
    }

    // MARK: Lesen

    var trips: [Trip] {
        items.values.compactMap(\.trip)
            .sorted { Trip.inOrder($1, $0) }
    }

    /// Fahrten für das Band: Eingetragene, die noch zurückgenommen werden können, haben schon ihre Farbe.
    var roadTrips: [Trip] { pending.showing(trips) }

    var readings: [OdometerReading] {
        items.values.compactMap(\.reading)
            .filter { !($0.deleted ?? false) }
            .sorted { $0.time > $1.time }
    }

    /// Abgelesene Stände mit ihrer Zeile im Buch, neueste zuerst.
    var readingLines: [ReadingLine] {
        items.compactMap { element -> ReadingLine? in
            guard let reading = element.value.reading, !(reading.deleted ?? false) else { return nil }
            return ReadingLine(index: element.key, reading: reading)
        }
        .sorted { $0.reading.time > $1.reading.time }
    }

    /// Eingeordnete Fahrten, denen noch Pflichtangaben fehlen (z. B. per Wisch oder Mitteilung eingeordnet).
    var incompleteTrips: [Trip] {
        let waiting = Set(pending.trips.map(\.id))
        return trips
            .filter { !$0.deleted && $0.purpose != nil && !waiting.contains($0.id) && !Rules.missing($0).isEmpty }
            .sorted(by: Trip.endsInOrder)
    }

    /// Offene Fahrten im Eingang; gerade eingeordnete (noch rückgängig zu machende) zählen nicht mehr dazu.
    var openTrips: [Trip] { pending.hiding(Rules.inbox(trips)) }

    var activeVehicle: Vehicle? { vehicles.first { $0.id == activeVehicleID } }

    /// Fahrzeug für neue Fahrten: das gewählte, außer es ist stillgelegt.
    var drivingVehicleID: String {
        if let active = activeVehicle, !active.isRetired { return active.id }
        return vehicles.first { !$0.isRetired }?.id ?? activeVehicleID
    }

    var drivingVehicle: Vehicle? { vehicle(drivingVehicleID) }

    /// Fahrzeuge, für die neue Fahrten eingetragen werden können.
    var usableVehicles: [Vehicle] { vehicles.filter { !$0.isRetired } }

    func hasEntries(vehicleID: String) -> Bool {
        items.values.contains { $0.trip?.vehicleID == vehicleID || $0.reading?.vehicleID == vehicleID }
    }

    func vehicle(_ id: String) -> Vehicle? { vehicles.first { $0.id == id } }

    /// Prüfergebnis der Kette: `nil` = unverändert.
    private(set) var chainProblem: SealedChain.Problem?
    var chain: SealedChain { book.chain }
    var headHash: String { book.headHash }

    /// So oft wurde in dieses Buch eine Sicherung eingelesen (jede steht als Zeile im Protokoll).
    var restoredCount: Int { items.values.filter { $0.event != nil }.count }

    /// Nummer der ursprünglichen Zeile einer Fahrt.
    func index(of tripID: UUID) -> Int? {
        items.first { $0.value.trip?.id == tripID }?.key
    }

    /// Änderungen (Korrekturzeilen) einer Fahrt, älteste zuerst.
    func history(of tripID: UUID) -> [SealedEntry] {
        guard let index = index(of: tripID) else { return [] }
        return book.chain.corrections(of: index)
    }

    /// Änderungen einer Fahrt mit altem und neuem Wert, älteste zuerst.
    func changeLines(of tripID: UUID) -> [ChangeLine] {
        guard let index = index(of: tripID) else { return [] }
        let known = vehicles
        return ChangeLog.lines(first: book.chain.entries[index], corrections: history(of: tripID), vehicleName: { id in
            known.first { $0.id == id }?.name ?? "–"
        })
    }

    func suggestion(for trip: Trip) -> (purpose: Purpose, reason: String, partner: String) {
        Rules.suggestion(for: trip, history: trips, places: places, workHours: workHours)
    }

    func suggestedOdoStart(vehicleID: String) -> Double? {
        Rules.suggestedOdoStart(trips: trips, readings: readings, vehicleID: vehicleID)
    }

    /// Vorschlag für den Stand beim Losfahren jetzt: letzter Stand und dazu die Fahrten ohne Tachostand seither.
    func startStand(vehicleID: String, now: Date = WegClock.now) -> Double? {
        let time: Double = now.timeIntervalSince1970
        return Rules.odoBefore(Trip(vehicleID: vehicleID, startTime: time, endTime: time), trips: trips, readings: readings)
            ?? suggestedOdoStart(vehicleID: vehicleID)
    }

    /// Letzter Stand im Buch und sein Zeitpunkt.
    func latestStand(vehicleID: String) -> (value: Double, time: Double)? {
        Rules.latestStand(trips: trips, readings: readings, vehicleID: vehicleID)
    }

    /// Neue Fahrten im Monat für die Gratis-Grenze. Es zählt der Tag des Eintrags, nicht der Tag der Fahrt.
    func tripsThisMonth(now: Date = WegClock.now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let entries = book.chain.entries
        return items.filter { element in
            guard let trip = element.value.trip, !trip.deleted, entries.indices.contains(element.key) else { return false }
            return calendar.isDate(entries[element.key].date, equalTo: now, toGranularity: .month)
        }.count
    }

    /// Fahrten, die seit `date` neu ins Buch kamen (Zeitpunkt des Eintrags, nicht der Fahrt); ohne Datum alle Fahrten.
    func tripsAdded(since date: Date?) -> Int {
        let entryDates = Dictionary(book.chain.entries.map { ($0.index, $0.date) }, uniquingKeysWith: { first, _ in first })
        return items.filter { element in
            guard element.value.trip != nil else { return false }
            guard let date else { return true }
            return (entryDates[element.key] ?? .distantPast) > date
        }.count
    }

    // MARK: Datensicherung

    /// Merkt sich, dass der Nutzer die Sicherung gerade weitergegeben hat (Teilen-Menü abgeschlossen).
    func markBackedUp(now: Date = WegClock.now) {
        lastBackup = now
        defaults.set(now.timeIntervalSince1970, forKey: Keys.lastBackup)
    }

    /// Setzt eine Datensicherung ein. Nur mit unveränderter Kette; ersetzt Fahrten, Fahrzeuge, Orte und Arbeitszeiten.
    @discardableResult
    func restore(_ backup: BookBackup, now: Date = WegClock.now) -> Bool {
        // Eine laufende Aufzeichnung gehört zum jetzigen Buch: erst beenden, sonst ginge sie still verloren.
        guard running == nil else {
            fail(T("backup.restore.running"))
            return false
        }
        guard !backup.vehicles.isEmpty else {
            fail(T("backup.restore.bad"))
            return false
        }
        let event = BookEvent(backupTime: backup.created, replacedEntries: book.chain.entries.count, replacedHash: book.headHash)
        do {
            // Das Einlesen selbst steht als Zeile im Buch. Beides wird in einem Zug geschrieben: Gelingt das nicht, bleibt das bisherige Buch.
            var next = backup.chain
            _ = try next.append(Self.payload(BookItem.event(event)), at: now)
            try book.restore(next)
        } catch is SealedChain.Problem {
            fail(T("backup.restore.bad"))
            return false
        } catch {
            fail(T("error.save"))
            return false
        }
        pendingTask?.cancel()
        pendingTask = nil
        pending = PendingSorts()
        cancelRecording()
        vehicles = backup.vehicles
        save(vehicles, Keys.vehicles)
        places = backup.places
        save(places, Keys.places)
        saveWorkHours(backup.workHours)
        selectVehicle((vehicles.first { !$0.isRetired } ?? vehicles[0]).id)
        markBackedUp(now: Date(timeIntervalSince1970: backup.created))
        lastError = nil
        fileState = book.fileState
        reload()
        planReminders()
        return true
    }

    // MARK: Schreiben (nur anhängen)

    @discardableResult
    func add(_ trip: Trip, now: Date = WegClock.now) -> Bool {
        // Schon im Buch (zweiter Tipp, oder die App endete zwischen Speichern und Aufräumen): nicht doppelt eintragen.
        if index(of: trip.id) != nil { return true }
        var trip = trip
        if trip.purpose != nil && trip.classifiedTime == nil { trip.classifiedTime = now.timeIntervalSince1970 }
        if trip.timeZone == nil { trip.timeZone = TimeZone.current.identifier }
        // Eine Kopie oder der zweite Teil einer geteilten Fahrt übernimmt die Angabe nicht.
        trip.measureCheck = nil
        trip = Rules.inheritingEstimate(trip, trips: trips, readings: readings)
        return write { try book.append(BookItem.trip(trip), at: now) }
    }

    /// Automatisch erkannte Fahrt offen in den Eingang. Nichts wird verworfen, auch nicht bei laufender Aufzeichnung oder wenn sie
    /// sich mit einer anderen Fahrt überschneidet: Das zeigt die App an (`Rules.overlapping`), entscheiden muss ein Mensch.
    /// `.known`: steht schon im Buch. `.failed`: später noch einmal versuchen.
    func addDetected(_ drive: DetectedDrive, from: String, to: String, now: Date = WegClock.now) -> DetectedResult {
        if AutoTripRules.isSaved(drive, trips: trips) { return .known }
        let trip = AutoTripRules.trip(for: drive, vehicleID: drivingVehicleID, from: from, to: to)
        return add(trip, now: now) ? .added(trip) : .failed
    }

    enum DetectedResult: Equatable {
        case added(Trip)
        case known
        case failed
    }

    @discardableResult
    func addReading(_ reading: OdometerReading, now: Date = WegClock.now) -> Bool {
        write { try book.append(BookItem.odometer(reading), at: now) }
    }

    /// Berichtigt einen abgelesenen Stand (oder nimmt ihn aus der Zählung) als sichtbare Korrekturzeile.
    @discardableResult
    func correctReading(_ line: ReadingLine, to reading: OdometerReading, reason: String, now: Date = WegClock.now) -> Bool {
        guard items[line.index]?.reading != nil else { return false }
        return write { try book.correct(line.index, with: BookItem.odometer(reading), reason: reason, at: now) }
    }

    /// Gültige Bestätigungen „nur Messabweichung“.
    var checks: [DifferenceCheck] { items.values.compactMap(\.check).filter(\.isActive) }

    /// Bestätigt, dass in diesem Abschnitt keine Fahrt fehlt. Nichts wird umgerechnet; die Angabe steht als eigene Zeile mit Zeitpunkt im Buch.
    @discardableResult
    func confirmDifference(_ span: StandSpan, vehicleID: String, now: Date = WegClock.now) -> Bool {
        guard let check = Rules.check(span, trips: trips, readings: readings, vehicleID: vehicleID, now: now) else { return false }
        return write { try book.append(BookItem.check(check), at: now) }
    }

    /// Nimmt die Bestätigung zurück, als sichtbare Korrekturzeile.
    @discardableResult
    func withdrawCheck(_ span: StandSpan, vehicleID: String, now: Date = WegClock.now) -> Bool {
        guard let section = span.section, let found = items.first(where: {
            $0.value.check.map { $0.isActive && $0.vehicleID == vehicleID && $0.covers(section) } ?? false
        }), var check = found.value.check else { return false }
        check.withdrawn = true
        return write { try book.correct(found.key, with: BookItem.check(check), reason: T("reason.check.undone"), at: now) }
    }

    /// Hat sich in einem bestätigten Abschnitt eine Fahrt oder ein Stand geändert, fällt die Bestätigung weg, mit eigener Zeile zum
    /// selben Zeitpunkt. Misslingt das Schreiben, gilt sie trotzdem nicht: Der Prüfwert passt nicht mehr.
    private func dropOutdatedChecks() {
        let active = items.compactMap { item in item.value.check.flatMap { $0.isActive ? (index: item.key, check: $0) : nil } }
            .sorted { $0.index < $1.index }
        guard !active.isEmpty, let now = book.chain.entries.last?.date else { return }
        var valid: [String: [StandSection]] = [:]
        for id in Set(active.map(\.check.vehicleID)) {
            valid[id] = Rules.spans(trips, readings: readings, vehicleID: id, checks: checks).filter { $0.checkedTime != nil }.compactMap(\.section)
        }
        var changed = false
        for (index, check) in active where !(valid[check.vehicleID] ?? []).contains(where: check.covers) {
            var next = check
            next.withdrawn = true
            if (try? book.correct(index, with: BookItem.check(next), reason: T("reason.check.lapsed"), at: now)) != nil { changed = true }
        }
        if changed { reload() }
    }

    /// Ändert eine Fahrt als sichtbare Korrekturzeile mit Grund.
    @discardableResult
    func update(_ trip: Trip, reason: String, now: Date = WegClock.now) -> Bool {
        guard let index = index(of: trip.id) else { return false }
        var trip = trip
        if trip.purpose != nil && trip.classifiedTime == nil { trip.classifiedTime = now.timeIntervalSince1970 }
        // Nur bei neuem Startstand: Ein bestätigter Stand soll seinen Vermerk nicht zurückbekommen.
        if items[index]?.trip?.odoStart != trip.odoStart {
            trip = Rules.inheritingEstimate(trip, trips: trips, readings: readings)
        }
        let old: Trip? = items[index]?.trip
        // Jede andere Änderung hebt „Tacho stimmt, Messung war ungenau“ auf.
        if let old, old.measureCheck != nil, trip.measureCheck == old.measureCheck, trip != old { trip.measureCheck = nil }
        guard write({ try book.correct(index, with: BookItem.trip(trip), reason: reason, at: now) }) else { return false }
        if let old, !old.deleted, trip.deleted || old.vehicleID != trip.vehicleID {
            recalculate(vehicleID: old.vehicleID, from: old.startTime, now: now)
            if !trip.deleted { recalculate(vehicleID: trip.vehicleID, from: trip.startTime, inserted: trip.id, now: now) }
        }
        return true
    }

    /// Nach dem Umbuchen oder Löschen: Gerechnete Stände der Fahrten danach rücken nach, jeweils als sichtbare Korrekturzeile.
    /// Klappt eine Zeile nicht, bleibt ihr alter Stand stehen und die Lücke sichtbar.
    private func recalculate(vehicleID: String, from time: Double, inserted: UUID? = nil, now: Date) {
        for var trip in Rules.recalculated(trips, readings: readings, vehicleID: vehicleID, from: time, inserted: inserted) {
            trip.measureCheck = nil
            guard let index = index(of: trip.id),
                  write({ try book.correct(index, with: BookItem.trip(trip), reason: T("reason.recalculated"), at: now) }) else { return }
        }
    }

    /// Jemand hat am Tacho nachgesehen: Der gerechnete Stand stimmt. Der Vermerk geht in jeder Fahrt weg, die diesen Stand trägt
    /// (Ende der einen, Beginn der nächsten), jeweils als sichtbare Korrekturzeile.
    @discardableResult
    func confirmStand(_ value: Double, vehicleID: String, now: Date = WegClock.now) -> Bool {
        let marked = trips.filter { trip in
            !trip.deleted && trip.vehicleID == vehicleID
                && ((trip.startIsEstimated && trip.odoStart == value) || (trip.endIsEstimated && trip.odoEnd == value))
        }
        guard !marked.isEmpty else { return false }
        for trip in marked {
            var next = trip
            next.clearEstimate(value)
            next.confirmedStands = (next.confirmedStands ?? []) + [value]
            guard update(next, reason: T("reason.stand"), now: now) else { return false }
        }
        return true
    }

    /// „Tacho stimmt, Messung war ungenau“: eigene Angabe mit Datum. Beide Kilometerzahlen bleiben, wie sie sind.
    @discardableResult
    func confirmMeasure(_ id: UUID, now: Date = WegClock.now) -> Bool {
        guard var trip = trips.first(where: { $0.id == id }),
              let check = Rules.measureCheck(trip, trips: trips, readings: readings, now: now) else { return false }
        trip.measureCheck = check
        return update(trip, reason: T("trip.check"), now: now)
    }

    @discardableResult
    func withdrawMeasure(_ id: UUID, now: Date = WegClock.now) -> Bool {
        guard var trip = trips.first(where: { $0.id == id }), trip.measureCheck != nil else { return false }
        trip.measureCheck = nil
        return update(trip, reason: T("reason.check.undone"), now: now)
    }

    /// Ordnet eine offene Fahrt ein (Korrekturzeile „Eingeordnet“).
    @discardableResult
    func classify(_ trip: Trip, as purpose: Purpose, now: Date = WegClock.now) -> Bool {
        var next = Rules.applying(purpose, suggestion: suggestion(for: trip), to: trip)
        next.classifiedTime = now.timeIntervalSince1970
        return update(next, reason: T("reason.classified"), now: now)
    }

    /// Offene Fahrten, aufgeteilt in „vollständig mit Vorschlag“ und „braucht noch Angaben“ (`Rules.confirmable`).
    var confirmable: (ready: [Trip], incomplete: [Trip]) {
        Rules.confirmable(openTrips, history: trips, places: places, workHours: workHours)
    }

    /// Wie `confirmable`, mit den Fahrtarten, die jemand im Eingang schon selbst gewählt hat.
    func readyToConfirm(chosen: [UUID: Purpose]) -> (ready: [Trip], incomplete: [Trip]) {
        Rules.confirmable(openTrips, history: trips, places: places, workHours: workHours, chosen: chosen)
    }

    /// „N vollständige bestätigen“: nur offene Fahrten, bei denen nach dem Vorschlag keine Pflichtangabe fehlt.
    /// Unvollständige bleiben im Eingang. Die Aufteilung wird einmal vorab berechnet, damit sich Vorschläge
    /// während des Bestätigens nicht gegenseitig verschieben.
    @discardableResult
    func confirmAll(now: Date = WegClock.now) -> (confirmed: Int, skipped: Int) {
        let split = confirmable
        var count = 0
        for trip in split.ready {
            var next = trip
            next.classifiedTime = now.timeIntervalSince1970
            if update(next, reason: T("reason.classified"), now: now) { count += 1 }
        }
        return (count, split.incomplete.count)
    }

    // MARK: Einordnen mit „Rückgängig“

    /// Wisch im Eingang: ordnet ein wie `classify`, schreibt aber erst nach `PendingSorts.undoSeconds` ins Buch.
    func stageClassify(_ trip: Trip, as purpose: Purpose, now: Date = WegClock.now) {
        guard trip.isOpen else { return }
        var next = Rules.applying(purpose, suggestion: suggestion(for: trip), to: trip)
        next.classifiedTime = now.timeIntervalSince1970
        stage([next], now: now)
    }

    /// „N vollständige bestätigen“ mit „Rückgängig“: gleiche Auswahl wie `confirmAll`, Schreiben erst nach der Frist.
    /// `chosen`: selbst gewählte Fahrtarten gehen vor dem Vorschlag.
    @discardableResult
    func stageConfirmAll(chosen: [UUID: Purpose] = [:], now: Date = WegClock.now) -> (staged: Int, skipped: Int) {
        let split = readyToConfirm(chosen: chosen)
        let ready: [Trip] = split.ready.map { trip in
            var next = trip
            next.classifiedTime = now.timeIntervalSince1970
            return next
        }
        stage(ready, now: now)
        return (ready.count, split.incomplete.count)
    }

    /// „Rückgängig“: die wartenden Einordnungen verwerfen; die Fahrten sind wieder offen. Ins Buch kam nichts.
    @discardableResult
    func undoPending() -> Int {
        pendingTask?.cancel()
        pendingTask = nil
        let count = pending.undo()
        if count > 0 { planReminders() }
        return count
    }

    /// Schreibt die wartenden Einordnungen als Korrekturzeilen „Eingeordnet“ (nach 5 Sekunden, beim Verlassen des Eingangs oder der App).
    @discardableResult
    func commitPending(now: Date = WegClock.now) -> Int {
        pendingTask?.cancel()
        pendingTask = nil
        let staged = pending.take()
        var count = 0
        for trip in staged {
            let current = trips.first { $0.id == trip.id }
            guard let next = PendingSorts.committed(trip, current: current) else { continue }
            if update(next, reason: T("reason.classified"), now: now) { count += 1 }
        }
        return count
    }

    private func stage(_ sorted: [Trip], now: Date) {
        guard !sorted.isEmpty else { return }
        pending.stage(sorted, now: now)
        pendingTask?.cancel()
        // Bildschirmfotos halten die Leiste „Rückgängig“ fest.
        if WegShot.holdsUndo { return }
        pendingTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(PendingSorts.undoSeconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.commitPending()
        }
    }

    /// Teilt eine Fahrt an einem Zwischenhalt: erster Teil als Korrekturzeile „Aufgeteilt“, zweiter Teil als neue, offene Fahrt.
    @discardableResult
    func split(_ trip: Trip, afterKm km: Double, at time: Date, stop: String, now: Date = WegClock.now) -> Bool {
        guard let parts = Rules.split(trip, afterKm: km, at: time, stop: stop) else { return false }
        guard update(parts.0, reason: T("reason.split"), now: now) else { return false }
        return add(parts.1, now: now)
    }

    /// Führt eine Fahrt mit der direkt folgenden zusammen: die erste wird zur ganzen Fahrt (Korrekturzeile
    /// „Zusammengeführt“), die zweite gilt als gelöscht mit demselben Vermerk – beides bleibt im Protokoll sichtbar.
    @discardableResult
    func merge(_ first: Trip, with second: Trip, now: Date = WegClock.now) -> Bool {
        guard Rules.canMerge(first, with: second, readings: readings) else { return false }
        let merged = Rules.merge(first, with: second, limit: mergeLimit(first, second))
        guard update(merged, reason: T("reason.merged"), now: now) else { return false }
        return delete(second, reason: T("reason.merged"), now: now)
    }

    /// Nächster bekannter Stand nach der zweiten Fahrt (`Rules.merge`).
    func mergeLimit(_ first: Trip, _ second: Trip) -> Double? {
        first.odoEnd.flatMap { Rules.nextStand(after: second, from: $0, trips: trips.filter { $0.id != first.id }, readings: readings) }
    }

    /// Löschen bleibt sichtbar: Korrekturzeile mit Vermerk „gelöscht“. Gelöscht wird die gespeicherte Fassung,
    /// nicht der Entwurf aus dem Formular.
    @discardableResult
    func delete(_ trip: Trip, reason: String, now: Date = WegClock.now) -> Bool {
        var next = trips.first { $0.id == trip.id } ?? trip
        next.deleted = true
        return update(next, reason: reason, now: now)
    }

    // MARK: Fahrt starten / beenden

    func startRecording(odoStart: Double?, now: Date = WegClock.now) {
        let vehicleID = drivingVehicleID
        // Start ist das letzte bekannte Ziel dieses Fahrzeugs; im Einordnen änderbar.
        let from = trips.first { !$0.deleted && $0.vehicleID == vehicleID }?.to ?? ""
        var trip = Trip(vehicleID: vehicleID, startTime: now.timeIntervalSince1970, endTime: now.timeIntervalSince1970,
                        from: from, odoStart: odoStart, origin: .recorded)
        trip.timeZone = TimeZone.current.identifier
        trip = Rules.inheritingEstimate(trip, trips: trips, readings: readings)
        running = trip
        save(trip, Keys.running)
    }

    /// Beendet die Aufzeichnung mit dem Stand vom Start; die Fahrt landet offen im Eingang.
    @discardableResult
    func stopRecording(odoEnd: Double?, to: String, now: Date = WegClock.now) -> Bool {
        stopRecording(odoStart: running?.odoStart, odoEnd: odoEnd, to: to, now: now)
    }

    /// Wie oben, mit berichtigtem Startstand: Wurde vorher eine Fahrt nicht eingetragen, bleibt die Lücke davor sichtbar.
    @discardableResult
    func stopRecording(odoStart: Double?, odoEnd: Double?, to: String, now: Date = WegClock.now) -> Bool {
        guard var trip = running else { return false }
        trip.odoStart = odoStart
        trip.endTime = now.timeIntervalSince1970
        trip.odoEnd = odoEnd
        trip.to = to
        // Erst nach dem Speichern verwerfen, sonst wäre die Fahrt bei einem Fehler verloren.
        guard add(trip, now: now) else { return false }
        cancelRecording()
        return true
    }

    func cancelRecording() {
        running = nil
        defaults.removeObject(forKey: Keys.running)
    }

    // MARK: Einstellungen

    /// Speichert Fahrzeugdaten. Hat das Fahrzeug schon Einträge, steht jede Änderung an Name, Kennzeichen oder Stilllegung auch im
    /// Buch; lässt sie sich dort nicht festhalten, bleibt das Fahrzeug, wie es war (`false`).
    @discardableResult
    func saveVehicle(_ vehicle: Vehicle, now: Date = WegClock.now) -> Bool {
        if let i = vehicles.firstIndex(where: { $0.id == vehicle.id }) {
            guard record(vehicle, insteadOf: vehicles[i], now: now) else { return false }
            vehicles[i] = vehicle
        } else {
            vehicles.append(vehicle)
        }
        save(vehicles, Keys.vehicles)
        return true
    }

    /// Hält eine Änderung an den Fahrzeugdaten im Buch fest: beim ersten Mal den alten Stand als Zeile, dann die Korrektur.
    private func record(_ vehicle: Vehicle, insteadOf old: Vehicle, now: Date) -> Bool {
        let before = VehicleRecord(old)
        let after = VehicleRecord(vehicle)
        guard before != after, hasEntries(vehicleID: vehicle.id) else { return true }
        func line() -> Int? { items.first { $0.value.vehicle?.id == vehicle.id }?.key }
        if line() == nil {
            guard write({ try book.append(BookItem.vehicle(before), at: now) }) else { return false }
        }
        guard let index = line() else { return false }
        return write { try book.correct(index, with: BookItem.vehicle(after), reason: T("reason.vehicle"), at: now) }
    }

    /// Entfernt ein Fahrzeug. Hat es schon Einträge, wird es nur stillgelegt: Seine Fahrten und Berichte bleiben erreichbar.
    /// `false`: Es ließ sich nicht im Buch festhalten, das Fahrzeug bleibt, wie es war.
    @discardableResult
    func removeVehicle(_ id: String, now: Date = WegClock.now) -> Bool {
        guard let i = vehicles.firstIndex(where: { $0.id == id }) else { return true }
        guard vehicles.contains(where: { $0.id != id && !$0.isRetired }) else { return true }
        if hasEntries(vehicleID: id) {
            var next = vehicles[i]
            next.retired = true
            guard record(next, insteadOf: vehicles[i], now: now) else { return false }
            vehicles[i] = next
        } else {
            vehicles.remove(at: i)
        }
        if activeVehicleID == id { selectVehicle((vehicles.first { !$0.isRetired } ?? vehicles[0]).id) }
        save(vehicles, Keys.vehicles)
        return true
    }

    /// Stillgelegtes Fahrzeug wieder nutzen.
    func reviveVehicle(_ id: String, now: Date = WegClock.now) {
        guard let i = vehicles.firstIndex(where: { $0.id == id }) else { return }
        var next = vehicles[i]
        next.retired = nil
        guard record(next, insteadOf: vehicles[i], now: now) else { return }
        vehicles[i] = next
        save(vehicles, Keys.vehicles)
        selectVehicle(id)
    }

    func savePlace(_ place: Place) {
        if let i = places.firstIndex(where: { $0.id == place.id }) { places[i] = place } else { places.append(place) }
        save(places, Keys.places)
    }

    func removePlace(_ id: String) {
        places.removeAll { $0.id == id }
        save(places, Keys.places)
    }

    func saveWorkHours(_ hours: WorkHours) {
        workHours = hours
        save(hours, Keys.workHours)
    }

    /// „Alle Daten löschen“ im Profil: Buch, Einstellungen, geteilte Dateien und Mitteilungen dieser App vom Gerät entfernen.
    /// Zuerst das Buch: Lässt es sich nicht löschen, bleibt auch alles andere stehen (`false`), und `deleteFailed` sagt es.
    @discardableResult
    func deleteAll() -> Bool {
        let files = FileManager.default
        let base = directory ?? files.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SealedBooks", isDirectory: true)
        do {
            // Auch beiseitegelegte (beschädigte) Fassungen. Das Buch selbst zuletzt: Bis dahin fehlt keine Fahrt.
            if files.fileExists(atPath: base.path) {
                let own = try files.contentsOfDirectory(at: base, includingPropertiesForKeys: nil)
                    .filter { $0.lastPathComponent.hasPrefix(bookName + ".") }
                let current = bookName + ".json"
                for file in own.filter({ $0.lastPathComponent != current }) + own.filter({ $0.lastPathComponent == current }) {
                    try files.removeItem(at: file)
                }
            }
        } catch {
            deleteFailed = true
            return false
        }
        deleteFailed = false
        pendingTask?.cancel()
        pendingTask = nil
        pending = PendingSorts()
        ReportBuilder.removeFiles()
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("wb.") {
            defaults.removeObject(forKey: key)
        }
        defaults.removeObject(forKey: LookVariant.storageKey)
        book = Self.makeBook(bookName, directory)
        fileState = book.fileState
        lastError = nil
        lastBackup = nil
        vehicles = [Vehicle(name: T("vehicle.default"), plate: "")]
        save(vehicles, Keys.vehicles)
        places = []
        workHours = WorkHours()
        running = nil
        selectVehicle(vehicles[0].id)
        reload()
        let previous = reminderTask
        reminderTask = Task {
            await previous?.value
            await DueReminders.cancelAll(group: DeadlineReminders.group)
            await DueReminders.cancelAll(group: OdoReminders.group)
            await DueReminders.cancelAll(group: ReportReminders.group)
            await TripNotice.removeAll()
        }
        return true
    }

    /// Plant alle Erinnerungen neu, ein Aufruf nach dem anderen.
    func planReminders() {
        let open = openTrips
        let known = readings
        let previous = reminderTask
        reminderTask = Task {
            await previous?.value
            await DeadlineReminders.refresh(open: open)
            await OdoReminders.refresh(readings: known)
            await ReportReminders.refresh()
        }
    }

    // MARK: intern

    private func write(_ action: () throws -> SealedEntry) -> Bool {
        let wasLocked = book.fileState == .locked
        do {
            _ = try action()
            lastError = nil
            // Das Buch war gesperrt und ist gerade lesbar geworden: auch die Einstellungen neu lesen.
            if wasLocked { loadSettings() }
            fileState = book.fileState
            reload()
            dropOutdatedChecks()
            planReminders()
            return true
        } catch is SealedChain.Problem {
            fail(T("error.chain"))
        } catch {
            fail(T("error.save"))
        }
        return false
    }

    private func fail(_ text: String) {
        lastError = text
        errorCount += 1
    }

    func clearError() { lastError = nil }

    /// Der letzte Fehler, wenn er nach `count` entstand. Ein älterer gehört zu einer anderen Seite.
    func error(since count: Int?) -> String? {
        guard let count, errorCount > count else { return nil }
        return lastError
    }

    private func reload() {
        items = book.current(BookItem.self)
        chainProblem = book.verify()
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }

    /// Unlesbar Gewordenes bleibt daneben liegen, statt von der Vorgabe überschrieben zu werden.
    private static func load<T: Decodable>(_ type: T.Type, _ defaults: UserDefaults, _ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        if let value = try? JSONDecoder().decode(T.self, from: data) { return value }
        defaults.set(data, forKey: key + ".damaged")
        return nil
    }

    /// Inhalt einer Zeile, geschrieben wie im Kern (`SealedBook`).
    private static func payload(_ item: BookItem) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .millisecondsSince1970
        return try encoder.encode(item)
    }
}

/// Erinnerung vor Fristende (A3), nur lokal über den Kern-Baustein `DueReminders`.
enum DeadlineReminders {
    static let group = "wegbuch.deadline"
    static let key = "wb.remindersOn"

    @MainActor
    static func refresh(open: [Trip]) async {
        guard UserDefaults.standard.object(forKey: key) as? Bool ?? true else {
            await DueReminders.cancelAll(group: group)
            return
        }
        let now = Date()
        let items: [DueItem] = open.flatMap { trip -> [DueItem] in
            let dates: [Date] = Rules.reminderDates(of: trip, now: now)
            let text: String = T("reminder.trip", trip.end.dayMonth)
            return dates.map { DueItem(id: trip.id.uuidString, date: $0, text: text) }
        }
        await DueReminders.cancelAll(group: group)
        guard !items.isEmpty else { return }
        _ = await DueReminders.schedule(items, group: group, title: T("reminder.title"), leadDays: 0, hour: 9)
    }
}

/// Erinnerung „Tachostand ablesen“ am letzten Tag jedes Monats um 18 Uhr (abschaltbar unter Mehr).
enum OdoReminders {
    static let group = "wegbuch.odo"
    static let key = "wb.odoReminderOn"

    @MainActor
    static func refresh(readings: [OdometerReading]) async {
        guard UserDefaults.standard.object(forKey: key) as? Bool ?? true else {
            await DueReminders.cancelAll(group: group)
            return
        }
        let items = Rules.odoReminderDates(now: .now, readings: readings).map { date in
            DueItem(id: "odo-\(Int(date.timeIntervalSince1970))", date: date, text: T("reminder.odo.text"))
        }
        await DueReminders.schedule(items, group: group, title: T("reminder.odo.title"), leadDays: 0, hour: 18)
    }
}

/// Erinnerung „Monatsbericht erstellen“ am ersten Werktag jedes Monats um 9 Uhr (abschaltbar unter Mehr).
enum ReportReminders {
    static let group = "wegbuch.report"
    static let key = "wb.reportReminderOn"

    @MainActor
    static func refresh() async {
        guard UserDefaults.standard.object(forKey: key) as? Bool ?? true else {
            await DueReminders.cancelAll(group: group)
            return
        }
        let items = Rules.reportReminderDates(now: .now).map { date in
            DueItem(id: "report-\(Int(date.timeIntervalSince1970))", date: date,
                    text: T("reminder.report.text", Rules.reportMonthName(for: date)))
        }
        await DueReminders.schedule(items, group: group, title: T("reminder.report.title"), leadDays: 0, hour: 9)
    }
}
