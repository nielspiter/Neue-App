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
    /// Zeitpunkt der letzten exportierten Datensicherung (nur hier vermerkt; wo die Datei liegt, weiß die App nicht).
    private(set) var lastBackup: Date?
    /// Einordnungen, die noch zurückgenommen werden können (5 Sekunden, `PendingSorts`). Erst danach stehen sie im Buch.
    private(set) var pending = PendingSorts()
    @ObservationIgnored private var pendingTask: Task<Void, Never>?

    private enum Keys {
        static let vehicles = "wb.vehicles"
        static let places = "wb.places"
        static let workHours = "wb.workHours"
        static let activeVehicle = "wb.activeVehicle"
        static let running = "wb.running"
        static let lastBackup = "wb.lastBackup"
    }

    init(bookName: String = "wegbuch", directory: URL? = nil, defaults: UserDefaults = .standard) {
        self.book = SealedBook(name: bookName, directory: directory)
        self.bookName = bookName
        self.directory = directory
        self.defaults = defaults
        self.activeVehicleID = defaults.string(forKey: Keys.activeVehicle) ?? ""
        vehicles = Self.load([Vehicle].self, defaults, Keys.vehicles) ?? []
        places = Self.load([Place].self, defaults, Keys.places) ?? []
        workHours = Self.load(WorkHours.self, defaults, Keys.workHours) ?? WorkHours()
        running = Self.load(Trip.self, defaults, Keys.running)
        let backupTime = defaults.double(forKey: Keys.lastBackup)
        lastBackup = backupTime > 0 ? Date(timeIntervalSince1970: backupTime) : nil
        if vehicles.isEmpty {
            vehicles = [Vehicle(name: T("vehicle.default"), plate: "")]
            save(vehicles, Keys.vehicles)
        }
        localizeDefaultNames()
        if !vehicles.contains(where: { $0.id == activeVehicleID }) { activeVehicleID = vehicles[0].id }
        reload()
    }

    /// Voreingestellte Fahrzeugnamen („Mein Auto“, „My car“ …) folgen der aktuellen Sprache; selbst vergebene Namen bleiben.
    private func localizeDefaultNames() {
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
            .sorted { $0.startTime > $1.startTime }
    }

    var readings: [OdometerReading] {
        items.values.compactMap(\.reading)
            .sorted { $0.time > $1.time }
    }

    /// Offene Fahrten im Eingang; gerade eingeordnete (noch rückgängig zu machende) zählen nicht mehr dazu.
    var openTrips: [Trip] { pending.hiding(Rules.inbox(trips)) }

    var activeVehicle: Vehicle? { vehicles.first { $0.id == activeVehicleID } }

    func vehicle(_ id: String) -> Vehicle? { vehicles.first { $0.id == id } }

    /// Prüfergebnis der Kette: `nil` = unverändert.
    var chainProblem: SealedChain.Problem? { book.verify() }
    var chain: SealedChain { book.chain }
    var headHash: String { book.headHash }

    /// Nummer der ursprünglichen Zeile einer Fahrt.
    func index(of tripID: UUID) -> Int? {
        items.first { $0.value.trip?.id == tripID }?.key
    }

    /// Änderungen (Korrekturzeilen) einer Fahrt, älteste zuerst.
    func history(of tripID: UUID) -> [SealedEntry] {
        guard let index = index(of: tripID) else { return [] }
        return book.chain.corrections(of: index)
    }

    func suggestion(for trip: Trip) -> (purpose: Purpose, reason: String, partner: String) {
        Rules.suggestion(for: trip, history: trips, places: places, workHours: workHours)
    }

    func suggestedOdoStart(vehicleID: String) -> Double? {
        Rules.suggestedOdoStart(trips: trips, readings: readings, vehicleID: vehicleID)
    }

    func tripsThisMonth(now: Date = .now) -> Int { Rules.tripsAdded(trips, inMonthOf: now) }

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
    func markBackedUp(now: Date = .now) {
        lastBackup = now
        defaults.set(now.timeIntervalSince1970, forKey: Keys.lastBackup)
    }

    // MARK: Schreiben (nur anhängen)

    @discardableResult
    func add(_ trip: Trip, now: Date = .now) -> Bool {
        var trip = trip
        if trip.purpose != nil && trip.classifiedTime == nil { trip.classifiedTime = now.timeIntervalSince1970 }
        return write { try book.append(BookItem.trip(trip), at: now) }
    }

    @discardableResult
    func addReading(_ reading: OdometerReading, now: Date = .now) -> Bool {
        write { try book.append(BookItem.odometer(reading), at: now) }
    }

    /// Ändert eine Fahrt als sichtbare Korrekturzeile mit Grund.
    @discardableResult
    func update(_ trip: Trip, reason: String, now: Date = .now) -> Bool {
        guard let index = index(of: trip.id) else { return false }
        var trip = trip
        if trip.purpose != nil && trip.classifiedTime == nil { trip.classifiedTime = now.timeIntervalSince1970 }
        return write { try book.correct(index, with: BookItem.trip(trip), reason: reason, at: now) }
    }

    /// Ordnet eine offene Fahrt ein (Korrekturzeile „Eingeordnet“).
    @discardableResult
    func classify(_ trip: Trip, as purpose: Purpose, now: Date = .now) -> Bool {
        var next = Rules.applying(purpose, suggestion: suggestion(for: trip), to: trip)
        next.classifiedTime = now.timeIntervalSince1970
        return update(next, reason: T("reason.classified"), now: now)
    }

    /// Offene Fahrten, aufgeteilt in „vollständig mit Vorschlag“ und „braucht noch Angaben“ (`Rules.confirmable`).
    var confirmable: (ready: [Trip], incomplete: [Trip]) {
        Rules.confirmable(openTrips, history: trips, places: places, workHours: workHours)
    }

    /// „N vollständige bestätigen“: nur offene Fahrten, bei denen nach dem Vorschlag keine Pflichtangabe fehlt.
    /// Unvollständige bleiben im Eingang. Die Aufteilung wird einmal vorab berechnet, damit sich Vorschläge
    /// während des Bestätigens nicht gegenseitig verschieben.
    @discardableResult
    func confirmAll(now: Date = .now) -> (confirmed: Int, skipped: Int) {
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
    func stageClassify(_ trip: Trip, as purpose: Purpose, now: Date = .now) {
        guard trip.isOpen else { return }
        var next = Rules.applying(purpose, suggestion: suggestion(for: trip), to: trip)
        next.classifiedTime = now.timeIntervalSince1970
        stage([next], now: now)
    }

    /// „N vollständige bestätigen“ mit „Rückgängig“: gleiche Auswahl wie `confirmAll`, Schreiben erst nach der Frist.
    @discardableResult
    func stageConfirmAll(now: Date = .now) -> (staged: Int, skipped: Int) {
        let split = confirmable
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
        if count > 0 { Task { await DeadlineReminders.refresh(open: openTrips) } }
        return count
    }

    /// Schreibt die wartenden Einordnungen als Korrekturzeilen „Eingeordnet“ (nach 5 Sekunden oder beim Verlassen der App).
    @discardableResult
    func commitPending(now: Date = .now) -> Int {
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
        pendingTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(PendingSorts.undoSeconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.commitPending()
        }
    }

    /// Teilt eine Fahrt an einem Zwischenhalt: erster Teil als Korrekturzeile „Aufgeteilt“, zweiter Teil als neue, offene Fahrt.
    @discardableResult
    func split(_ trip: Trip, afterKm km: Double, at time: Date, stop: String, now: Date = .now) -> Bool {
        guard let parts = Rules.split(trip, afterKm: km, at: time, stop: stop) else { return false }
        guard update(parts.0, reason: T("reason.split"), now: now) else { return false }
        return add(parts.1, now: now)
    }

    /// Führt eine Fahrt mit der direkt folgenden zusammen: die erste wird zur ganzen Fahrt (Korrekturzeile
    /// „Zusammengeführt“), die zweite gilt als gelöscht mit demselben Vermerk – beides bleibt im Protokoll sichtbar.
    @discardableResult
    func merge(_ first: Trip, with second: Trip, now: Date = .now) -> Bool {
        let merged = Rules.merge(first, with: second)
        guard update(merged, reason: T("reason.merged"), now: now) else { return false }
        return delete(second, reason: T("reason.merged"), now: now)
    }

    /// Löschen bleibt sichtbar: Korrekturzeile mit Vermerk „gelöscht“.
    @discardableResult
    func delete(_ trip: Trip, reason: String, now: Date = .now) -> Bool {
        var next = trip
        next.deleted = true
        return update(next, reason: reason, now: now)
    }

    // MARK: Fahrt starten / beenden

    func startRecording(odoStart: Double?, now: Date = .now) {
        let trip = Trip(vehicleID: activeVehicleID, startTime: now.timeIntervalSince1970, endTime: now.timeIntervalSince1970,
                        odoStart: odoStart, origin: .recorded)
        running = trip
        save(trip, Keys.running)
    }

    /// Beendet die Aufzeichnung; die Fahrt landet offen im Eingang.
    @discardableResult
    func stopRecording(odoEnd: Double?, to: String, now: Date = .now) -> Bool {
        guard var trip = running else { return false }
        trip.endTime = now.timeIntervalSince1970
        trip.odoEnd = odoEnd
        trip.to = to
        running = nil
        defaults.removeObject(forKey: Keys.running)
        return add(trip, now: now)
    }

    func cancelRecording() {
        running = nil
        defaults.removeObject(forKey: Keys.running)
    }

    // MARK: Einstellungen

    func saveVehicle(_ vehicle: Vehicle) {
        if let i = vehicles.firstIndex(where: { $0.id == vehicle.id }) { vehicles[i] = vehicle } else { vehicles.append(vehicle) }
        save(vehicles, Keys.vehicles)
    }

    func removeVehicle(_ id: String) {
        guard vehicles.count > 1 else { return }
        vehicles.removeAll { $0.id == id }
        if activeVehicleID == id { selectVehicle(vehicles[0].id) }
        save(vehicles, Keys.vehicles)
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

    /// „Alle Daten löschen“ im Profil: Buch und Einstellungen dieser App vom Gerät entfernen.
    func deleteAll() {
        let base = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SealedBooks", isDirectory: true)
        try? FileManager.default.removeItem(at: base.appendingPathComponent(bookName).appendingPathExtension("json"))
        for key in [Keys.vehicles, Keys.places, Keys.workHours, Keys.activeVehicle, Keys.running, Keys.lastBackup] {
            defaults.removeObject(forKey: key)
        }
        lastBackup = nil
        pendingTask?.cancel()
        pendingTask = nil
        pending = PendingSorts()
        book = SealedBook(name: bookName, directory: directory)
        vehicles = [Vehicle(name: T("vehicle.default"), plate: "")]
        save(vehicles, Keys.vehicles)
        places = []
        workHours = WorkHours()
        running = nil
        selectVehicle(vehicles[0].id)
        reload()
        Task {
            await DueReminders.cancelAll(group: DeadlineReminders.group)
            await DueReminders.cancelAll(group: OdoReminders.group)
            await DueReminders.cancelAll(group: ReportReminders.group)
        }
    }

    // MARK: intern

    private func write(_ action: () throws -> SealedEntry) -> Bool {
        do {
            _ = try action()
            lastError = nil
            reload()
            let open = openTrips
            let known = readings
            Task {
                await DeadlineReminders.refresh(open: open)
                await OdoReminders.refresh(readings: known)
                await ReportReminders.refresh()
            }
            return true
        } catch {
            lastError = T("error.chain")
            return false
        }
    }

    private func reload() {
        items = book.current(BookItem.self)
    }

    private func save<T: Encodable>(_ value: T, _ key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }

    private static func load<T: Decodable>(_ type: T.Type, _ defaults: UserDefaults, _ key: String) -> T? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }
}

/// Erinnerung vor Fristende (A3), nur lokal über den Kern-Baustein `DueReminders`.
enum DeadlineReminders {
    static let group = "wegbuch.deadline"

    @MainActor
    static func refresh(open: [Trip]) async {
        guard UserDefaults.standard.object(forKey: "wb.remindersOn") as? Bool ?? true else {
            await DueReminders.cancelAll(group: group)
            return
        }
        let items = open.map { trip in
            DueItem(id: trip.id.uuidString, date: Rules.deadline(of: trip), text: T("reminder.trip", trip.end.formatted(date: .abbreviated, time: .omitted)))
        }
        await DueReminders.cancelAll(group: group)
        guard !items.isEmpty else { return }
        _ = await DueReminders.schedule(items, group: group, title: T("reminder.title"), leadDays: Rules.reminderLeadDays, hour: 9)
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
