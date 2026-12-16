import Foundation
import Observation
import UserNotifications

/// Laufendes, noch nicht gespeichertes Training. Wird bei jeder Änderung auf dem iPhone abgelegt,
/// damit es Schließen und Neustart der App übersteht (Soll P12).
struct ActiveWorkout: Codable, Equatable {
    var start: Date = .now
    var title: String
    var routineID: UUID?
    var entries: [LoggedExercise] = []
    /// Pausen-Uhr (Endzeit und Gesamtdauer in Sekunden), damit sie Schließen und Neustart übersteht (Soll P12).
    /// Optional, damit früher gespeicherte Entwürfe ohne diese Felder lesbar bleiben.
    var restEnd: Date?
    var restTotal: Int?

    var doneSetCount: Int { entries.reduce(0) { $0 + $1.doneSets.count } }
    /// Sätze mit eingetragenen Wiederholungen, aber ohne Haken (Nachfrage beim Beenden, wie im Video-Katalog bei Strong).
    var openFilledCount: Int { entries.reduce(0) { $0 + $1.sets.filter { !$0.done && ($0.reps ?? 0) > 0 }.count } }
    var volume: Double { entries.reduce(0) { $0 + $1.volume } }

    /// Sehr kurzes Training (Frage vor dem Speichern): unter 2 Minuten oder noch kein erledigter Satz.
    func isVeryShort(now: Date = .now) -> Bool {
        now.timeIntervalSince(start) < 120 || doneSetCount < 1
    }
}

@Observable
final class WorkoutSession {
    private static let key = "satzbuch.activeWorkout"
    private static let restKey = "satzbuch.restDefault"
    private static let restNotification = "satzbuch.rest"

    var current: ActiveWorkout? {
        didSet { save() }
    }
    /// Ob das laufende Training gerade groß offen ist (sonst kleine Leiste über dem Menü).
    var isPresented = false

    /// Pausen-Uhr: rechnet mit der Endzeit, nicht mit einem Zähler, damit sie im Hintergrund nicht nachgeht (Vermeiden X3).
    private(set) var restEnd: Date?
    private(set) var restTotal: Int = 0

