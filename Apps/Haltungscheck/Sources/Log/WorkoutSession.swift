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
    /// Wann zuletzt ein Satz abgehakt wurde. Optional, damit ältere Entwürfe lesbar bleiben.
    var lastDoneAt: Date?
    /// Seit wann das Training unterbrochen ist (die Uhr steht). Alle folgenden Felder sind optional, damit ältere Entwürfe lesbar bleiben.
    var pausedAt: Date?
    /// Wirklicher Beginn, sobald `start` um eine Unterbrechung verschoben wurde. `start` zählt nur die Zeit des Trainings.
    var startedAt: Date?
    /// Gesetzt, wenn ein gespeichertes Training weitergeführt wird: Beim Speichern wird dieses ergänzt, kein zweites angelegt.
    var reopenedID: UUID?
    /// Notiz und Gefühl des wieder geöffneten Trainings, damit sie beim Speichern nicht verloren gehen.
    var note: String?
    var feeling: Int?
    /// Lange Zeit ohne Satz, die in der Trainingszeit steckt (Sekunden), z. B. weil das Beenden vergessen und Stunden später
    /// weitertrainiert wurde. Wird nie von selbst abgezogen, sondern beim Speichern gezeigt.
    var idle: TimeInterval?
    /// Die Person hat gesagt, dass `idle` nicht zählt; `start` ist dann um diese Zeit nach hinten gerückt.
    var skipsIdle: Bool?
    /// Beim Speichern selbst eingestellte Dauer in Minuten; gilt bis zum nächsten erledigten Satz.
    var chosenMinutes: Int?

    var isPaused: Bool { pausedAt != nil }

    /// Trainingszeit ohne Unterbrechungen.
    func elapsed(at date: Date = .now) -> TimeInterval { max(0, (pausedAt ?? date).timeIntervalSince(start)) }

    mutating func pause(now: Date = .now) {
        guard pausedAt == nil else { return }
        pausedAt = now
    }

    /// Weiter geht es: Der Beginn rückt um die Unterbrechung nach hinten, damit jede Uhr nur die Trainingszeit zeigt.
    mutating func resume(now: Date = .now) {
        guard let paused = pausedAt else { return }
        let gap = max(0, now.timeIntervalSince(paused))
        startedAt = startedAt ?? start
        start = start.addingTimeInterval(gap)
        lastDoneAt = lastDoneAt?.addingTimeInterval(gap)
        pausedAt = nil
    }

    /// Ab dieser Lücke nach dem letzten Satz gilt das Training als vergessen und endet mit dem letzten Satz.
    static let forgottenAfter: TimeInterval = 30 * 60

    /// Ende fürs Speichern: jetzt. Wurde das Beenden vergessen, der Zeitpunkt des letzten Satzes. Eine selbst eingestellte Dauer geht vor.
    func endForSaving(now: Date = .now) -> Date {
        if let chosenMinutes { return start.addingTimeInterval(TimeInterval(chosenMinutes * 60)) }
        return forgottenEnd(now: now) ?? pausedAt ?? now
    }

    /// Dauer, mit der das Training gespeichert wird, in ganzen Minuten.
    func minutesForSaving(now: Date = .now) -> Int {
        max(Int(endForSaving(now: now).timeIntervalSince(start) / 60), 1)
    }

    /// Ein Satz wurde erledigt. Lag davor lange nichts, wird die Lücke gemerkt. `timed`: Sekunden, die der Satz selbst dauerte;
    /// eine Stunde Radfahren ist keine Lücke.
    mutating func noteDone(now: Date = .now, timed: TimeInterval = 0) {
        let gap = now.timeIntervalSince(max(lastDoneAt ?? start, start)) - max(timed, 0)
        if gap > Self.forgottenAfter {
            // Eine neue Lücke wird neu gezeigt, auch wenn die vorige schon abgezogen ist.
            countIdle(true)
            idle = (idle ?? 0) + gap
        }
        lastDoneAt = now
        chosenMinutes = nil
    }

    /// Lücke mitzählen oder abziehen. Wie beim Unterbrechen rückt nur der Beginn der Uhr; der wirkliche Beginn bleibt in `startedAt`.
    mutating func countIdle(_ counts: Bool) {
        guard let idle, (skipsIdle == true) == counts else { return }
        if counts {
            start = start.addingTimeInterval(-idle)
            // Ohne Unterbrechung davor ist alles wieder wie am Anfang.
            if let began = startedAt, abs(began.timeIntervalSince(start)) < 0.5 { startedAt = nil }
            skipsIdle = nil
        } else {
            startedAt = startedAt ?? start
            start = start.addingTimeInterval(idle)
            skipsIdle = true
        }
        chosenMinutes = nil
    }

    /// Zeitpunkt des letzten Satzes, wenn das Beenden vergessen wurde, sonst `nil`.
    func forgottenEnd(now: Date = .now) -> Date? {
        guard let lastDoneAt, lastDoneAt > start,
              (pausedAt ?? now).timeIntervalSince(lastDoneAt) > Self.forgottenAfter else { return nil }
        return lastDoneAt
    }

    var doneSetCount: Int { entries.reduce(0) { $0 + $1.doneSets.count } }
    /// Sätze mit selbst eingetragenen Wiederholungen, aber ohne Haken (Nachfrage beim Beenden, wie im Video-Katalog bei Strong).
    var openFilledCount: Int { entries.reduce(0) { $0 + $1.sets.filter(\.isEnteredButOpen).count } }
    var volume: Double { entries.reduce(0) { $0 + $1.volume } }
    /// Weder ein erledigter Satz noch einer mit eingetragenen Wiederholungen.
    var hasNothingToSave: Bool { doneSetCount == 0 && openFilledCount == 0 }

    /// Sehr kurzes Training (Frage vor dem Speichern): unter 2 Minuten oder noch kein erledigter Satz.
    func isVeryShort(now: Date = .now) -> Bool {
        if reopenedID != nil, doneSetCount > 0 { return false }
        return elapsed(at: now) < 120 || doneSetCount < 1
    }
}

