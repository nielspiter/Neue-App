import Foundation
import Observation
import UIKit
import PhotoCore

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

    var current: ActiveWorkout? {
        didSet { save() }
    }
    /// Ob das laufende Training gerade groß offen ist (sonst kleine Leiste über dem Menü).
    var isPresented = false

    /// Pausen-Uhr: rechnet mit der Endzeit, nicht mit einem Zähler, damit sie im Hintergrund nicht nachgeht (Vermeiden X3).
    private(set) var restEnd: Date?
    private(set) var restTotal: Int = 0

    /// Mitteilungen; in Prüfungen durch einen Zähler ersetzt.
    @ObservationIgnored private let alerts: any RestAlerting
    /// Wartet auf das Ende der Pause, auch wenn das Training verkleinert ist.
    @ObservationIgnored private var restTask: Task<Void, Never>?
    /// Zuletzt abgehakte Übung, für „als Nächstes“ auf dem Sperrbildschirm.
    @ObservationIgnored private var lastEntry: UUID?
    /// Namen eigener Übungen (Kennung → Name), damit sie auch auf dem Sperrbildschirm stimmen.
    @ObservationIgnored var customNames: [String: String] = [:]

    /// Standard-Pause in Sekunden (Einstellungen), 0 = aus.
    var restDefault: Int {
        get { UserDefaults.standard.object(forKey: Self.restKey) as? Int ?? 90 }
        set { UserDefaults.standard.set(newValue, forKey: Self.restKey) }
    }

    init(alerts: any RestAlerting = SystemRestAlerts()) {
        self.alerts = alerts
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            current = try? JSONDecoder().decode(ActiveWorkout.self, from: data)
        }
        // Laufende Pause nach dem Neustart wieder aufnehmen (nur wenn sie noch nicht vorbei ist).
        if let end = current?.restEnd, end > Date.now {
            restEnd = end
            restTotal = current?.restTotal ?? Int(ceil(end.timeIntervalSinceNow))
            watchRest(until: end)
        } else if current?.restEnd != nil {
            // Pause ist abgelaufen, während die App zu war.
            persistRest()
        }
        // Anzeige auf dem Sperrbildschirm an den gespeicherten Stand anpassen; ohne Training bleibt keine übrig.
        syncLive()
    }

    // MARK: Sperrbildschirm

    /// Nächster Satz als Text: „Kniebeuge · Satz 2 von 3“, leer, wenn alles erledigt ist.
    var nextText: String {
        guard let entries = current?.entries, let next = LogMath.nextOpen(entries, after: lastEntry) else { return "" }
        let entry = entries[next.entry]
        let name = customNames[entry.liftID] ?? LiftLibrary.lift(entry.liftID).name
        return name + " · " + T("focus.set", next.set + 1, entry.sets.count)
    }

    /// Sperrbildschirm-Anzeige auf den aktuellen Stand bringen.
    func syncLive() {
        guard let current else { WorkoutLive.end(); return }
        WorkoutLive.show(title: current.title,
                         state: WorkoutLive.state(start: current.start, restEnd: restEnd, restTotal: restTotal, next: nextText))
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
        lastEntry = nil
        current = ActiveWorkout(title: Self.defaultTitle())
        isPresented = true
        syncLive()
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
        lastEntry = nil
        current = ActiveWorkout(title: title, routineID: routineID, entries: entries)
        isPresented = true
        syncLive()
    }

    func discard() {
        clearRest()
        alerts.cancel(id: RestAlert.id)
        lastEntry = nil
        current = nil
        isPresented = false
        syncLive()
    }

    /// Fertiges Training aus dem Entwurf: nur Übungen mit mindestens einem erledigten Satz, offene Sätze fallen weg.
    func makeWorkout(title: String, note: String, feeling: Int, end: Date = .now) -> Workout? {
        guard let current else { return nil }
        let entries = current.entries.compactMap { entry -> LoggedExercise? in
            var kept = entry
            kept.sets = entry.doneSets
            kept.restChanged = nil
            return kept.sets.isEmpty ? nil : kept
        }
        return Workout(start: current.start, end: end, title: title, note: note, feeling: feeling,
                       routineID: current.routineID, entries: entries)
    }

    /// Beenden: `save` legt das Training ab. Der Entwurf verschwindet erst, wenn das geklappt hat; bei einem Fehler
    /// (z. B. Speicher voll) bleibt alles stehen und lässt sich noch einmal speichern.
    func finish(title: String, note: String, feeling: Int, save: (Workout) throws -> Void) throws -> Workout? {
        guard let workout = makeWorkout(title: title, note: note, feeling: feeling) else { return nil }
        try save(workout)
        discard()
        return workout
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
        syncLive()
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

    /// Vorschlag „70 kg probieren“ übernehmen: gilt für alle offenen Arbeitssätze dieser Übung.
    func applyAdvice(kg: Double?, reps: Int?, to entry: UUID) {
        guard let e = index(of: entry), let sets = current?.entries[e].sets else { return }
        for s in sets.indices where !sets[s].done && sets[s].kind.isWorking && sets[s].kind != .drop {
            if let kg { current?.entries[e].sets[s].kg = kg }
            if let reps { current?.entries[e].sets[s].reps = reps }
        }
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
        guard changed.done else { syncLive(); return }
        lastEntry = entry
        let seconds = rest ? restSeconds(for: entry) : 0
        if seconds > 0 { startRest(seconds: seconds) } else { syncLive() }
    }

    private func index(of entry: UUID) -> Int? {
        current?.entries.firstIndex { $0.id == entry }
    }

    // MARK: Pausen-Uhr

    func startRest(seconds: Int) {
        restTotal = seconds
        setRestEnd(Date.now.addingTimeInterval(TimeInterval(seconds)))
    }

    func adjustRest(by seconds: Int) {
        guard let end = restEnd else { return }
        let newEnd = end.addingTimeInterval(TimeInterval(seconds))
        if newEnd <= .now { stopRest(); return }
        restTotal = max(restTotal + seconds, 1)
        setRestEnd(newEnd)
    }

    /// Pause von Hand beendet: Uhr und geplante Mitteilung weg.
    func stopRest() {
        clearRest()
        alerts.cancel(id: RestAlert.id)
        syncLive()
    }

    func restRemaining(at date: Date = .now) -> Int? {
        guard let restEnd else { return nil }
        let left = Int(ceil(restEnd.timeIntervalSince(date)))
        return left > 0 ? left : nil
    }

    /// App wieder vorn: Eine Pause, die inzwischen abgelaufen ist, aufräumen.
    func refreshRest(now: Date = .now) {
        guard let restEnd, restEnd <= now else { return }
        finishRest()
    }

    private func setRestEnd(_ end: Date) {
        restEnd = end
        persistRest()
        watchRest(until: end)
        scheduleRestAlert(end: end)
        syncLive()
    }

    private func clearRest() {
        restTask?.cancel()
        restTask = nil
        restEnd = nil
        persistRest()
    }

    /// Pause von selbst abgelaufen. Die Mitteilung bleibt stehen (sie kommt genau jetzt, falls die App hinten ist).
    private func finishRest() {
        clearRest()
        syncLive()
        Task { @MainActor in
            if UIApplication.shared.applicationState == .active { Haptics.success() }
        }
    }

    private func watchRest(until end: Date) {
        restTask?.cancel()
        restTask = Task { @MainActor [weak self] in
            // Gegen die Uhrzeit warten, nicht zählen: Im Hintergrund steht die App still.
            while !Task.isCancelled {
                let left = end.timeIntervalSinceNow
                if left <= 0 { break }
                try? await Task.sleep(nanoseconds: UInt64(min(left, 3_600) * 1_000_000_000) + 1_000_000)
            }
            guard !Task.isCancelled, let self, self.restEnd == end else { return }
            self.finishRest()
        }
    }

    /// Mitteilung zum Ende der Pause, damit sie auch bei gesperrtem iPhone ankommt. Nach dem Warten auf die Erlaubnis
    /// wird geprüft, ob genau diese Pause noch läuft; sonst käme eine Meldung für eine schon beendete Pause.
    private func scheduleRestAlert(end: Date) {
        alerts.cancel(id: RestAlert.id)
        let alerts = self.alerts
        Task { @MainActor [weak self] in
            guard await alerts.isAllowed() else { return }
            guard let self, self.restEnd == end else { return }
            guard let request = RestAlert.request(end: end, next: self.nextText) else { return }
            alerts.add(request)
        }
    }

    /// Nach einer gerade erteilten Erlaubnis die laufende Pause noch anmelden.
    func rescheduleRestAlert() {
        guard let restEnd else { return }
        scheduleRestAlert(end: restEnd)
    }
}