    /// Standard-Pause in Sekunden (Einstellungen), 0 = aus.
    var restDefault: Int {
        get { UserDefaults.standard.object(forKey: Self.restKey) as? Int ?? 90 }
        set { UserDefaults.standard.set(newValue, forKey: Self.restKey) }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            current = try? JSONDecoder().decode(ActiveWorkout.self, from: data)
        }
        // Laufende Pause nach dem Neustart wieder aufnehmen (nur wenn sie noch nicht vorbei ist).
        if let end = current?.restEnd, end > Date.now {
            restEnd = end
            restTotal = current?.restTotal ?? Int(ceil(end.timeIntervalSinceNow))
        }
    }

    /// Pausen-Uhr im Entwurf ablegen (wird mit dem laufenden Training gespeichert).
    private func persistRest() {
        guard current != nil else { return }
        current?.restEnd = restEnd
        current?.restTotal = restEnd == nil ? nil : restTotal
    }

    private func save() {
        if let current, let data = try? JSONEncoder().encode(current) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }

    // MARK: Starten und Beenden

    func startEmpty() {
        guard current == nil else { isPresented = true; return }
        current = ActiveWorkout(title: Self.defaultTitle())
        isPresented = true
    }

    /// Startet eine Routine oder einen Einsteiger-Plan. Vorwerte füllt die Ansicht aus dem Verlauf.
    func start(title: String, routineID: UUID?, items: [RoutineItem], previous: (String) -> [LoggedSet]) {
        guard current == nil else { isPresented = true; return }
        let entries = items.map { item -> LoggedExercise in
            let last = previous(item.liftID)
            let blank = Array(repeating: LoggedSet(kind: .normal), count: max(item.sets, 1))
            let sets = blank.indices.map { index -> LoggedSet in
                // Startwerte: Gewicht vom letzten Mal (gleicher Arbeitssatz, sonst letzter), sonst aus der Routine.
                // Gleiche Zuordnung wie Vorwert-Spalte und „Letztes Mal“ (LogMath.previousSet).
                let before = LogMath.previousSet(at: index, in: blank, previous: last, fallbackToLast: true)
                return LoggedSet(kind: .normal, kg: before?.kg ?? item.kg, reps: nil)
            }
            var entry = LoggedExercise(liftID: item.liftID, sets: sets, targetReps: item.reps)
            entry.restSeconds = item.restSeconds
            return entry
        }
        current = ActiveWorkout(title: title, routineID: routineID, entries: entries)
        isPresented = true
    }

    func discard() {
        stopRest()
        current = nil
        isPresented = false
    }

    static func defaultTitle(now: Date = .now) -> String {
        let hour = Calendar.current.component(.hour, from: now)
        switch hour {
        case 5..<11: return T("workout.title.morning")
        case 11..<17: return T("workout.title.midday")
        default: return T("workout.title.evening")
        }
    }

    // MARK: Übungen und Sätze

    func add(liftIDs: [String]) {
        guard current != nil else { return }
        for id in liftIDs {
            current?.entries.append(LoggedExercise(liftID: id, sets: [LoggedSet()]))
        }
    }

    /// Übung tauschen (Gerät belegt): gleiche Satzzahl und Ziel, Werte leer, erledigte Sätze bleiben nur bei derselben Übung.
    func replace(entry id: UUID, with liftID: String) {
        guard let e = index(of: id), let old = current?.entries[e], old.liftID != liftID else { return }
        let sets = old.sets.map { LoggedSet(kind: $0.kind) }
        current?.entries[e] = LoggedExercise(liftID: liftID, sets: sets.isEmpty ? [LoggedSet()] : sets, targetReps: old.targetReps)
        current?.entries[e].linkedNext = old.linkedNext
        current?.entries[e].restSeconds = old.restSeconds
        current?.entries[e].restChanged = old.restChanged
    }

    /// Eigene Pause für eine Übung setzen (`nil` = Standard-Pause).
    func setRest(_ seconds: Int?, for entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].restSeconds = seconds
        current?.entries[e].restChanged = true
    }

    /// Pause nach einem Satz dieser Übung (eigener Wert, im Supersatz der Wert der letzten Übung der Runde, sonst Standard).
    func restSeconds(for entry: UUID) -> Int {
        guard let entries = current?.entries, let e = index(of: entry) else { return max(restDefault, 0) }
        return LogMath.restSeconds(entries, at: e, fallback: restDefault)
    }

    /// Supersatz mit der nächsten Übung verbinden oder lösen.
    func toggleSuperset(entry id: UUID) {
        guard let e = index(of: id), let count = current?.entries.count, e < count - 1 else { return }
        current?.entries[e].linkedNext = current?.entries[e].linkedNext == true ? nil : true
    }

    /// Aufwärmsätze vor die Arbeitssätze setzen (nur, wenn die Übung noch keine hat).
    func addWarmups(to entry: UUID, workKg: Double, bar: Double, step: Double) {
        addWarmups(to: entry, sets: LogMath.warmupSets(workKg: workKg, bar: bar, step: step))
    }

    /// Fertig gerechnete Aufwärmsätze (z. B. in lb gerechnet, siehe `WeightUnit.warmupSets`) vor die Arbeitssätze setzen.
    func addWarmups(to entry: UUID, sets warmups: [LoggedSet]) {
        guard let e = index(of: entry), let sets = current?.entries[e].sets,
              !sets.contains(where: { $0.kind == .warmup }) else { return }
        guard !warmups.isEmpty else { return }
        current?.entries[e].sets.insert(contentsOf: warmups, at: 0)
    }

    /// Beim Beenden: alle Sätze mit eingetragenen Wiederholungen als erledigt zählen.
    func completeFilledSets() {
        guard let entries = current?.entries else { return }
        for e in entries.indices {
            for s in entries[e].sets.indices where !entries[e].sets[s].done && (entries[e].sets[s].reps ?? 0) > 0 {
                current?.entries[e].sets[s].done = true
            }
        }
    }

    func remove(entry id: UUID) {
        current?.entries.removeAll { $0.id == id }
    }

    func move(entry id: UUID, by offset: Int) {
        guard let entries = current?.entries, let index = entries.firstIndex(where: { $0.id == id }) else { return }
        let target = index + offset
        guard entries.indices.contains(target) else { return }
        current?.entries.swapAt(index, target)
    }

    func addSet(to entry: UUID) {
        guard let e = index(of: entry) else { return }
        let last = current?.entries[e].sets.last
        current?.entries[e].sets.append(LoggedSet(kind: .normal, kg: last?.kg, reps: last?.reps))
    }

    func removeSet(_ set: UUID, from entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].sets.removeAll { $0.id == set }
    }

    func update(_ set: LoggedSet, in entry: UUID) {
        guard let e = index(of: entry), let s = current?.entries[e].sets.firstIndex(where: { $0.id == set.id }) else { return }
        current?.entries[e].sets[s] = set
    }

    func setNote(_ note: String, for entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].note = note
    }

    /// Haken setzen oder entfernen. Ein gesetzter Haken startet die Pausen-Uhr (Pause der Übung, sonst Standard-Pause).
    func toggleDone(_ set: LoggedSet, in entry: UUID, rest: Bool = true) {
        var changed = set
        changed.done.toggle()
        update(changed, in: entry)
        guard changed.done, rest else { return }
        let seconds = restSeconds(for: entry)
        if seconds > 0 { startRest(seconds: seconds) }
    }

    private func index(of entry: UUID) -> Int? {
        current?.entries.firstIndex { $0.id == entry }
    }

    // MARK: Pausen-Uhr

    func startRest(seconds: Int) {
        restTotal = seconds
        restEnd = Date.now.addingTimeInterval(TimeInterval(seconds))
        persistRest()
        scheduleRestNotification()
    }

    func adjustRest(by seconds: Int) {
        guard let end = restEnd else { return }
        let newEnd = end.addingTimeInterval(TimeInterval(seconds))
        if newEnd <= .now { stopRest(); return }
        restEnd = newEnd
        restTotal = max(restTotal + seconds, 1)
        persistRest()
        scheduleRestNotification()
    }

    func stopRest() {
        restEnd = nil
        persistRest()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.restNotification])
    }

    func restRemaining(at date: Date = .now) -> Int? {
        guard let restEnd else { return nil }
        let left = Int(ceil(restEnd.timeIntervalSince(date)))
        return left > 0 ? left : nil
    }

    /// Mitteilung am Ende der Pause, falls die App im Hintergrund ist. Fragt nur, wenn schon erlaubt (keine Bitte mitten im Satz).
    private func scheduleRestNotification() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.restNotification])
        guard let restEnd else { return }
        let interval = restEnd.timeIntervalSinceNow
        guard interval > 1 else { return }
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }
            let content = UNMutableNotificationContent()
            content.title = T("rest.done.title")
            content.body = T("rest.done.body")
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            center.add(UNNotificationRequest(identifier: Self.restNotification, content: content, trigger: trigger))
        }
    }

    /// Einmal nach Erlaubnis fragen (in den Einstellungen bei „Pausen-Uhr“).
    static func requestNotificationPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }
}