@Observable
final class WorkoutSession {
    private static let key = "satzbuch.activeWorkout"
    static let damagedKey = "satzbuch.activeWorkout.damaged"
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
    var lastEntryID: UUID? { lastEntry }
    /// Namen eigener Übungen (Kennung → Name), damit sie auch auf dem Sperrbildschirm stimmen.
    @ObservationIgnored var customNames: [String: String] = [:]
    /// Eigene Übungen, die nach Zeit zählen (Kennungen).
    @ObservationIgnored var customTimed: Set<String> = []

    /// Namen und Art der eigenen Übungen übernehmen.
    func know(_ custom: [CustomLift]) {
        customNames = Dictionary(custom.map { ($0.liftID, $0.name) }, uniquingKeysWith: { first, _ in first })
        customTimed = Set(custom.filter { $0.lift.measure == .time }.map(\.liftID))
    }

    /// Satz, dessen Gewicht gerade geändert wird, und die offenen Sätze, die dabei mitgehen. Einmal bestimmt, damit beim Hochzählen
    /// von 60 auf 72,5 kg kein Satz hängen bleibt, der schon vorher mit Absicht bei 70 kg stand.
    @ObservationIgnored private var weightCarry: (set: UUID, followers: Set<UUID>)?
    /// Übungen, bei denen schon nach dem fehlenden Gewicht gefragt wurde.
    @ObservationIgnored private var weightAsked: Set<UUID> = []

    /// Standard-Pause in Sekunden (Einstellungen), 0 = aus.
    var restDefault: Int {
        get { UserDefaults.standard.object(forKey: Self.restKey) as? Int ?? 90 }
        set { UserDefaults.standard.set(newValue, forKey: Self.restKey) }
    }

    init(alerts: any RestAlerting = SystemRestAlerts()) {
        self.alerts = alerts
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            current = try? JSONDecoder().decode(ActiveWorkout.self, from: data)
            // Unlesbar: beiseitelegen, bevor das nächste Training ihn überschreibt.
            if current == nil { UserDefaults.standard.set(data, forKey: Self.damagedKey) }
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
        // Unterbrochen läuft auf dem Sperrbildschirm keine Uhr weiter.
        guard let current, !current.isPaused else { WorkoutLive.end(); return }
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
        guard let current else {
            UserDefaults.standard.removeObject(forKey: Self.key)
            return
        }
        // Lässt sich der neue Stand nicht schreiben, bleibt der vorige liegen.
        if let data = try? JSONEncoder().encode(current) { UserDefaults.standard.set(data, forKey: Self.key) }
    }

    // MARK: Starten und Beenden

    func startEmpty() {
        guard current == nil else { isPresented = true; return }
        lastEntry = nil
        weightCarry = nil
        weightAsked = []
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
        weightCarry = nil
        weightAsked = []
        current = ActiveWorkout(title: title, routineID: routineID, entries: entries)
        isPresented = true
        syncLive()
    }

    // MARK: Unterbrechen und wieder öffnen

    func pause(now: Date = .now) {
        guard current != nil, current?.isPaused == false else { return }
        stopRest()
        current?.pause(now: now)
        syncLive()
    }

    func resume(now: Date = .now) {
        guard current?.isPaused == true else { return }
        current?.resume(now: now)
        syncLive()
    }

    /// So lange nach seinem Ende lässt sich ein gespeichertes Training weiterführen.
    static let reopenWindow: TimeInterval = 12 * 60 * 60

    static func canReopen(_ workout: Workout, now: Date = .now) -> Bool {
        let age = now.timeIntervalSince(workout.end)
        return age >= -60 && age <= reopenWindow
    }

    /// Ein gerade beendetes Training wieder öffnen. Das gespeicherte bleibt unverändert, bis erneut gespeichert wird;
    /// die Zeit dazwischen zählt nicht als Training. Läuft schon eines, passiert nichts.
    @discardableResult
    func reopen(_ workout: Workout, present: Bool = true, now: Date = .now) -> Bool {
        let entries = workout.entries
        guard current == nil, !entries.isEmpty, Self.canReopen(workout, now: now) else { return false }
        var draft = ActiveWorkout(title: workout.title, routineID: workout.routineID, entries: entries)
        draft.start = now.addingTimeInterval(-workout.duration)
        draft.startedAt = workout.start
        // Wird danach kein Satz mehr eingetragen und das Beenden vergessen, bleibt es bei der alten Dauer.
        draft.lastDoneAt = now
        draft.reopenedID = workout.id
        draft.note = workout.note
        draft.feeling = workout.feeling
        lastEntry = nil
        weightCarry = nil
        weightAsked = []
        current = draft
        isPresented = present
        syncLive()
        return true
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
            kept.sets = entry.doneSets.map { set in
                var clean = set
                clean.isSuggested = nil
                return clean
            }
            kept.restChanged = nil
            return kept.sets.isEmpty ? nil : kept
        }
        // Nach einer Unterbrechung: wirklicher Beginn, Dauer ohne die Unterbrechung.
        let start = current.startedAt ?? current.start
        let finish = current.startedAt == nil ? end : start.addingTimeInterval(max(0, end.timeIntervalSince(current.start)))
        return Workout(start: start, end: finish, title: title, note: note, feeling: feeling,
                       routineID: current.routineID, entries: entries)
    }

    /// Beenden: `save` legt das Training ab. Der Entwurf verschwindet erst, wenn das geklappt hat; bei einem Fehler
    /// (z. B. Speicher voll) bleibt alles stehen und lässt sich noch einmal speichern.
    /// `existing`: das gespeicherte Training zum laufenden (`reopenedID`). Es wird ergänzt, `save` bekommt dann dieses.
    func finish(title: String, note: String, feeling: Int, existing: Workout? = nil, save: (Workout) throws -> Void) throws -> Workout? {
        let end = current?.endForSaving() ?? .now
        guard let workout = makeWorkout(title: title, note: note, feeling: feeling, end: end) else { return nil }
        guard let existing, existing.id == current?.reopenedID else {
            try save(workout)
            discard()
            return workout
        }
        // Ein gespeichertes Training wird nie durch ein leeres ersetzt.
        guard !workout.entries.isEmpty else { return nil }
        let before = (end: existing.end, title: existing.title, note: existing.note, feeling: existing.feeling, entries: existing.entriesData)
        existing.end = existing.start.addingTimeInterval(workout.duration)
        existing.title = workout.title
        existing.note = workout.note
        existing.feeling = workout.feeling
        existing.entriesData = workout.entriesData
        do {
            try save(existing)
        } catch {
            existing.end = before.end
            existing.title = before.title
            existing.note = before.note
            existing.feeling = before.feeling
            existing.entriesData = before.entries
            throw error
        }
        discard()
        return existing
    }

    /// Eingaben der Speichern-Seite im Entwurf festhalten: Wer noch einmal zurückgeht oder wessen Speichern scheitert, findet sie wieder.
    func keepFinishing(note: String, feeling: Int) {
        guard current != nil else { return }
        if current?.note ?? "" != note { current?.note = note }
        if current?.feeling ?? 0 != feeling { current?.feeling = feeling }
    }

    /// Wie `keepFinishing`, für den Namen; ein leeres Feld lässt den alten stehen.
    func keepTitle(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard current != nil, !clean.isEmpty, current?.title != clean else { return }
        current?.title = clean
        syncLive()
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

    /// Übung tauschen (Gerät belegt): offene Sätze gehen auf die neue Übung über, mit leeren Werten. Das Ziel nur, wenn beide in
    /// derselben Art zählen; sonst würden aus 8 Wiederholungen 8 Sekunden.
    /// Schon erledigte Sätze bleiben unter der alten Übung stehen, damit nichts verloren geht.
    /// Antwort: Kennung des neuen Eintrags, damit er offen bleibt.
    @discardableResult
    func replace(entry id: UUID, with liftID: String, custom: [CustomLift] = []) -> UUID? {
        guard var entries = current?.entries, let e = entries.firstIndex(where: { $0.id == id }) else { return nil }
        let old = entries[e]
        guard old.liftID != liftID else { return id }
        let open = old.sets.filter { !$0.done }.map { LoggedSet(kind: $0.kind) }
        let sameCount = LiftLibrary.lift(old.liftID, custom: custom).countsLike(LiftLibrary.lift(liftID, custom: custom))
        var fresh = LoggedExercise(liftID: liftID, sets: open.isEmpty ? [LoggedSet()] : open,
                                   targetReps: sameCount ? old.targetReps : nil)
        fresh.linkedNext = old.linkedNext
        fresh.restSeconds = old.restSeconds
        fresh.restChanged = old.restChanged
        entries[e] = fresh
        if !old.doneSets.isEmpty {
            var kept = old
            kept.sets = old.doneSets
            kept.linkedNext = nil
            // Vor den ganzen Supersatz, damit dessen Verbindungen heil bleiben.
            entries.insert(kept, at: Self.groupStart(entries, at: e))
        }
        current?.entries = entries
        syncLive()
        return fresh.id
    }

    /// Eigene Pause für eine Übung setzen (`nil` = Standard-Pause).
    func setRest(_ seconds: Int?, for entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].restSeconds = seconds
        current?.entries[e].restChanged = true
    }

    /// Andere Stange für diese Übung (`nil` = die übliche).
    func setBar(_ kg: Double?, for entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].barKg = kg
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
        syncLive()
    }

    /// Satz mit Haken: wie `toggleDone`, aber leere Felder bekommen vorher die Werte, die blass darin stehen.
    static func readyToCheck(_ set: LoggedSet, previous: LoggedSet?, lift: Lift, target: Int?) -> LoggedSet {
        set.done ? set : FocusSetValues.filled(set, previous: previous, lift: lift, target: target)
    }

    /// Beim Beenden: alle Sätze mit selbst eingetragenen Wiederholungen als erledigt zählen.
    func completeFilledSets() {
        guard let entries = current?.entries else { return }
        for e in entries.indices {
            for s in entries[e].sets.indices where entries[e].sets[s].isEnteredButOpen {
                current?.entries[e].sets[s].done = true
            }
        }
    }

    func remove(entry id: UUID) {
        guard var entries = current?.entries, let index = entries.firstIndex(where: { $0.id == id }) else { return }
        _ = Self.take(index, from: &entries)
        current?.entries = entries
        syncLive()
    }

    /// Eine Stelle nach oben (-1) oder unten (+1). Innerhalb eines Supersatzes tauschen die Übungen die Plätze;
    /// einen fremden Supersatz überspringt die Übung als Ganzes, damit er nicht zerfällt.
    func move(entry id: UUID, by offset: Int) {
        guard let entries = current?.entries, let index = entries.firstIndex(where: { $0.id == id }), offset != 0 else { return }
        current?.entries = Self.moved(entries, from: index, down: offset > 0)
        syncLive()
    }

    static func moved(_ source: [LoggedExercise], from index: Int, down: Bool) -> [LoggedExercise] {
        let target = down ? index + 1 : index - 1
        guard source.indices.contains(index), source.indices.contains(target) else { return source }
        var entries = source
        if source[min(index, target)].linkedNext == true {
            entries.swapAt(index, target)
            entries[index].linkedNext = source[index].linkedNext
            entries[target].linkedNext = source[target].linkedNext
            return entries
        }
        var moving = take(index, from: &entries)
        moving.linkedNext = nil
        if down {
            var last = index
            while last < entries.count - 1, entries[last].linkedNext == true { last += 1 }
            entries.insert(moving, at: last + 1)
        } else {
            entries.insert(moving, at: groupStart(entries, at: target))
        }
        return entries
    }

    /// Nimmt eine Übung heraus. War sie das letzte Glied eines Supersatzes, endet er bei der Übung davor.
    private static func take(_ index: Int, from entries: inout [LoggedExercise]) -> LoggedExercise {
        let taken = entries.remove(at: index)
        if index > 0, taken.linkedNext != true { entries[index - 1].linkedNext = nil }
        return taken
    }

    private static func groupStart(_ entries: [LoggedExercise], at index: Int) -> Int {
        var first = index
        while first > 0, entries[first - 1].linkedNext == true { first -= 1 }
        return first
    }

    func addSet(to entry: UUID) {
        guard let e = index(of: entry) else { return }
        let last = current?.entries[e].sets.last
        var added = LoggedSet(kind: .normal, kg: last?.kg, reps: last?.reps)
        // Aus einem erledigten Satz übernommen: noch nichts, was die Person für diesen Satz eingetragen hat.
        if let last, last.done || last.isSuggested == true { added.isSuggested = true }
        current?.entries[e].sets.append(added)
        syncLive()
    }

    /// Sätze einer Übung auf einen früheren Stand setzen (Löschen zurücknehmen).
    func restore(sets: [LoggedSet], in entry: UUID) {
        guard let e = index(of: entry) else { return }
        weightCarry = nil
        current?.entries[e].sets = sets
        syncLive()
    }

    func removeSet(_ set: UUID, from entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].sets.removeAll { $0.id == set }
        syncLive()
    }

    /// Satz von Hand geändert. Ein neues Gewicht gilt für alle folgenden offenen Arbeitssätze mit, die noch leer sind oder dasselbe
    /// Gewicht hatten, bis es wieder geändert wird. Erledigte Sätze, Aufwärm- und Dropsätze bleiben, wie sie sind.
    func update(_ set: LoggedSet, in entry: UUID) {
        guard let e = index(of: entry), var sets = current?.entries[e].sets,
              let s = sets.firstIndex(where: { $0.id == set.id }) else { return }
        let old = sets[s]
        var changed = set
        if changed.reps != old.reps { changed.isSuggested = nil }
        sets[s] = changed
        if changed.kg != old.kg, Self.takesWeight(changed) {
            if weightCarry?.set != changed.id {
                let followers = sets[(s + 1)...].filter { later in
                    guard Self.takesWeight(later), !later.done else { return false }
                    return later.kg == nil || later.kg == old.kg
                }
                weightCarry = (changed.id, Set(followers.map(\.id)))
            }
            for index in sets.indices where !sets[index].done && weightCarry?.followers.contains(sets[index].id) == true {
                sets[index].kg = changed.kg
            }
        }
        current?.entries[e].sets = sets
    }

    private static func takesWeight(_ set: LoggedSet) -> Bool { set.kind.isWorking && set.kind != .drop }

    /// Nur diesen einen Satz ablegen (Haken), ohne andere mitzunehmen.
    private func store(_ set: LoggedSet, in entry: UUID) {
        guard let e = index(of: entry), let s = current?.entries[e].sets.firstIndex(where: { $0.id == set.id }) else { return }
        weightCarry = nil
        current?.entries[e].sets[s] = set
    }

    /// Ob vor dem Haken einmal nach dem Gewicht gefragt wird: Übung mit Gewicht, aber keins eingestellt. Je Übung nur beim ersten Mal.
    /// `previous`: Sätze vom letzten Mal. Ging eine Übung wie Ausfallschritt oder Aufsteiger da schon ohne Gewicht,
    /// ist das die gemerkte Antwort, und es wird nicht wieder gefragt.
    func asksForWeight(_ set: LoggedSet, in entry: UUID, lift: Lift, previous: [LoggedSet] = []) -> Bool {
        guard !set.done, lift.measure == .weightReps, (set.kg ?? 0) <= 0 else { return false }
        if lift.isCommonWithoutWeight, !previous.isEmpty, previous.allSatisfy({ ($0.kg ?? 0) <= 0 }) { return false }
        return weightAsked.insert(entry).inserted
    }

    /// Vorschlag „70 kg probieren“ übernehmen: gilt für alle offenen Arbeitssätze dieser Übung.
    func applyAdvice(kg: Double?, reps: Int?, to entry: UUID) {
        guard let e = index(of: entry), let sets = current?.entries[e].sets else { return }
        weightCarry = nil
        for s in sets.indices where !sets[s].done && Self.takesWeight(sets[s]) {
            if let kg { current?.entries[e].sets[s].kg = kg }
            if let reps {
                current?.entries[e].sets[s].reps = reps
                current?.entries[e].sets[s].isSuggested = true
            }
        }
    }

    func setNote(_ note: String, for entry: UUID) {
        guard let e = index(of: entry) else { return }
        current?.entries[e].note = note
    }

    /// Haken setzen oder entfernen. Ein gesetzter Haken startet die Pausen-Uhr (Pause der Übung, sonst Standard-Pause).
    func toggleDone(_ set: LoggedSet, in entry: UUID, rest: Bool = true) {
        // Ein Haken heißt: Es geht weiter.
        if !set.done { resume() }
        var changed = set
        changed.done.toggle()
        changed.isSuggested = nil
        store(changed, in: entry)
        guard changed.done else { syncLive(); return }
        lastEntry = entry
        let timed = timedSeconds(changed, in: entry)
        current?.noteDone(timed: timed)
        let seconds = rest ? restSeconds(for: entry) : 0
        if seconds > 0 { startRest(seconds: seconds) } else { syncLive() }
    }

    /// So lange dauerte ein Satz nach Zeit (Halten, Laufen, Radfahren), sonst 0.
    private func timedSeconds(_ set: LoggedSet, in entry: UUID) -> TimeInterval {
        guard let e = index(of: entry), let liftID = current?.entries[e].liftID else { return 0 }
        let isTimed = customTimed.contains(liftID) || LiftLibrary.lift(liftID).measure == .time
        return isTimed ? TimeInterval(set.reps ?? 0) : 0
    }

    /// Dauer beim Speichern von Hand (Minuten).
    func setMinutes(_ minutes: Int) {
        current?.chosenMinutes = min(max(minutes, 1), Self.longest)
    }

    /// Längste Dauer, die sich einstellen lässt, wie beim Bearbeiten im Verlauf.
    static let longest = 600

    /// Lange Lücke mitzählen oder abziehen.
    func countIdle(_ counts: Bool) {
        current?.countIdle(counts)
        syncLive()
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

    /// Nur für Bildschirmfotos: So viele Sekunden der laufenden Pause sind noch übrig, die Gesamtdauer bleibt.
    func adjustShotRest(left: Int) {
        guard restEnd != nil else { return }
        setRestEnd(Date.now.addingTimeInterval(TimeInterval(left)))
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
